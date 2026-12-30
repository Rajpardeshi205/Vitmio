#!/usr/bin/env bash

set -euo pipefail

WORKDIR=$(mktemp -d)

trap 'rm -rf "$WORKDIR"' EXIT

# Validate Inputs

[[ "$IMAGE_TAG" =~ ^[0-9a-f]{40}$ ]]

[[ "$API_TEST_PATH" =~ ^/[a-zA-Z0-9/_-]+$ ]]

case "$DEPLOYMENT_ACTION" in
  deploy|promote|rollback)
    ;;
  *)
    echo "Invalid Deployment Action"
    exit 1
    ;;
esac

# Identify Active Target Group

get_listener_target() {
  aws elbv2 describe-listeners \
    --listener-arns "$1" \
    --output json |
    jq -er '
      .Listeners[0].DefaultActions
      | if length == 1 and .[0].Type == "forward"
        then .[0].TargetGroupArn //
          (
            .[0].ForwardConfig.TargetGroups
            | if length == 1
              then .[0].TargetGroupArn
              else error("Multiple target groups")
              end
          )
        else error("Unsupported listener configuration")
        end
    '
}

ACTIVE_TARGET_GROUP=$(get_listener_target \
  "$PRODUCTION_LISTENER_ARN")

if [ "$ACTIVE_TARGET_GROUP" = "$BLUE_TARGET_GROUP_ARN" ]; then

  ACTIVE_ENVIRONMENT=blue
  INACTIVE_ENVIRONMENT=green

  INACTIVE_TARGET_GROUP="$GREEN_TARGET_GROUP_ARN"

  FRONTEND_SERVICE=vitmio-frontend-green-service
  BACKEND_SERVICE=vitmio-backend-green-service

  BACKEND_HOST=backend-green.vitmio.local
  CLOUD_MAP_SERVICE_NAME=backend-green

  FRONTEND_TEMPLATE=ecs/blue-green/frontend-green-service.json
  BACKEND_TEMPLATE=ecs/blue-green/backend-green-service.json

  CLOUD_MAP_TEMPLATE=ecs/blue-green/service-discovery-green.json

elif [ "$ACTIVE_TARGET_GROUP" = "$GREEN_TARGET_GROUP_ARN" ]; then

  ACTIVE_ENVIRONMENT=green
  INACTIVE_ENVIRONMENT=blue

  INACTIVE_TARGET_GROUP="$BLUE_TARGET_GROUP_ARN"

  FRONTEND_SERVICE=vitmio-frontend-service
  BACKEND_SERVICE=vitmio-backend-service

  BACKEND_HOST=backend.vitmio.local
  CLOUD_MAP_SERVICE_NAME=backend

  FRONTEND_TEMPLATE=ecs/frontend-service.json
  BACKEND_TEMPLATE=ecs/backend-service.json

  CLOUD_MAP_TEMPLATE=ecs/service-discovery.json

else

  echo "Unknown Production Target Group"
  exit 1

fi

export BACKEND_HOST

echo "Active Environment: $ACTIVE_ENVIRONMENT"
echo "Inactive Environment: $INACTIVE_ENVIRONMENT"
echo "Operation: $DEPLOYMENT_ACTION"
echo "Image Tag: $IMAGE_TAG"

# Configure ALB Listener

switch_listener() {

  aws elbv2 modify-listener \
    --listener-arn "$1" \
    --default-actions "Type=forward,TargetGroupArn=$2" \
    > /dev/null

}

# Render Configuration Template

render_template() {

  envsubst < "$1" > "$2"

  jq -e . "$2" > /dev/null

  if grep -q '\${' "$2"; then
    echo "Unresolved Template Variables"
    exit 1
  fi

}

# Verify Docker Images

verify_images() {

  for COMPONENT in frontend backend; do

    aws ecr describe-images \
      --repository-name "vitmio/$COMPONENT" \
      --image-ids imageTag="$IMAGE_TAG" \
      --query 'imageDetails[0].imageDigest' \
      --output text

  done

}

# Configure Cloud Map

configure_cloud_map() {

  CLOUD_MAP_NAMESPACE_ID=$(aws servicediscovery list-namespaces \
    --query "Namespaces[?Name=='vitmio.local' && Type=='DNS_PRIVATE'].Id | [0]" \
    --output text)

  [[ "$CLOUD_MAP_NAMESPACE_ID" == ns-* ]]

  ZONE_ID=$(aws servicediscovery get-namespace \
    --id "$CLOUD_MAP_NAMESPACE_ID" \
    --query 'Namespace.Properties.DnsProperties.HostedZoneId' \
    --output text)

  aws route53 get-hosted-zone \
    --id "$ZONE_ID" \
    --output json |
    jq -e --arg vpc "$VPC_ID" \
      'any(.VPCs[]; .VPCId == $vpc)' > /dev/null

  export CLOUD_MAP_NAMESPACE_ID

  SERVICE_ARN=$(aws servicediscovery list-services \
    --filters "Name=NAMESPACE_ID,Values=$CLOUD_MAP_NAMESPACE_ID,Condition=EQ" \
    --query "Services[?Name=='$CLOUD_MAP_SERVICE_NAME'].Arn | [0]" \
    --output text)

  if [ "$SERVICE_ARN" = "None" ] || [ -z "$SERVICE_ARN" ]; then

    render_template \
      "$CLOUD_MAP_TEMPLATE" \
      "$WORKDIR/cloud-map.json"

    SERVICE_ARN=$(aws servicediscovery create-service \
      --cli-input-json "file://$WORKDIR/cloud-map.json" \
      --query Service.Arn \
      --output text)

  fi

  [[ "$SERVICE_ARN" == arn:* ]]

  export CLOUD_MAP_SERVICE_ARN="$SERVICE_ARN"
  export GREEN_CLOUD_MAP_SERVICE_ARN="$SERVICE_ARN"

}

