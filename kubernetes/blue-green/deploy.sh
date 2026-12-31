#!/usr/bin/env bash

set -euo pipefail

NAMESPACE=vitmio

[[ "$IMAGE_TAG" =~ ^[0-9a-f]{40}$ ]]
[[ "$API_TEST_PATH" =~ ^/[a-zA-Z0-9/_-]+$ ]]

k() {
  kubectl -n "$NAMESPACE" "$@"
}

# Verify Kubernetes Connectivity

kubectl get nodes

k get configmap vitmio-config
k get serviceaccount vitmio-backend
k get secretproviderclass vitmio-secrets

# Replace Complete Service Selector

switch_service() {

  local SERVICE="$1"
  local COLOR="$2"

  PATCH=$(jq -nc --arg color "$COLOR" \
    '[{
      op: "replace",
      path: "/spec/selector",
      value: {
        component: "frontend",
        version: $color
      }
    }]')

  k patch service "$SERVICE" \
    --type=json \
    -p "$PATCH"

}

# Deploy Selected Environment

deploy_environment() {

  local COLOR="$1"

  echo "Deploying $COLOR Environment"

  k apply -f "backend-$COLOR-service.yml"

  k apply -f "backend-$COLOR-deployment.yml"

  k rollout status \
    "deployment/vitmio-backend-$COLOR" \
    --timeout=600s

  k apply -f "frontend-$COLOR-deployment.yml"

  k rollout status \
    "deployment/vitmio-frontend-$COLOR" \
    --timeout=600s

}

# Verify Deployment Image And Readiness

verify_deployment() {

  local COMPONENT="$1"
  local COLOR="$2"
  local EXPECTED_IMAGE="$3"

  k rollout status \
    "deployment/vitmio-$COMPONENT-$COLOR" \
    --timeout=600s

  k get deployment "vitmio-$COMPONENT-$COLOR" \
    -o json |
    jq -e \
      --arg component "$COMPONENT" \
      --arg image "$EXPECTED_IMAGE" '
        .status.observedGeneration == .metadata.generation
        and .spec.replicas >= 2
        and .status.readyReplicas == .spec.replicas
        and .status.updatedReplicas == .spec.replicas
        and .status.availableReplicas == .spec.replicas
        and any(
          .spec.template.spec.containers[];
          .name == $component and .image == $image
        )
      ' > /dev/null

}

verify_environment() {

  local COLOR="$1"

  verify_deployment \
    backend \
    "$COLOR" \
    "$BACKEND_ECR_URL:$IMAGE_TAG"

  verify_deployment \
    frontend \
    "$COLOR" \
    "$FRONTEND_ECR_URL:$IMAGE_TAG"

}

# Verify Service Endpoints

wait_for_endpoints() {

  local SERVICE="$1"
  local COLOR="$2"

  for attempt in {1..60}; do

    EXPECTED=$(k get pods \
      -l "component=frontend,version=$COLOR" \
      -o json |
      jq -c '
        [.items[]
         | select(.metadata.deletionTimestamp == null)
         | select(any(.status.conditions[]?;
             .type == "Ready" and .status == "True"))
         | .status.podIP]
        | sort | unique
      ')

    ACTUAL=$(k get endpointslices \
      -l "kubernetes.io/service-name=$SERVICE" \
      -o json |
      jq -c '
        [.items[].endpoints[]
         | select(.conditions.ready == true)
         | .addresses[]]
        | sort | unique
      ')

    if [ "$EXPECTED" = "$ACTUAL" ] &&
       [ "$(echo "$EXPECTED" | jq length)" -ge 2 ]; then

      echo "$SERVICE Endpoints Verified"
      return 0

    fi

    sleep 5

  done

  echo "Service Endpoint Verification Failed"
  return 1

}

# Test Application Through Temporary Pod

test_application() {

  local URL="$1"

  local TEST_POD="vitmio-test-$(date +%s)-$RANDOM"

  k run "$TEST_POD" \
    --image=curlimages/curl:8.12.1 \
    --restart=Never \
    --command -- sh -ec '
      curl -fsS \
        --connect-timeout 10 \
        --max-time 30 \
        --retry 5 \
        "$1/" -o /dev/null

      curl -fsS \
        --connect-timeout 10 \
        --max-time 30 \
        --retry 5 \
        "$1$2" -o /dev/null

      echo "Application Tests Passed"
    ' sh "$URL" "$API_TEST_PATH"

  for attempt in {1..60}; do

    PHASE=$(k get pod "$TEST_POD" \
      -o jsonpath='{.status.phase}')

    case "$PHASE" in

      Succeeded)

        k logs "$TEST_POD"
        k delete pod "$TEST_POD"
        return 0
        ;;

      Failed)

        k logs "$TEST_POD" || true
        k delete pod "$TEST_POD"
        return 1
        ;;

    esac

    sleep 5

  done

  k describe pod "$TEST_POD" || true
  k delete pod "$TEST_POD" --ignore-not-found

  return 1

}

# Verify ALB Target Registration

