# Ticket: [Terraform + GHA] Create EKS Cluster on AWS

## Overview

This ticket covers the creation and configuration of an Amazon Elastic Kubernetes Service (EKS) cluster from scratch. The work includes the setup of self-managed nodes, AWS SSO integration for cluster access, and the automation of resources using Terraform. Additionally, configuration of EKS add-ons and the `aws-auth` ConfigMap for access management is included.

## Tasks Completed

1. **VPC Creation:**
   - Created a Virtual Private Cloud (VPC) with both public and private subnets.
   - Configured route tables and route table associations using Terraform.

2. **EKS Cluster Setup:**
   - Provisioned an EKS cluster using Terraform.
   - Created necessary roles for the EKS cluster and worker nodes.

3. **Worker Node Setup:**
   - Set up self-managed worker nodes with an Auto Scaling Group (ASG).
   - Configured security groups for the worker nodes to ensure proper communication.

4. **AWS SSO Integration:**
   - Configured AWS SSO to manage user authentication and access to the cluster.
   - Integrated the cluster with AWS SSO for streamlined role assumption and management.

5. **EKS Add-ons:**
   - Installed and configured essential EKS add-ons, such as the AWS VPC CNI, CoreDNS, and KubeProxy.

6. **`aws-auth` ConfigMap Configuration:**
   - Configured the `aws-auth` ConfigMap to enable role-based access control for users and groups.
   - Implemented troubleshooting steps to resolve permission issues with SSO integration, ensuring that the necessary roles and policies were properly attached.

7. **Terraform Automation:**
   - Created a modular Terraform setup using child and root modules for better organization and testability.
   - Automated the creation of AWS resources, including VPC, EKS cluster, worker nodes, and IAM roles.

8. **GitHub Actions (GHA) Integration:**
   - Used GitHub Actions (GHA) to automate the deployment process, ensuring continuous integration and deployment.
   - Configured workflows to run Terraform commands for resource provisioning and updates.
   - Integrated GHA for automated testing and validation of infrastructure changes.

9. **NGINX Ingress Controller Deployment:**
   - Deployed the NGINX Ingress Controller to the EKS cluster using its official documentation and manifest files.

## Challenges and Solutions

1. **Accessing the Cluster as Admin** 🔒:
   - I initially didn't add `bootstrap_cluster_creator_admin_permissions = true` to my Terraform configuration. This caused issues where I couldn't access the cluster, even though I was set as an admin.
   - **Solution**: Added the missing configuration to grant admin permissions to access the cluster.

2. **Self-Managed Nodes Not Joining the Cluster** 🛠:
   - The `user_data` script for my self-managed nodes contained an error. I used a variable instead of referencing `aws_eks_cluster.eks_cluster.name`, causing the nodes not to join the cluster.
   - **Solution**: Corrected the script to properly reference the cluster name with `${aws_eks_cluster.eks_cluster.name}`.

## Tools Used

- **Terraform:** For provisioning and managing AWS resources.
- **AWS SSO:** For user authentication and access management.
- **EKS:** For container orchestration and Kubernetes management.
- **AWS IAM:** For role and policy management.
- **GitHub Actions (GHA):** For automating deployment, CI/CD workflows, and Terraform integration.
