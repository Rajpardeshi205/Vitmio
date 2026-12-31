resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = var.kubernetes_version

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  vpc_config {
    subnet_ids = var.private_app_subnet_ids

    endpoint_private_access = true
    endpoint_public_access  = true

    public_access_cidrs = [
      var.admin_cidr
    ]
  }

  enabled_cluster_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]

  tags = {
    Name    = var.cluster_name
    Project = var.project_name
  }

  depends_on = [
    aws_cloudwatch_log_group.control_plane
  ]
}

resource "aws_launch_template" "nodes" {
  name_prefix = "${var.project_name}-eks-node-"

  vpc_security_group_ids = [
    var.eks_node_sg_id,
    aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
  ]

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = var.disk_size
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name    = "${var.project_name}-eks-worker"
      Project = var.project_name
    }
  }

  tag_specifications {
    resource_type = "volume"

    tags = {
      Name = "${var.project_name}-eks-worker-volume"
    }
  }
}

resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.project_name}-node-group"
  node_role_arn   = var.node_role_arn

  subnet_ids = var.private_app_subnet_ids

  instance_types = var.instance_types
  capacity_type  = "ON_DEMAND"
  ami_type       = "AL2023_x86_64_STANDARD"

  scaling_config {
    min_size     = var.min_size
    desired_size = var.desired_size
    max_size     = var.max_size
  }

  launch_template {
    id      = aws_launch_template.nodes.id
    version = aws_launch_template.nodes.latest_version
  }

  update_config {
    max_unavailable = 1
  }

  labels = {
    environment = "vitmio"
    workload    = "application"
  }

  lifecycle {
    ignore_changes = [
      scaling_config[0].desired_size
    ]
  }

  tags = {
    Name    = "${var.project_name}-node-group"
    Project = var.project_name
  }
}

resource "aws_eks_addon" "main" {
  for_each = toset([
    "vpc-cni",
    "coredns",
    "kube-proxy",
    "eks-pod-identity-agent"
  ])

  cluster_name = aws_eks_cluster.main.name
  addon_name   = each.key

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"

  depends_on = [
    aws_eks_node_group.main
  ]

  tags = {
    Project = var.project_name
  }
}

resource "aws_iam_role" "backend_pod" {
  name = "${var.project_name}-eks-backend-pod-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "pods.eks.amazonaws.com"
      }

      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "backend_s3" {
  role       = aws_iam_role.backend_pod.name
  policy_arn = var.s3_access_policy_arn
}

resource "aws_eks_pod_identity_association" "backend" {
  cluster_name = aws_eks_cluster.main.name

  namespace       = "vitmio"
  service_account = "vitmio-backend"

  role_arn = aws_iam_role.backend_pod.arn

  depends_on = [
    aws_eks_addon.main,
    aws_iam_role_policy_attachment.backend_s3
  ]
}

resource "aws_eks_access_entry" "bastion" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = var.bastion_role_arn

  type = "STANDARD"
}

resource "aws_eks_access_policy_association" "bastion" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_eks_access_entry.bastion.principal_arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

resource "aws_cloudwatch_log_group" "control_plane" {
  name = "/aws/eks/${var.cluster_name}/cluster"

  retention_in_days = 7

  tags = {
    Project = var.project_name
  }
}

resource "aws_iam_policy" "alb_controller" {
  name        = "${var.project_name}-alb-controller-policy"
  description = "IAM permissions for AWS Load Balancer Controller"

  policy = file("${path.module}/alb-iam-policy.json")
}

resource "aws_iam_role" "alb_controller" {
  name = "${var.project_name}-alb-controller-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "pods.eks.amazonaws.com"
        }

        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "alb_controller" {
  role       = aws_iam_role.alb_controller.name
  policy_arn = aws_iam_policy.alb_controller.arn
}

resource "aws_eks_pod_identity_association" "alb_controller" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = aws_iam_role.alb_controller.arn

  depends_on = [
    aws_iam_role_policy_attachment.alb_controller
  ]
}

# Grafana Pod Identity IAM Role

resource "aws_iam_role" "grafana" {
  name = "${var.project_name}-grafana-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "pods.eks.amazonaws.com"
        }

        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
      }
    ]
  })

  tags = {
    Name    = "${var.project_name}-grafana-role"
    Project = var.project_name
  }
}

# CloudWatch Read-Only Permissions

resource "aws_iam_role_policy_attachment" "grafana_cloudwatch" {
  role       = aws_iam_role.grafana.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchReadOnlyAccess"
}

# Additional Resource Discovery Permissions

resource "aws_iam_role_policy" "grafana_discovery" {
  name = "${var.project_name}-grafana-discovery"
  role = aws_iam_role.grafana.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeRegions",
          "ec2:DescribeTags",
          "tag:GetResources"
        ]

        Resource = "*"
      }
    ]
  })
}

# Associate Grafana Service Account With IAM Role

resource "aws_eks_pod_identity_association" "grafana" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "monitoring"
  service_account = "grafana"
  role_arn        = aws_iam_role.grafana.arn

  depends_on = [
    aws_iam_role_policy_attachment.grafana_cloudwatch,
    aws_iam_role_policy.grafana_discovery
  ]
}

# Alertmanager IAM Role

resource "aws_iam_role" "alertmanager" {
  name = "${var.project_name}-alertmanager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "pods.eks.amazonaws.com"
        }

        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
      }
    ]
  })

  tags = {
    Name    = "${var.project_name}-alertmanager-role"
    Project = var.project_name
  }
}

# Allow Alertmanager To Publish SNS Notifications

resource "aws_iam_role_policy" "alertmanager_sns" {
  name = "${var.project_name}-alertmanager-sns"
  role = aws_iam_role.alertmanager.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "sns:Publish"
        ]

        Resource = var.sns_topic_arn
      }
    ]
  })
}

# Alertmanager Pod Identity Association

resource "aws_eks_pod_identity_association" "alertmanager" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "monitoring"
  service_account = "vitmio-alertmanager"
  role_arn        = aws_iam_role.alertmanager.arn

  depends_on = [
    aws_iam_role_policy.alertmanager_sns
  ]
}

# Attach Application Secrets Policy To Backend Pod Role

resource "aws_iam_role_policy_attachment" "backend_secrets" {
  role       = aws_iam_role.backend_pod.name
  policy_arn = var.application_secrets_policy_arn
}