verify_alb_targets() {

  local COLOR="$1"

  EXPECTED=$(k get pods \
    -l "component=frontend,version=$COLOR" \
    -o json |
    jq -c '
      [.items[]
       | select(.metadata.deletionTimestamp == null)
       | select(any(.status.conditions[]?;
           .type == "Ready" and .status == "True"))
       | .status.podIP]
      | sort | unique
    ')

  test "$(echo "$EXPECTED" | jq length)" -ge 2 || return 1
  TARGET_GROUP=$(k get targetgroupbindings \
    -o json |
    jq -er '
      [.items[]
       | select(.spec.serviceRef.name == "frontend")
       | .spec.targetGroupARN]
      | if length == 1 then .[0]
        else error("Expected one production target group")
        end
    ')

  for attempt in {1..90}; do

    HEALTH=$(aws elbv2 describe-target-health \
      --target-group-arn "$TARGET_GROUP" \
      --output json) || return 1

    if echo "$HEALTH" |
      jq -e --argjson expected "$EXPECTED" '
        [.TargetHealthDescriptions[]
         | select(.TargetHealth.State == "healthy")
         | .Target.Id]
        | sort | unique
        | . == $expected
      ' > /dev/null
    then

      echo "ALB Healthy Targets Verified"
      return 0

    fi

    sleep 10

  done

  echo "ALB Target Verification Failed"
  return 1

}

# Test Production Through ALB

test_production() {

  local COLOR="$1"

  wait_for_endpoints frontend "$COLOR" || return 1

  verify_alb_targets "$COLOR" || return 1

  ALB_HOST=$(k get ingress vitmio-ingress \
    -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

  test -n "$ALB_HOST" || return 1

  test_application "http://$ALB_HOST"

}

# Initialize Blue-Green Environment

if [ "$DEPLOYMENT_ACTION" = "initialize" ]; then

  ACTIVE=$(k get service frontend \
    -o jsonpath='{.spec.selector.version}')

  if [ -n "$ACTIVE" ]; then

    echo "Blue-Green Migration Already Initialized"
    exit 1

  fi

  OLD_SELECTOR=$(k get service frontend -o json |
    jq -c '.spec.selector')

  deploy_environment blue

  verify_environment blue

  k apply -f preview-service.yml

  switch_service frontend-preview blue

  wait_for_endpoints frontend-preview blue

  test_application \
    "http://frontend-preview.vitmio.svc.cluster.local"

  switch_service frontend blue

  if ! test_production blue; then

    echo "Migration Failed. Restoring Original Selector."

    PATCH=$(jq -nc \
      --argjson selector "$OLD_SELECTOR" \
      '[{
        op: "replace",
        path: "/spec/selector",
        value: $selector
      }]')

    k patch service frontend \
      --type=json \
      -p "$PATCH"

    exit 1

  fi

  switch_service frontend-preview green

  echo "Blue-Green Migration Successful"

  echo "Blue Environment Is Now Active"

  echo "Original Deployments Retained For Manual Cleanup"

  exit 0

fi

# Deploy Green Without Switching Production Traffic

if [ "$DEPLOYMENT_ACTION" = "preview" ]; then

  echo "Deploying Green Standby Environment"

  deploy_environment green

  verify_environment green

  k apply -f preview-service.yml

  switch_service frontend-preview green

  wait_for_endpoints frontend-preview green

  test_application \
    "http://frontend-preview.vitmio.svc.cluster.local"

  echo "Green Environment Deployment Successful"
  echo "Existing Production Traffic Remains Unchanged"

  exit 0

fi

# Identify Active Environment

ACTIVE=$(k get service frontend \
  -o jsonpath='{.spec.selector.version}')

case "$ACTIVE" in

  blue)
    INACTIVE=green
    ;;

  green)
    INACTIVE=blue
    ;;

  *)
    echo "Run Initialize Before Blue-Green Deployment"
    exit 1
    ;;

esac

echo "Active Environment: $ACTIVE"
echo "Inactive Environment: $INACTIVE"

# Deploy New Version

if [ "$DEPLOYMENT_ACTION" = "deploy" ]; then

  deploy_environment "$INACTIVE"

  verify_environment "$INACTIVE"

  switch_service frontend-preview "$INACTIVE"

  wait_for_endpoints frontend-preview "$INACTIVE"

  test_application \
    "http://frontend-preview.vitmio.svc.cluster.local"

  echo "Inactive Environment Deployment Successful"

  echo "Production Remains On $ACTIVE"

  exit 0

fi

# Promote Or Rollback

if [ "$DEPLOYMENT_ACTION" = "promote" ] ||
   [ "$DEPLOYMENT_ACTION" = "rollback" ]; then

  verify_environment "$INACTIVE"

  switch_service frontend-preview "$INACTIVE"

  wait_for_endpoints frontend-preview "$INACTIVE"

  test_application \
    "http://frontend-preview.vitmio.svc.cluster.local"

  CURRENT=$(k get service frontend \
    -o jsonpath='{.spec.selector.version}')

  test "$CURRENT" = "$ACTIVE"

  switch_service frontend "$INACTIVE"

  if ! test_production "$INACTIVE"; then

    echo "Production Validation Failed"

    switch_service frontend "$ACTIVE"

    if test_production "$ACTIVE"; then
      echo "Previous Production Environment Restored"
    else
      echo "Rollback Validation Failed. Manual Intervention Required."
    fi

    exit 1

  fi

  switch_service frontend-preview "$ACTIVE"

  echo "Production Environment: $INACTIVE"
  echo "Standby Environment: $ACTIVE"

  k get deployments
  k get pods
  k get services
  k get ingress

  exit 0

fi

echo "Invalid Deployment Operation"
exit 1