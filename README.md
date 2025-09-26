# Terraform-ASG
Terraform AWS Auto Scaling with Launch Template A simple yet powerful Terraform setup to deploy a scalable web environment on AWS using a Launch Template and Auto Scaling Group. Includes CloudWatch CPU alarms and scaling policies to automatically scale EC2 instances up or down based on load.
Terraform AWS Auto Scaling with Launch Template
Overview

This repository demonstrates a Terraform Infrastructure-as-Code (IaC) setup for deploying a highly available, scalable web environment on AWS.

The infrastructure includes:

Default VPC & subnets (ap-south-1a & ap-south-1b)

Security Group allowing HTTP (80) & SSH (22)

Launch Template with Ubuntu AMI and Apache Web Server

Auto Scaling Group (ASG) with dynamic scale-out and scale-in policies based on CPU utilization

CloudWatch Alarms to trigger ASG scaling automatically

This setup provides a hands-on example of dynamic auto-scaling based on real-time load, ideal for production-ready cloud architectures.

Architecture
             ┌─────────────────────┐
             │   Load / Stress      │
             └─────────┬───────────┘
                       │
               ┌───────▼────────┐
               │   Auto Scaling  │
               │   Group (ASG)   │
               └───────┬────────┘
                       │
        ┌──────────────┴───────────────┐
        │                              │
   EC2 Instance 1                   EC2 Instance 2
   (Apache Web Server)              (Apache Web Server)


ASG ensures that instances scale automatically based on CPU utilization.

CloudWatch monitors CPU metrics and triggers scale-out (>60%) or scale-in (<20%) policies.

Prerequisites

Terraform ≥ 1.5.0

AWS CLI configured with proper IAM permissions

Existing SSH key pair (ebsinstancekry) in ap-south-1

Ubuntu AMI (ami-02d26659fd82cf299) in ap-south-1

How to Deploy

Clone the repository

git clone https://github.com/<username>/terraform-aws-asg.git
cd terraform-aws-asg


Initialize Terraform

terraform init


Plan the deployment

terraform plan


Apply the configuration

terraform apply


Confirm with yes when prompted.

Terraform will create the security group, launch template, ASG, and CloudWatch alarms.

Testing Auto Scaling

SSH into any ASG instance:

ssh -i ebsinstancekry.pem ubuntu@<public-ip>


Generate CPU load for testing scale-out:

sudo apt-get install -y stress
stress --cpu 1 --timeout 300


Monitor ASG:

terraform output asg_instance_public_ips


New instances will be launched automatically when CPU exceeds threshold.

Scale-in occurs when CPU drops below threshold.

Outputs

asg_name: Name of the Auto Scaling Group

asg_instance_public_ips: Public IP addresses of all running ASG instances

Notes

Uses default VPC & subnets for simplicity and ease of deployment.

t2.micro instances are burstable; CPU may not sustain high load long enough without credits.

CloudWatch alarms and scaling policies ensure dynamic scaling without manual intervention.

Apache web server is installed and configured automatically via user-data in the launch template.

Author

Kuldeep Vighane – Cloud Engineer | DevOps Enthusiast

Terraform | AWS | Auto Scaling | Cloud Architecture
