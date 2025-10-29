# Copy this file to terraform.tfvars and customize the values

aws_region                        = "us-east-1"
cluster_name                      = "karpenter-eks-cluster"
vpc_id                            = "*******" # e.g., vpc-0abcd1234efgh5678
managed_node_group_instance_types = ["t3.medium"]
managed_node_group_desired_size   = 1
managed_node_group_max_size       = 4
managed_node_group_min_size       = 1
# Removed bootstrap configuration - using standard managed node group
