# ===========================
#   VPC MODULE
# ===========================
module "vpc" {
  count              = var.created_on_main ? 1 : 0
  source             = "../../vpc-module"
  project_name       = var.project_name
  cidr_block         = var.cidr_block
  availability_zones = var.availability_zones
  public_subnets     = var.public_subnets
  private_subnets    = var.private_subnets
}

moved {
  from = module.vpc
  to   = module.vpc[0]
}

# ===========================
#   EKS MODULE
# ===========================
module "eks" {
  source                        = "../../eks-cluster-module"
  count                         = var.created_on_main ? 1 : 0
  public_subnet_ids             = module.vpc[0].public_subnet_ids
  vpc_id                        = module.vpc[0].vpc_id
  cluster_name                  = var.cluster_name
  kubernetes_version            = var.kubernetes_version
  max_session_duration_cluster  = var.max_session_duration_cluster
  eks_worker_node               = var.eks_worker_node
  instance_type                 = var.instance_type
  desired_capacity              = var.desired_capacity
  max_size                      = var.max_size
  min_size                      = var.min_size
  on_demand_base_capacity       = var.on_demand_base_capacity
  on_demand_percentage          = var.on_demand_percentage
  spot_max_price                = var.spot_max_price
  key_name                      = var.key_name
  sso_admin_role                = var.sso_admin_role
  github_actions_cicd_role      = var.github_actions_cicd_role
  github_actions_terraform_role = var.github_actions_terraform_role
}


moved {
  from = module.eks
  to   = module.eks[0]
}

data "aws_eks_cluster_auth" "eks_cluster_auth" {
  name  = module.eks[0].cluster_name
  count = var.created_on_main ? 1 : 0
}

provider "kubernetes" {
  host                   = length(module.eks) > 0 ? module.eks[0].eks_cluster_endpoint : null
  cluster_ca_certificate = length(module.eks) > 0 ? base64decode(module.eks[0].eks_cluster_certificate_authority_data) : null
  token                  = length(data.aws_eks_cluster_auth.eks_cluster_auth) > 0 ? data.aws_eks_cluster_auth.eks_cluster_auth[0].token : null
}

data "aws_caller_identity" "current" {}

resource "kubernetes_config_map" "aws_auth" {
  count = var.created_on_main ? 1 : 0
  metadata {
    name      = "aws-auth"
    namespace = "kube-system"
  }

  depends_on = [
    module.eks
  ]

  data = {
    mapRoles = <<EOT
- rolearn: ${module.eks[0].eks_worker_role_arn}
  username: system:node:{{EC2PrivateDNSName}}
  groups:
    - system:bootstrappers
    - system:nodes
    - system:masters
- rolearn: arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.sso_admin_role}
  username: devops-users
  groups:
    - system:masters
- rolearn: arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.github_actions_cicd_role}
  username: cicd
  groups:
    - system:masters
- rolearn: arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.github_actions_terraform_role}
  username: terraform
  groups:
    - system:masters
- rolearn: ${module.developer_prod_role[0].aws_iam_role_arn}
  username: developer-readonly-user
  groups:
    - system:authenticated
EOT
  }
}

moved {
  from = module.eks[0].kubernetes_config_map.aws_auth
  to   = kubernetes_config_map.aws_auth[0]
}