# Register ECS Task Definitions

register_task_definitions() {

  render_template \
    ecs/backend-task-definition.json \
    "$WORKDIR/backend-task.json"

  BACKEND_TASK_DEFINITION_ARN=$(aws ecs register-task-definition \
    --cli-input-json "file://$WORKDIR/backend-task.json" \
    --query taskDefinition.taskDefinitionArn \
    --output text)

  export BACKEND_TASK_DEFINITION_ARN

  render_template \
    ecs/frontend-task-definition.json \
    "$WORKDIR/frontend-task.json"

  FRONTEND_TASK_DEFINITION_ARN=$(aws ecs register-task-definition \
    --cli-input-json "file://$WORKDIR/frontend-task.json" \
    --query taskDefinition.taskDefinitionArn \
    --output text)

  export FRONTEND_TASK_DEFINITION_ARN

}

# Create Or Update ECS Service

deploy_service() {

  local SERVICE_NAME="$1"
  local TASK_ARN="$2"
  local TEMPLATE="$3"

  STATUS=$(aws ecs describe-services \
    --cluster "$ECS_CLUSTER_NAME" \
    --services "$SERVICE_NAME" \
    --query 'services[0].status' \
    --output text)

  if [ "$STATUS" = "ACTIVE" ]; then

    aws ecs update-service \
      --cluster "$ECS_CLUSTER_NAME" \
      --service "$SERVICE_NAME" \
      --task-definition "$TASK_ARN" \
      --desired-count 2 \
      --force-new-deployment \
      > /dev/null

  elif [ "$STATUS" = "None" ] || [ "$STATUS" = "INACTIVE" ]; then

    render_template \
      "$TEMPLATE" \
      "$WORKDIR/$SERVICE_NAME.json"

    aws ecs create-service \
      --cli-input-json "file://$WORKDIR/$SERVICE_NAME.json" \
      > /dev/null

  else

    echo "Unsupported ECS Service Status: $STATUS"
    exit 1

  fi

  aws ecs wait services-stable \
    --cluster "$ECS_CLUSTER_NAME" \
    --services "$SERVICE_NAME"

  ACTUAL_TASK=$(aws ecs describe-services \
    --cluster "$ECS_CLUSTER_NAME" \
    --services "$SERVICE_NAME" \
    --query 'services[0].taskDefinition' \
    --output text)

  test "$ACTUAL_TASK" = "$TASK_ARN"

}

# Verify ECS Service And Expected Image

