# ==========================================
# VPC Module - Terraform State Recovery
# ==========================================

# VPC

import {
  to = module.vpc.aws_vpc.main
  id = "vpc-0bfe4eeef3d034302"
}

# Public Subnets

import {
  to = module.vpc.aws_subnet.public[0]
  id = "subnet-027666b659b8bc71d"
}

import {
  to = module.vpc.aws_subnet.public[1]
  id = "subnet-0e3a106804cb7bea1"
}

# Private Application Subnets

import {
  to = module.vpc.aws_subnet.private_app[0]
  id = "subnet-03fa40a3751dd87cc"
}

import {
  to = module.vpc.aws_subnet.private_app[1]
  id = "subnet-021baa47461a721e8"
}

# Private Database Subnets

import {
  to = module.vpc.aws_subnet.private_db[0]
  id = "subnet-074761e32677770d2"
}

import {
  to = module.vpc.aws_subnet.private_db[1]
  id = "subnet-01a2a77346420889a"
}

# Internet Gateway

import {
  to = module.vpc.aws_internet_gateway.main
  id = "igw-0cb2dbf2deb4f78dd"
}

# Elastic IP

import {
  to = module.vpc.aws_eip.nat
  id = "eipalloc-077b26b9ff887e951"
}

# NAT Gateway

import {
  to = module.vpc.aws_nat_gateway.main
  id = "nat-0901c5152ff58768c"
}

# Route Tables

import {
  to = module.vpc.aws_route_table.public
  id = "rtb-05e7ebe65b0d3397e"
}

import {
  to = module.vpc.aws_route_table.private_app
  id = "rtb-03dcec77e661080fe"
}

import {
  to = module.vpc.aws_route_table.private_db
  id = "rtb-02f01d53640294f6c"
}

# Public Route Table Associations

import {
  to = module.vpc.aws_route_table_association.public[0]
  id = "subnet-027666b659b8bc71d/rtb-05e7ebe65b0d3397e"
}

import {
  to = module.vpc.aws_route_table_association.public[1]
  id = "subnet-0e3a106804cb7bea1/rtb-05e7ebe65b0d3397e"
}

# Private Application Route Table Associations

import {
  to = module.vpc.aws_route_table_association.private_app[0]
  id = "subnet-03fa40a3751dd87cc/rtb-03dcec77e661080fe"
}

import {
  to = module.vpc.aws_route_table_association.private_app[1]
  id = "subnet-021baa47461a721e8/rtb-03dcec77e661080fe"
}

# Private Database Route Table Associations

import {
  to = module.vpc.aws_route_table_association.private_db[0]
  id = "subnet-074761e32677770d2/rtb-02f01d53640294f6c"
}

import {
  to = module.vpc.aws_route_table_association.private_db[1]
  id = "subnet-01a2a77346420889a/rtb-02f01d53640294f6c"
}

# ==========================================
# Security Groups Module - State Recovery
# ==========================================

# Bastion Security Group

import {
  to = module.security_groups.aws_security_group.bastion
  id = "sg-060ebe580742417a5"
}

# Application Load Balancer Security Group

import {
  to = module.security_groups.aws_security_group.alb
  id = "sg-03b964c159cc31b6f"
}

# ECS Instance Security Group

import {
  to = module.security_groups.aws_security_group.ecs_instance
  id = "sg-06c2c4bc4081dfcf9"
}

# ECS Frontend Security Group

import {
  to = module.security_groups.aws_security_group.ecs_frontend
  id = "sg-0a3398e2651320302"
}

# ECS Backend Security Group

import {
  to = module.security_groups.aws_security_group.ecs_backend
  id = "sg-09fbacbf25c9f98e7"
}

# EKS Node Security Group

import {
  to = module.security_groups.aws_security_group.eks_node
  id = "sg-0234113d7917d0367"
}

# RDS Security Group

import {
  to = module.security_groups.aws_security_group.rds
  id = "sg-0ba6511c4ea7350d4"
}

# ALB Blue-Green Testing Ingress Rule

import {
  to = module.security_groups.aws_vpc_security_group_ingress_rule.alb_test
  id = "sgr-0007377211bc9e951"
}

# ==========================================
# IAM Module - Terraform State Recovery
# ==========================================

# ECS Instance Role

import {
  to = module.iam.aws_iam_role.ecs_instance
  id = "vitmio-ecs-instance-role"
}

# ECS Execution Role

import {
  to = module.iam.aws_iam_role.ecs_execution
  id = "vitmio-ecs-execution-role"
}

# ECS Task Role

import {
  to = module.iam.aws_iam_role.ecs_task
  id = "vitmio-ecs-task-role"
}

# EKS Cluster Role

import {
  to = module.iam.aws_iam_role.eks_cluster
  id = "vitmio-eks-cluster-role"
}

