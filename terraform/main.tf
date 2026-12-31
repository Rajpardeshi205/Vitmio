module "vpc" {
  source = "./modules/vpc"

  project_name = "vitmio"
  vpc_cidr     = "10.0.0.0/16"

  availability_zones = [
    "us-east-1a",
    "us-east-1b"
  ]

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_app_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]

  private_db_subnet_cidrs = [
    "10.0.21.0/24",
    "10.0.22.0/24"
  ]
}

module "security_groups" {
  source = "./modules/security-groups"

  project_name = "vitmio"
  vpc_id       = module.vpc.vpc_id
  admin_cidr   = var.admin_cidr
}

module "iam" {
  source = "./modules/iam"

  project_name  = "vitmio"
  s3_bucket_arn = module.s3.bucket_arn
}

module "s3" {
  source = "./modules/s3"

  project_name = "vitmio"
  bucket_name  = var.bucket_name
}

module "ecr" {
  source = "./modules/ecr"

  project_name = "vitmio"

  repositories = [
    "frontend",
    "backend"
  ]
}

module "rds" {
  source = "./modules/rds"

  project_name = "vitmio"

  private_db_subnet_ids = module.vpc.private_db_subnet_ids
  rds_sg_id             = module.security_groups.rds_sg_id

  db_name        = var.db_name
  db_username    = var.db_username
  instance_class = var.db_instance_class

  allocated_storage     = 20
  max_allocated_storage = 50

  multi_az = false
}

module "ec2" {
  source = "./modules/ec2"

  project_name  = "vitmio"
  instance_type = var.bastion_instance_type

  public_subnet_id = module.vpc.public_subnet_ids[0]

  bastion_sg_id = module.security_groups.bastion_sg_id

  iam_instance_profile = module.iam.bastion_instance_profile_name

  public_key_path  = var.public_key_path
  root_volume_size = 20
}

module "ebs" {
  source = "./modules/ebs"

  project_name = "vitmio"

  availability_zone = module.ec2.bastion_availability_zone

  instance_id = module.ec2.bastion_instance_id

  volume_size = var.ebs_volume_size
  volume_type = "gp3"

  device_name = "/dev/sdf"
}

module "asg" {
  source = "./modules/asg"

  project_name     = "vitmio"
  ecs_cluster_name = var.ecs_cluster_name

  instance_type = var.ecs_instance_type

  private_app_subnet_ids = module.vpc.private_app_subnet_ids

  ecs_instance_sg_id = module.security_groups.ecs_instance_sg_id

  iam_instance_profile = module.iam.ecs_instance_profile_name

  key_name = module.ec2.key_name

  min_size         = var.ecs_min_size
  desired_capacity = var.ecs_desired_capacity
  max_size         = var.ecs_max_size

  root_volume_size = 30
}

module "alb" {
  source = "./modules/alb"

  project_name = "vitmio"

  vpc_id = module.vpc.vpc_id

  public_subnet_ids = module.vpc.public_subnet_ids

  alb_sg_id = module.security_groups.alb_sg_id

  target_port       = 80
  health_check_path = "/"

  enable_deletion_protection = false
}

module "ecs" {
  source = "./modules/ecs"

  project_name     = "vitmio"
  ecs_cluster_name = var.ecs_cluster_name

  asg_arn = module.asg.asg_arn

  target_capacity = 80

  minimum_scaling_step_size = 1
  maximum_scaling_step_size = 2

  instance_warmup_period = 300
}

module "eks" {
  source = "./modules/eks"

  project_name = "vitmio"
  cluster_name = var.eks_cluster_name

  cluster_role_arn = module.iam.eks_cluster_role_arn
  node_role_arn    = module.iam.eks_node_role_arn

  private_app_subnet_ids = module.vpc.private_app_subnet_ids

  eks_node_sg_id = module.security_groups.eks_node_sg_id

  admin_cidr = var.admin_cidr

  instance_types = var.eks_instance_types

  min_size     = var.eks_min_size
  desired_size = var.eks_desired_size
  max_size     = var.eks_max_size

  disk_size = var.eks_disk_size

  s3_access_policy_arn = module.iam.s3_access_policy_arn

  bastion_role_arn = module.iam.bastion_role_arn
  sns_topic_arn    = module.cloudwatch.sns_topic_arn

  application_secrets_policy_arn = module.iam.application_secrets_policy_arn

  depends_on = [
    module.iam,
    module.vpc
  ]
}

resource "aws_vpc_security_group_ingress_rule" "bastion_eks_api" {
  security_group_id = module.eks.cluster_security_group_id

  referenced_security_group_id = module.security_groups.bastion_sg_id

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  description = "Allow Bastion Access To EKS API"
}

module "cloudwatch" {
  source = "./modules/cloudwatch"

  project_name = "vitmio"
  aws_region   = "us-east-1"

  alert_email = var.alert_email

  bastion_instance_id = module.ec2.bastion_instance_id

  ecs_cluster_name = module.ecs.cluster_name
  eks_cluster_name = module.eks.cluster_name

  rds_instance_id = module.rds.db_instance_id

  alb_arn_suffix = module.alb.alb_arn_suffix

  blue_target_group_arn_suffix = module.alb.blue_target_group_arn_suffix

  green_target_group_arn_suffix = module.alb.green_target_group_arn_suffix

  log_retention_days = var.log_retention_days

  cpu_threshold    = var.cpu_threshold
  memory_threshold = var.memory_threshold
}