verify_service() {

  local SERVICE_NAME="$1"
  local COMPONENT="$2"
  local EXPECTED_IMAGE="$3"

  aws ecs describe-services \
    --cluster "$ECS_CLUSTER_NAME" \
    --services "$SERVICE_NAME" \
    --output json > "$WORKDIR/service-status.json"

  jq -e '
    .services[0]
    | .status == "ACTIVE"
      and .desiredCount == 2
      and .runningCount == 2
      and .pendingCount == 0
      and (.deployments | length == 1)
      and .deployments[0].rolloutState == "COMPLETED"
  ' "$WORKDIR/service-status.json" > /dev/null

  TASK_ARN=$(jq -er \
    '.services[0].taskDefinition' \
    "$WORKDIR/service-status.json")

  ACTUAL_IMAGE=$(aws ecs describe-task-definition \
    --task-definition "$TASK_ARN" \
    --output json |
    jq -er --arg component "$COMPONENT" \
      '.taskDefinition.containerDefinitions[]
       | select(.name == $component)
       | .image')

  test "$ACTUAL_IMAGE" = "$EXPECTED_IMAGE"

}

# Verify Inactive Environment

verify_environment() {

  verify_service \
    "$BACKEND_SERVICE" \
    backend \
    "$BACKEND_ECR_URL:$IMAGE_TAG"

  verify_service \
    "$FRONTEND_SERVICE" \
    frontend \
    "$FRONTEND_ECR_URL:$IMAGE_TAG"

  aws elbv2 describe-target-health \
    --target-group-arn "$INACTIVE_TARGET_GROUP" \
    --output json |
    jq -e '
      [.TargetHealthDescriptions[]
       | select(.TargetHealth.State == "healthy")]
      | length >= 2
    ' > /dev/null

}

# Test Application Through Bastion

test_application() {

  ALB_RESOURCE="${ALB_ARN#*loadbalancer/}"

  ALB_PRIVATE_IPS=$(aws ec2 describe-network-interfaces \
    --filters \
      "Name=description,Values=ELB $ALB_RESOURCE" \
      "Name=vpc-id,Values=$VPC_ID" \
    --query 'NetworkInterfaces[].PrivateIpAddress' \
    --output json)

  echo "$ALB_PRIVATE_IPS" |
    jq -e 'length > 0' > /dev/null

  jq -n \
    --arg host "$ALB_DNS_NAME" \
    --arg path "$API_TEST_PATH" \
    --argjson ips "$ALB_PRIVATE_IPS" \
    '{
      commands: [
        "set -eu",
        (
          $ips[] as $ip |
          "curl --fail --silent --show-error " +
          "--connect-timeout 10 --max-time 30 " +
          "--resolve " + ($host + ":8080:" + $ip | @sh) +
          " " + ("http://" + $host + ":8080/" | @sh) +
          " -o /dev/null"
        ),
        (
          $ips[] as $ip |
          "curl --fail --silent --show-error " +
          "--connect-timeout 10 --max-time 30 " +
          "--resolve " + ($host + ":8080:" + $ip | @sh) +
          " " + ("http://" + $host + ":8080" + $path | @sh) +
          " -o /dev/null"
        ),
        "echo Application tests passed"
      ],
      executionTimeout: ["300"]
    }' > "$WORKDIR/ssm-test.json"

  COMMAND_ID=$(aws ssm send-command \
    --instance-ids "$BASTION_INSTANCE_ID" \
    --document-name AWS-RunShellScript \
    --parameters "file://$WORKDIR/ssm-test.json" \
    --query Command.CommandId \
    --output text)

  for attempt in {1..40}; do

    STATUS=$(aws ssm get-command-invocation \
      --command-id "$COMMAND_ID" \
      --instance-id "$BASTION_INSTANCE_ID" \
      --query Status \
      --output text 2>/dev/null || true)

    case "$STATUS" in

      Success)
        echo "Application Testing Successful"
        return 0
        ;;

      Failed|Cancelled|TimedOut|Cancelling)

        aws ssm get-command-invocation \
          --command-id "$COMMAND_ID" \
          --instance-id "$BASTION_INSTANCE_ID" \
          --query '{Output:StandardOutputContent,Error:StandardErrorContent}' \
          --output json

        return 1
        ;;

    esac

    sleep 10

  done

  echo "Application Testing Timed Out"
  return 1

}

# Deploy New Version

if [ "$DEPLOYMENT_ACTION" = "deploy" ]; then

  verify_images

  switch_listener \
    "$TEST_LISTENER_ARN" \
    "$INACTIVE_TARGET_GROUP"

  configure_cloud_map

  register_task_definitions

  deploy_service \
    "$BACKEND_SERVICE" \
    "$BACKEND_TASK_DEFINITION_ARN" \
    "$BACKEND_TEMPLATE"

  deploy_service \
    "$FRONTEND_SERVICE" \
    "$FRONTEND_TASK_DEFINITION_ARN" \
    "$FRONTEND_TEMPLATE"

  verify_environment

  test_application

  echo "Deployment Successful"
  echo "Production Traffic Remains On $ACTIVE_ENVIRONMENT"
  echo "Run Promote To Switch Production Traffic"

fi

# Promote Or Roll Back

if [ "$DEPLOYMENT_ACTION" = "promote" ] ||
   [ "$DEPLOYMENT_ACTION" = "rollback" ]; then

  switch_listener \
    "$TEST_LISTENER_ARN" \
    "$INACTIVE_TARGET_GROUP"

  verify_environment

  test_application

  CURRENT_TARGET=$(get_listener_target \
    "$PRODUCTION_LISTENER_ARN")

  test "$CURRENT_TARGET" = "$ACTIVE_TARGET_GROUP"

  switch_listener \
    "$PRODUCTION_LISTENER_ARN" \
    "$INACTIVE_TARGET_GROUP"

  if ! curl --fail --silent --show-error \
    --retry 5 --retry-delay 5 \
    --max-time 30 \
    "$ALB_URL" -o /dev/null ||
     ! curl --fail --silent --show-error \
    --retry 5 --retry-delay 5 \
    --max-time 30 \
    "${ALB_URL%/}$API_TEST_PATH" -o /dev/null
  then

    echo "Production Validation Failed"

    switch_listener \
      "$PRODUCTION_LISTENER_ARN" \
      "$ACTIVE_TARGET_GROUP"

    echo "Previous Production Target Restored"

    exit 1

  fi

  switch_listener \
    "$TEST_LISTENER_ARN" \
    "$ACTIVE_TARGET_GROUP"

  echo "Production Environment: $INACTIVE_ENVIRONMENT"
  echo "Standby Environment: $ACTIVE_ENVIRONMENT"
  echo "Application URL: $ALB_URL"

fi