# EKS Node Role

import {
  to = module.iam.aws_iam_role.eks_node
  id = "vitmio-eks-node-role"
}

# Bastion Role

import {
  to = module.iam.aws_iam_role.bastion
  id = "vitmio-bastion-role"
}

# ==========================================
# IAM Instance Profiles
# ==========================================

import {
  to = module.iam.aws_iam_instance_profile.ecs_instance
  id = "vitmio-ecs-instance-profile"
}

import {
  to = module.iam.aws_iam_instance_profile.bastion
  id = "vitmio-bastion-profile"
}

# ==========================================
# Customer Managed IAM Policy
# ==========================================

import {
  to = module.iam.aws_iam_policy.s3_access
  id = "arn:aws:iam::594650680682:policy/vitmio-s3-access-policy"
}

# ==========================================
# ECS Policy Attachments
# ==========================================

import {
  to = module.iam.aws_iam_role_policy_attachment.ecs_instance
  id = "vitmio-ecs-instance-role/arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
}

import {
  to = module.iam.aws_iam_role_policy_attachment.ecs_execution
  id = "vitmio-ecs-execution-role/arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

import {
  to = module.iam.aws_iam_role_policy_attachment.ecs_task_s3
  id = "vitmio-ecs-task-role/arn:aws:iam::594650680682:policy/vitmio-s3-access-policy"
}

# ==========================================
# EKS Policy Attachments
# ==========================================

import {
  to = module.iam.aws_iam_role_policy_attachment.eks_cluster
  id = "vitmio-eks-cluster-role/arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

import {
  to = module.iam.aws_iam_role_policy_attachment.eks_worker
  id = "vitmio-eks-node-role/arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

import {
  to = module.iam.aws_iam_role_policy_attachment.eks_cni
  id = "vitmio-eks-node-role/arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

import {
  to = module.iam.aws_iam_role_policy_attachment.eks_ecr
  id = "vitmio-eks-node-role/arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}

# ==========================================
# Bastion Policy Attachment
# ==========================================

import {
  to = module.iam.aws_iam_role_policy_attachment.bastion_ssm
  id = "vitmio-bastion-role/arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# ==========================================
# Bastion Inline Policies
# ==========================================

import {
  to = module.iam.aws_iam_role_policy.bastion_eks
  id = "vitmio-bastion-role:vitmio-bastion-eks-policy"
}

import {
  to = module.iam.aws_iam_role_policy.bastion_alb_health
  id = "vitmio-bastion-role:vitmio-bastion-alb-health"
}

# ==========================================
# EC2 Module - Terraform State Recovery
# ==========================================

# Bastion EC2 Instance

import {
  to = module.ec2.aws_instance.bastion
  id = "i-0bb797326d2fe99a1"
}

# EC2 Key Pair

import {
  to = module.ec2.aws_key_pair.main
  id = "vitmio-key"
}

# ==========================================
# EBS Module - Terraform State Recovery
# ==========================================

# EBS Data Volume

import {
  to = module.ebs.aws_ebs_volume.main
  id = "vol-024bf55b3b475ce51"
}

# EBS Volume Attachment

import {
  to = module.ebs.aws_volume_attachment.main
  id = "/dev/sdf:vol-024bf55b3b475ce51:i-0bb797326d2fe99a1"
}

# ==========================================
# S3 Module - Terraform State Recovery
# ==========================================

# Product Images Bucket

import {
  to = module.s3.aws_s3_bucket.main
  id = "vitmio-product-images-raj-2026"
}

# S3 Bucket Versioning

import {
  to = module.s3.aws_s3_bucket_versioning.main
  id = "vitmio-product-images-raj-2026"
}

# S3 Bucket Encryption

import {
  to = module.s3.aws_s3_bucket_server_side_encryption_configuration.main
  id = "vitmio-product-images-raj-2026"
}

# S3 Bucket Public Access Block

import {
  to = module.s3.aws_s3_bucket_public_access_block.main
  id = "vitmio-product-images-raj-2026"
}

# S3 Bucket Ownership Controls

import {
  to = module.s3.aws_s3_bucket_ownership_controls.main
  id = "vitmio-product-images-raj-2026"
}

# ==========================================
# ECR Module - Terraform State Recovery
# ==========================================

# Frontend ECR Repository

import {
  to = module.ecr.aws_ecr_repository.main["frontend"]
  id = "vitmio/frontend"
}

# Backend ECR Repository

import {
  to = module.ecr.aws_ecr_repository.main["backend"]
  id = "vitmio/backend"
}

# Frontend ECR Lifecycle Policy

import {
  to = module.ecr.aws_ecr_lifecycle_policy.main["frontend"]
  id = "vitmio/frontend"
}

# Backend ECR Lifecycle Policy

import {
  to = module.ecr.aws_ecr_lifecycle_policy.main["backend"]
  id = "vitmio/backend"
}

# ==========================================
# ASG Module - Terraform State Recovery
# ==========================================

# ECS Launch Template

import {
  to = module.asg.aws_launch_template.main
  id = "lt-0fa88827c949da4c7"
}

# ECS Auto Scaling Group

import {
  to = module.asg.aws_autoscaling_group.main
  id = "vitmio-ecs-asg"
}

# ==========================================
# ECS Module - Terraform State Recovery
# ==========================================

# ECS Cluster

import {
  to = module.ecs.aws_ecs_cluster.main
  id = "vitmio-ecs-cluster"
}

# ECS Capacity Provider

import {
  to = module.ecs.aws_ecs_capacity_provider.main
  id = "vitmio-ecs-capacity-provider"
}

# ECS Cluster Capacity Provider Association

import {
  to = module.ecs.aws_ecs_cluster_capacity_providers.main
  id = "vitmio-ecs-cluster"
}

# ==========================================
# ALB Module - Terraform State Recovery
# ==========================================

# Application Load Balancer

import {
  to = module.alb.aws_lb.main
  id = "arn:aws:elasticloadbalancing:us-east-1:594650680682:loadbalancer/app/vitmio-ecs-alb/f3597da963d26cde"
}

# Blue Target Group

import {
  to = module.alb.aws_lb_target_group.main["blue"]
  id = "arn:aws:elasticloadbalancing:us-east-1:594650680682:targetgroup/vitmio-blue-tg/c609d986d9bd2e41"
}

# Green Target Group

import {
  to = module.alb.aws_lb_target_group.main["green"]
  id = "arn:aws:elasticloadbalancing:us-east-1:594650680682:targetgroup/vitmio-green-tg/305473eb0ac88ea8"
}

# Production HTTP Listener

import {
  to = module.alb.aws_lb_listener.http
  id = "arn:aws:elasticloadbalancing:us-east-1:594650680682:listener/app/vitmio-ecs-alb/f3597da963d26cde/ea2a7db80e34af34"
}

# Blue-Green Test Listener

import {
  to = module.alb.aws_lb_listener.test
  id = "arn:aws:elasticloadbalancing:us-east-1:594650680682:listener/app/vitmio-ecs-alb/f3597da963d26cde/9c1b4a7da3c9b290"
}

# ==========================================
# EKS Module - Terraform State Recovery
# ==========================================

# EKS Cluster

import {
  to = module.eks.aws_eks_cluster.main
  id = "vitmio-eks-cluster"
}

# EKS Launch Template

import {
  to = module.eks.aws_launch_template.nodes
  id = "lt-06a81d1c1b9a3c9bb"
}

# EKS Managed Node Group

import {
  to = module.eks.aws_eks_node_group.main
  id = "vitmio-eks-cluster:vitmio-node-group"
}

# Backend Pod IAM Role

import {
  to = module.eks.aws_iam_role.backend_pod
  id = "vitmio-eks-backend-pod-role"
}

# ALB Controller IAM Role

import {
  to = module.eks.aws_iam_role.alb_controller
  id = "vitmio-alb-controller-role"
}

# Grafana IAM Role

import {
  to = module.eks.aws_iam_role.grafana
  id = "vitmio-grafana-role"
}

# Alertmanager IAM Role

import {
  to = module.eks.aws_iam_role.alertmanager
  id = "vitmio-alertmanager-role"
}

# ALB Controller IAM Policy

import {
  to = module.eks.aws_iam_policy.alb_controller
  id = "arn:aws:iam::594650680682:policy/vitmio-alb-controller-policy"
}

# Bastion EKS Access Entry

import {
  to = module.eks.aws_eks_access_entry.bastion
  id = "vitmio-eks-cluster:arn:aws:iam::594650680682:role/vitmio-bastion-role"
}

# EKS Control Plane Log Group

import {
  to = module.eks.aws_cloudwatch_log_group.control_plane
  id = "/aws/eks/vitmio-eks-cluster/cluster"
}

# ALB Controller Pod Identity

import {
  to = module.eks.aws_eks_pod_identity_association.alb_controller
  id = "vitmio-eks-cluster,a-jkzsv3hm62xqn9oqi"
}

# Grafana Pod Identity

import {
  to = module.eks.aws_eks_pod_identity_association.grafana
  id = "vitmio-eks-cluster,a-xyuvfvb9hd7wuhmgh"
}

# Alertmanager Pod Identity

import {
  to = module.eks.aws_eks_pod_identity_association.alertmanager
  id = "vitmio-eks-cluster,a-qixvq15bxhseefntk"
}

# Backend Pod S3 Policy Attachment

import {
  to = module.eks.aws_iam_role_policy_attachment.backend_s3
  id = "vitmio-eks-backend-pod-role/arn:aws:iam::594650680682:policy/vitmio-s3-access-policy"
}

# ALB Controller Policy Attachment

import {
  to = module.eks.aws_iam_role_policy_attachment.alb_controller
  id = "vitmio-alb-controller-role/arn:aws:iam::594650680682:policy/vitmio-alb-controller-policy"
}

# Grafana CloudWatch Policy Attachment

import {
  to = module.eks.aws_iam_role_policy_attachment.grafana_cloudwatch
  id = "vitmio-grafana-role/arn:aws:iam::aws:policy/CloudWatchReadOnlyAccess"
}

# Grafana Discovery Inline Policy

import {
  to = module.eks.aws_iam_role_policy.grafana_discovery
  id = "vitmio-grafana-role:vitmio-grafana-discovery"
}

# Alertmanager SNS Inline Policy

import {
  to = module.eks.aws_iam_role_policy.alertmanager_sns
  id = "vitmio-alertmanager-role:vitmio-alertmanager-sns"
}

# Bastion EKS Cluster Admin Policy

import {
  to = module.eks.aws_eks_access_policy_association.bastion
  id = "vitmio-eks-cluster#arn:aws:iam::594650680682:role/vitmio-bastion-role#arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
}

# ==========================================
# CloudWatch Module - Terraform State Recovery
# ==========================================

# SNS Alerts Topic

import {
  to = module.cloudwatch.aws_sns_topic.alerts
  id = "arn:aws:sns:us-east-1:594650680682:vitmio-alerts"
}

# Frontend Log Group

import {
  to = module.cloudwatch.aws_cloudwatch_log_group.application["frontend"]
  id = "/ecs/vitmio/frontend"
}

# Backend Log Group

import {
  to = module.cloudwatch.aws_cloudwatch_log_group.application["backend"]
  id = "/ecs/vitmio/backend"
}

# Bastion High CPU Alarm

import {
  to = module.cloudwatch.aws_cloudwatch_metric_alarm.bastion_cpu
  id = "vitmio-bastion-high-cpu"
}

# ECS CPU Utilization Alarm

import {
  to = module.cloudwatch.aws_cloudwatch_metric_alarm.ecs["CPUUtilization"]
  id = "vitmio-ecs-cpuutilization"
}

# ECS Memory Utilization Alarm

import {
  to = module.cloudwatch.aws_cloudwatch_metric_alarm.ecs["MemoryUtilization"]
  id = "vitmio-ecs-memoryutilization"
}

# ALB 5XX Errors Alarm

import {
  to = module.cloudwatch.aws_cloudwatch_metric_alarm.alb_5xx
  id = "vitmio-alb-5xx-errors"
}

# ALB Slow Response Alarm

import {
  to = module.cloudwatch.aws_cloudwatch_metric_alarm.alb_response_time
  id = "vitmio-alb-slow-response"
}

# Blue Target Group Unhealthy Targets

import {
  to = module.cloudwatch.aws_cloudwatch_metric_alarm.target_health["blue"]
  id = "vitmio-blue-unhealthy-targets"
}

# Green Target Group Unhealthy Targets

import {
  to = module.cloudwatch.aws_cloudwatch_metric_alarm.target_health["green"]
  id = "vitmio-green-unhealthy-targets"
}

# SNS Email Subscription

import {
  to = module.cloudwatch.aws_sns_topic_subscription.email
  id = "arn:aws:sns:us-east-1:594650680682:vitmio-alerts:8b2727ee-cc73-47b1-b8b1-85ec9a831a26"
}

# ==========================================
# RDS Module - Terraform State Recovery
# ==========================================

# RDS DB Subnet Group

import {
  to = module.rds.aws_db_subnet_group.main
  id = "vitmio-db-subnet-group"
}

# Bastion Access To EKS API

import {
  to = aws_vpc_security_group_ingress_rule.bastion_eks_api
  id = "sgr-0ba772414bfe1b432"
}

# ALB HTTP Ingress Rule

import {
  to = module.security_groups.aws_vpc_security_group_ingress_rule.alb_http
  id = "sgr-09b4ed61e5a50f74a"
}

# ALB HTTPS Ingress Rule

import {
  to = module.security_groups.aws_vpc_security_group_ingress_rule.alb_https
  id = "sgr-04551ed013c197264"
}

# ALB All Outbound Rule

import {
  to = module.security_groups.aws_vpc_security_group_egress_rule.alb_all_outbound
  id = "sgr-061ef993ac6d08eb0"
}

import {
  to = module.ecs.aws_ecs_capacity_provider.main
  id = "arn:aws:ecs:us-east-1:594650680682:capacity-provider/vitmio-ecs-capacity-provider"
}
