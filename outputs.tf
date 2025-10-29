output "cluster_id" {
  description = "EKS cluster ID"
  value       = aws_eks_cluster.main.cluster_id
}

output "cluster_arn" {
  description = "EKS cluster ARN"
  value       = aws_eks_cluster.main.arn
}

output "cluster_endpoint" {
  description = "Endpoint for EKS control plane"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_security_group_id" {
  description = "Security group ids attached to the cluster control plane"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "cluster_iam_role_name" {
  description = "IAM role name associated with EKS cluster"
  value       = aws_iam_role.eks_cluster_role.name
}

output "cluster_iam_role_arn" {
  description = "IAM role ARN associated with EKS cluster"
  value       = aws_iam_role.eks_cluster_role.arn
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data required to communicate with the cluster"
  value       = aws_eks_cluster.main.certificate_authority[0].data
}

output "cluster_primary_security_group_id" {
  description = "Cluster security group that was created by Amazon EKS for the cluster"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "vpc_id" {
  description = "ID of the VPC where the cluster is deployed"
  value       = data.aws_vpc.selected.id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets used for worker nodes"
  value       = local.private_subnet_ids
}

output "public_subnet_ids" {
  description = "IDs of the public subnets available for load balancers"
  value       = local.public_subnet_ids
}

output "cluster_subnet_ids" {
  description = "All subnet IDs used by the EKS cluster"
  value       = local.cluster_subnet_ids
}

output "worker_subnet_ids" {
  description = "Subnet IDs where worker nodes are deployed"
  value       = local.worker_subnet_ids
}

output "all_subnet_ids" {
  description = "List of all subnet IDs in the specified VPC"
  value       = data.aws_subnets.all.ids
}
output "oidc_provider_arn" {
  description = "ARN of the OIDC Provider for EKS"
  value       = aws_iam_openid_connect_provider.eks_oidc.arn
}

output "managed_node_group_arn" {
  description = "ARN of the EKS managed node group"
  value       = aws_eks_node_group.main.arn
}

output "managed_node_group_status" {
  description = "Status of the EKS managed node group"
  value       = aws_eks_node_group.main.status
}

output "vpc_cni_addon_arn" {
  description = "ARN of the VPC CNI EKS addon"
  value       = aws_eks_addon.vpc_cni.arn
}

output "coredns_addon_arn" {
  description = "ARN of the CoreDNS EKS addon"
  value       = aws_eks_addon.coredns.arn
}

output "kube_proxy_addon_arn" {
  description = "ARN of the kube-proxy EKS addon"
  value       = aws_eks_addon.kube_proxy.arn
}

output "ebs_csi_addon_arn" {
  description = "ARN of the EBS CSI EKS addon"
  value       = aws_eks_addon.ebs_csi.arn
}