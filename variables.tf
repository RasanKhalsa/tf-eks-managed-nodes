variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "my-eks-cluster"
}

variable "vpc_id" {
  description = "ID of the existing VPC to use for EKS cluster"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.32"
}
variable "managed_node_group_instance_types" {
  description = "Instance types for managed node group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "managed_node_group_desired_size" {
  description = "Desired number of nodes in managed node group"
  type        = number
  default     = 2
}

variable "managed_node_group_max_size" {
  description = "Maximum number of nodes in managed node group"
  type        = number
  default     = 4
}

variable "managed_node_group_min_size" {
  description = "Minimum number of nodes in managed node group"
  type        = number
  default     = 1
}
# Removed bootstrap variables - using simple managed node group approach
