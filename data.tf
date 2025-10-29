# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

# Use existing custom VPC
data "aws_vpc" "selected" {
  id = var.vpc_id
}

# Get private subnets (for worker nodes)
data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }
  
  filter {
    name   = "tag:Name"
    values = ["*private*", "*Private*"]
  }
}

# Get public subnets (for load balancers)
data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }
  
  filter {
    name   = "tag:Name"
    values = ["*public*", "*Public*"]
  }
}

# Fallback: get all subnets if tag-based filtering doesn't work
data "aws_subnets" "all" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }
}

# Get subnet details for route table analysis
data "aws_subnet" "all_subnets" {
  for_each = toset(data.aws_subnets.all.ids)
  id       = each.value
}

# Get route tables to identify private vs public subnets
data "aws_route_tables" "vpc_route_tables" {
  vpc_id = var.vpc_id
}

data "aws_route_table" "subnet_route_tables" {
  for_each  = toset(data.aws_subnets.all.ids)
  subnet_id = each.value
}
# Get latest addon versions
data "aws_eks_addon_version" "vpc_cni" {
  addon_name         = "vpc-cni"
  kubernetes_version = aws_eks_cluster.main.version
  most_recent        = true
}

data "aws_eks_addon_version" "coredns" {
  addon_name         = "coredns"
  kubernetes_version = aws_eks_cluster.main.version
  most_recent        = true
}

data "aws_eks_addon_version" "kube_proxy" {
  addon_name         = "kube-proxy"
  kubernetes_version = aws_eks_cluster.main.version
  most_recent        = true
}

data "aws_eks_addon_version" "ebs_csi" {
  addon_name         = "aws-ebs-csi-driver"
  kubernetes_version = aws_eks_cluster.main.version
  most_recent        = true
}