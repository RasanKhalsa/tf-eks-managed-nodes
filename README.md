# EKS Cluster with Managed Node Groups

A production-ready Amazon EKS cluster deployment using Terraform with managed node groups, essential add-ons, and Karpenter autoscaling support.

## Architecture Overview

This solution deploys a complete EKS cluster with the following components:

- **EKS Control Plane** (v1.32) with comprehensive logging
- **Managed Node Groups** deployed in private subnets for security
- **Essential EKS Add-ons** with dedicated IAM roles
- **OIDC Provider** for service account authentication
- **Karpenter** for advanced autoscaling (optional)

## Features

### 🔐 Security Best Practices
- Managed node groups deployed in **private subnets** only
- **Dedicated IAM roles** for each component (least privilege principle)
- **OIDC provider** for secure service account authentication
- **Security groups** with minimal required access

### 🚀 Production Ready
- **Multi-AZ deployment** for high availability
- **Comprehensive logging** enabled for audit and troubleshooting
- **Latest EKS add-on versions** automatically selected
- **Proper resource tagging** for cost allocation and management

### 📦 Essential Add-ons Included
- **VPC CNI** - Pod networking with dedicated IAM role
- **CoreDNS** - Cluster DNS resolution
- **kube-proxy** - Network proxy for services
- **EBS CSI Driver** - Persistent volume support with dedicated IAM role

### ⚡ Autoscaling Options
- **Managed Node Group** scaling (basic)

## Prerequisites

- AWS CLI configured with appropriate permissions
- Terraform >= 1.0
- kubectl (for cluster management)
- Existing VPC with public and private subnets

## VPC Requirements

Your existing VPC should have:
- ✅ **2+ private subnets** (for worker nodes) with NAT gateway access
- ✅ **2+ public subnets** (for load balancers)
- ✅ **Multi-AZ distribution** for high availability
- ✅ **Proper subnet tagging** (optional but recommended)

## Quick Start

### 1. Configure Variables

Copy and customize the terraform variables:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:
```hcl
# Required
cluster_name = "my-eks-cluster"
vpc_id       = "vpc-12345678"  # Your existing VPC ID

# Optional - customize as needed
managed_node_group_instance_types = ["t3.medium"]
managed_node_group_desired_size   = 2
managed_node_group_min_size       = 1
managed_node_group_max_size       = 4
```


### 2. Deploy the Cluster

```bash
# Initialize Terraform
terraform init

# Review the deployment plan
terraform plan

# Deploy the cluster
terraform apply
```

### 3. Configure kubectl

```bash
# Update kubeconfig
aws eks update-kubeconfig --region <your-region> --name <cluster-name>

# Verify cluster access
kubectl get nodes
kubectl get pods -n kube-system
```

## File Structure

```
├── main.tf              # EKS cluster and managed node group
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── terraform.tfvars     # Variable values (customize this)
├── provider.tf          # AWS provider configuration
├── data.tf              # Data sources for VPC and subnets
├── iam.tf               # IAM roles and policies
├── addons.tf            # EKS add-ons configuration
└── README.md            # This file
```

## Configuration Details

### Subnet Selection Strategy

The configuration automatically identifies private and public subnets using:

1. **Tag-based detection** - Looks for "private"/"public" in subnet names
2. **Route table analysis** - Subnets with IGW routes are public
3. **Fallback logic** - Uses all subnets if detection fails

### IAM Roles Architecture

```
EKS Cluster ──────────► Cluster IAM Role (EKS permissions)
VPC CNI Pods ─────────► VPC CNI IAM Role (ENI permissions)
EBS CSI Pods ─────────► EBS CSI IAM Role (EBS permissions)
Worker Nodes ─────────► Node Group IAM Role (EC2 permissions)
```

Each component has dedicated IAM roles following the principle of least privilege.

### Add-ons Configuration

All add-ons are configured with:
- **Latest versions** automatically selected
- **Conflict resolution** set to OVERWRITE for updates
- **Service account roles** for secure AWS API access
- **Proper dependencies** to ensure correct deployment order

## Outputs

After deployment, you'll get important cluster information:

```bash
terraform output cluster_endpoint
terraform output cluster_certificate_authority_data
terraform output private_subnet_ids
terraform output public_subnet_ids
```

## Post-Deployment

### Verify Cluster Health

```bash
# Check cluster status
kubectl get nodes
kubectl get pods -n kube-system

# Verify add-ons
kubectl get daemonset aws-node -n kube-system
kubectl get deployment ebs-csi-controller -n kube-system
kubectl get deployment coredns -n kube-system
```

### Test EBS CSI Driver

```bash
# Create a test PVC
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: test-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  storageClassName: gp2
EOF

# Check if PVC is bound
kubectl get pvc test-pvc
```

## Troubleshooting

### Common Issues

1. **EBS CSI Permission Errors**
   ```bash
   # Check EBS CSI controller logs
   kubectl logs -n kube-system -l app=ebs-csi-controller -c ebs-plugin
   ```

2. **VPC CNI Issues**
   ```bash
   # Check VPC CNI logs
   kubectl logs -n kube-system -l k8s-app=aws-node
   ```

3. **Node Group Not Ready**
   ```bash
   # Check node group status
   aws eks describe-nodegroup --cluster-name <cluster-name> --nodegroup-name <nodegroup-name>
   ```

### Subnet Configuration Issues

If nodes fail to join the cluster, verify:
- Private subnets have NAT gateway routes
- Security groups allow required traffic
- Subnets are in different AZs

## Cost Optimization

- **Managed node groups** use On-Demand instances by default
- Consider **Spot instances** for non-critical workloads
- Use **Karpenter** for intelligent instance selection
- **Right-size** instance types based on workload requirements

## Security Considerations

- Worker nodes are deployed in **private subnets** only
- Each component has **minimal required permissions**
- **OIDC provider** enables secure service account authentication
- **Security groups** follow least privilege access

## Cleanup

To destroy the cluster and all resources:

```bash
# Destroy  cluster
terraform destroy
```

**Warning**: This will delete all cluster data. Ensure you have backups of any important data.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues and questions:
- Check the troubleshooting section above
- Review AWS EKS documentation
- Open an issue in this repository

---

**Note**: This configuration is designed for production use but should be reviewed and customized based on your specific security and compliance requirements.