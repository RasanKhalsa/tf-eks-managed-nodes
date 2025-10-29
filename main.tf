# Determine private and public subnets
locals {
  # Try tag-based identification first
  private_subnet_ids_by_tag = data.aws_subnets.private.ids
  public_subnet_ids_by_tag  = data.aws_subnets.public.ids
  
  # Fallback: identify by route table (subnets with IGW route are public)
  private_subnet_ids_by_route = [
    for subnet_id, route_table in data.aws_route_table.subnet_route_tables : subnet_id
    if !contains([for route in route_table.routes : route.gateway_id], "igw-*") &&
       !contains([for route in route_table.routes : true if can(regex("^igw-", route.gateway_id))], true)
  ]
  
  public_subnet_ids_by_route = [
    for subnet_id, route_table in data.aws_route_table.subnet_route_tables : subnet_id
    if contains([for route in route_table.routes : true if can(regex("^igw-", route.gateway_id))], true)
  ]
  
  # Use tag-based if available, otherwise use route-based
  private_subnet_ids = length(local.private_subnet_ids_by_tag) > 0 ? local.private_subnet_ids_by_tag : local.private_subnet_ids_by_route
  public_subnet_ids  = length(local.public_subnet_ids_by_tag) > 0 ? local.public_subnet_ids_by_tag : local.public_subnet_ids_by_route
  
  # EKS cluster needs both private and public subnets for full functionality
  cluster_subnet_ids = concat(local.private_subnet_ids, local.public_subnet_ids)
  
  # Worker nodes should use private subnets for security
  worker_subnet_ids = local.private_subnet_ids
}



# Security group for EKS cluster
resource "aws_security_group" "eks_cluster_sg" {
  name_prefix = "${var.cluster_name}-cluster-sg"
  vpc_id      = data.aws_vpc.selected.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.cluster_name}-cluster-sg"
  }
}

# EKS Cluster
resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn
  version  = "1.32"

  vpc_config {
    subnet_ids              = local.cluster_subnet_ids
    endpoint_private_access = true
    endpoint_public_access  = true
    security_group_ids      = [aws_security_group.eks_cluster_sg.id]
  }

  # Enable logging
  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
  ]

  tags = {
    Name = var.cluster_name
  }
}
# Managed Node Group - Simple approach
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.cluster_name}-managed-nodes"
  node_role_arn   = aws_iam_role.managed_node_group.arn
  subnet_ids      = local.worker_subnet_ids

  capacity_type  = "ON_DEMAND"
  instance_types = var.managed_node_group_instance_types

  scaling_config {
    desired_size = var.managed_node_group_desired_size
    max_size     = var.managed_node_group_max_size
    min_size     = var.managed_node_group_min_size
  }

  update_config {
    max_unavailable = 1
  }

  depends_on = [
    aws_iam_role_policy_attachment.managed_node_group_worker,
    aws_iam_role_policy_attachment.managed_node_group_cni,
    aws_iam_role_policy_attachment.managed_node_group_registry,
    aws_iam_role_policy_attachment.managed_node_group_ssm,
  ]

  tags = {
    Name = "${var.cluster_name}-managed-nodes"
  }
}