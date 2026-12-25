
# AWS Three-Tier Architecture with Terraform

## Project Overview

An automated AWS three-tier cloud infrastructure hosting a Flask REST API with PostgreSQL, load balancing, automatic scaling, secure networking and monitoring.

## Architecture

```mermaid
flowchart TD
    U[Internet Users] -->|HTTP 80| ALB[Application Load Balancer]

    subgraph VPC[AWS VPC - Frankfurt]
        subgraph Public[Public Subnets]
            ALB
            NAT[NAT Gateway]
        end

        subgraph Application[Private Application Subnets]
            EC2A[EC2 - Flask and Gunicorn]
            EC2B[EC2 - Scale-out Instance]
            ASG[Auto Scaling Group]
            ASG --> EC2A
            ASG --> EC2B
        end

        subgraph Database[Private Database Subnets]
            RDS[RDS PostgreSQL]
        end

        ALB -->|Port 8000| EC2A
        ALB -->|Port 8000| EC2B
        EC2A -->|Port 5432| RDS
        EC2B -->|Port 5432| RDS
        EC2A --> NAT
        EC2B --> NAT
    end

    SM[AWS Secrets Manager] -.-> EC2A
    SM -.-> EC2B
    CW[Amazon CloudWatch] --> ASG
    IAM[IAM Roles and SSM] -.-> EC2A
    IAM -.-> EC2B
```

## Technologies Used

- AWS VPC
- Public and Private Subnets
- Internet Gateway
- NAT Gateway
- EC2
- RDS PostgreSQL
- Application Load Balancer
- Auto Scaling Group
- EC2 Launch Template
- AWS Secrets Manager
- AWS IAM
- AWS Systems Manager
- Amazon CloudWatch
- Terraform
- Python
- Flask
- Gunicorn
- Linux and Bash
- Git and GitHub

## Key Features

- Infrastructure as Code using Terraform
- Network isolation across three tiers
- Deployment across two Availability Zones
- Private application instances without public IP addresses
- Private PostgreSQL database
- Automated application installation using EC2 user data
- Database credentials managed through AWS Secrets Manager
- Secure instance access through SSM Session Manager
- Encrypted EC2 and RDS storage
- Application Load Balancer health checks
- CPU-based automatic scaling
- CloudWatch monitoring and alarms

## Auto Scaling Configuration

| Parameter | Value |
|---|---|
| Minimum capacity | 1 |
| Initial desired capacity | 1 |
| Maximum capacity | 2 |
| Target CPU utilization | 50% |
| Scaling policy | Target Tracking |

## Testing Results

- Flask application returned HTTP 200 OK.
- PostgreSQL-backed tasks endpoint returned JSON data.
- EC2 target health checks succeeded.
- CPU stress testing triggered automatic scale-out.
- Auto Scaling increased capacity from one to two instances.
- Application remained accessible after scale-out.
- Automatic scale-in verification was pending at the end of testing.

## Deployment

Prerequisites:

- Terraform
- AWS CLI
- Configured AWS credentials
- Appropriate IAM permissions

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Test the Application

```bash
curl -i "$(terraform output -raw alb_url)/"
curl -i "$(terraform output -raw alb_url)/tasks"
```

## Cleanup

Review the destruction plan before removing resources.

```bash
terraform plan -destroy
terraform destroy
```

## Security

Terraform state files, credentials, private keys and temporary files are excluded from version control using .gitignore.

## Limitations

This is a cost-conscious educational cloud infrastructure project. It uses HTTP, a single-AZ database and a minimum capacity of one application instance. Production deployments should include HTTPS, database backups, stronger availability guarantees and additional security controls.

## Author

Masud

Cloud Computing | DevOps | Infrastructure Automation

