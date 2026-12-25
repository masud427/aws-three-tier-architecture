
# AWS Three-Tier Architecture with Terraform and Auto Scaling

A cloud infrastructure project demonstrating the automated deployment of a secure, scalable three-tier application on Amazon Web Services (AWS) using Terraform.

The project implements network isolation, load balancing, automatic scaling, managed database services, secure credential management, and infrastructure lifecycle management.

## Project Objectives

- Provision AWS infrastructure using Infrastructure as Code (IaC).
- Implement a secure three-tier cloud architecture.
- Separate public, application, and database network layers.
- Deploy a Python Flask REST API.
- Integrate Amazon RDS PostgreSQL.
- Distribute application traffic using an Application Load Balancer.
- Implement CPU-based automatic scaling.
- Manage database credentials securely.
- Validate infrastructure functionality through practical testing.
- Minimize cloud costs through automated resource cleanup.

## Architecture

```mermaid
flowchart TD
    U[Users / Internet] --> IGW[Internet Gateway]

    subgraph VPC[AWS VPC - Frankfurt]
        subgraph PUB[Public Subnets]
            ALB[Application Load Balancer]
            NAT[NAT Gateway]
        end

        subgraph APP[Private Application Subnets]
            ASG[Auto Scaling Group]
            EC1[EC2 - Flask and Gunicorn]
            EC2[Additional EC2 Instance]
            ASG --> EC1
            ASG --> EC2
        end

        subgraph DB[Private Database Subnets]
            RDS[(Amazon RDS PostgreSQL)]
        end

        ALB --> EC1
        ALB --> EC2
        EC1 --> RDS
        EC2 --> RDS
        EC1 -. Outbound Internet .-> NAT
        EC2 -. Outbound Internet .-> NAT
    end

    IGW --> ALB
    NAT --> IGW

    SM[AWS Secrets Manager] -. Database Credentials .-> EC1
    SM -. Database Credentials .-> EC2

    CW[Amazon CloudWatch] -. CPU-Based Scaling .-> ASG

    IAM[AWS IAM] -. Instance Permissions .-> EC1
    IAM -. Instance Permissions .-> EC2

    TF[Terraform] -. Infrastructure Provisioning .-> VPC
```

## Three-Tier Architecture

| Tier | AWS Components | Responsibility |
|---|---|---|
| Presentation Tier | Application Load Balancer, Public Subnets | Receives and distributes incoming traffic |
| Application Tier | EC2, Auto Scaling Group, Flask, Gunicorn | Processes application requests and business logic |
| Database Tier | Amazon RDS PostgreSQL, Private Subnets | Stores and retrieves application data |

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure platform |
| Terraform | Infrastructure as Code |
| Amazon VPC | Isolated virtual network |
| Amazon EC2 | Application compute resources |
| Amazon RDS | Managed PostgreSQL database |
| Application Load Balancer | Traffic distribution and health checks |
| Auto Scaling Group | Dynamic application capacity |
| Amazon CloudWatch | Monitoring and scaling metrics |
| AWS IAM | Access and permission management |
| AWS Secrets Manager | Secure database credential management |
| NAT Gateway | Outbound internet access for private resources |
| Internet Gateway | Internet connectivity for public resources |
| Security Groups | Network access control |
| Python | Application programming language |
| Flask | REST API framework |
| Gunicorn | Python WSGI application server |
| PostgreSQL | Relational database |
| Git and GitHub | Version control and documentation |
| Linux | Application and infrastructure management |

## Repository Structure

```text
aws-three-tier-architecture/
├── app/
├── scripts/
├── screenshots/
│   ├── 01-terraform-apply-asg.png
│   ├── 02-rds-database.png
│   ├── 03-alb-healthy-targets.png
│   ├── 04-api-response.png
│   ├── 05-autoscaling-baseline.png
│   ├── 06-scale-out.png
│   ├── 07-scale-in.png
│   ├── 08-scale-in-activity.png
│   ├── 09-terraform-destroy.png
│   └── README.md
├── .gitignore
├── .terraform.lock.hcl
├── alb.tf
├── ami.tf
├── asg.tf
├── iam-secrets.tf
├── iam.tf
├── igw.tf
├── launch-template.tf
├── nat.tf
├── provider.tf
├── rds.tf
├── route-tables.tf
├── scaling-policy.tf
├── security-groups.tf
├── subnets.tf
├── vpc.tf
└── README.md
```

## Infrastructure Components

### 1. Virtual Private Cloud

A dedicated Amazon VPC provides an isolated network environment for the application infrastructure.

The network is divided into public, private application, and private database subnets.

### 2. Public and Private Subnets

Public subnets host internet-facing infrastructure, including the Application Load Balancer and NAT Gateway.

Private application subnets host EC2 application instances.

Private database subnets host the PostgreSQL database without direct public internet access.

### 3. Internet Gateway and NAT Gateway

The Internet Gateway enables internet connectivity for public resources.

The NAT Gateway allows private application instances to initiate outbound internet connections without requiring public IP addresses.

### 4. Security Groups

Security groups control communication between infrastructure components.

| Source | Destination | Port |
|---|---|---|
| Internet | Application Load Balancer | 80 |
| Load Balancer | Flask Application | 8000 |
| Application Instances | PostgreSQL Database | 5432 |

The database is not directly accessible from the public internet.

### 5. EC2 Launch Template

The launch template defines the configuration used to create application instances.

It provides a consistent instance configuration for the Auto Scaling Group, including application initialization, networking, and IAM permissions.

### 6. Application Load Balancer

The Application Load Balancer distributes incoming HTTP requests across healthy application instances.

Health checks help prevent traffic from being routed to unhealthy targets.

### 7. Auto Scaling Group

The Auto Scaling Group manages application capacity automatically.

The project demonstrated:

- Initial capacity of one EC2 instance.
- Automatic scale-out from one to two instances.
- Automatic scale-in from two to one instance.
- Successful termination of an unnecessary instance.

### 8. Amazon RDS PostgreSQL

Amazon RDS provides the managed PostgreSQL database for persistent application data.

The database is deployed within private database subnets and accessed through the application tier.

### 9. AWS Secrets Manager and IAM

AWS Secrets Manager manages database credentials.

IAM roles and policies provide application instances with the permissions required to access the relevant secret.

This approach avoids relying on hardcoded database passwords in the application source code.

### 10. Amazon CloudWatch

Amazon CloudWatch monitors EC2 CPU utilization.

A target tracking scaling policy uses a CPU utilization target of 50 percent to adjust application capacity automatically.

## Application Overview

The application is a Python Flask REST API served using Gunicorn.

It communicates with the PostgreSQL database to manage task data.

Application port:

```text
8000
```

Verified API endpoint:

```text
GET /tasks
```

The application was accessed through the Application Load Balancer and successfully returned an HTTP 200 response.

## Request Flow

1. A user sends an HTTP request to the Application Load Balancer.
2. The load balancer selects a healthy EC2 application instance.
3. Gunicorn forwards the request to the Flask application.
4. The application retrieves database credentials through AWS Secrets Manager.
5. The application communicates with PostgreSQL.
6. PostgreSQL returns the requested data.
7. The application returns a response through the load balancer.

## Deployment Instructions

### Prerequisites

- AWS account
- AWS CLI
- Terraform
- Git
- Configured AWS credentials with appropriate permissions
- Linux or WSL environment

### Step 1: Clone the Repository

```bash
git clone https://github.com/masud427/aws-three-tier-architecture.git
cd aws-three-tier-architecture
```

### Step 2: Configure AWS

Configure an AWS CLI profile with the required permissions.

```bash
aws configure --profile my-aws-profile
export AWS_PROFILE=my-aws-profile
export AWS_DEFAULT_REGION=eu-central-1
```

Verify authentication:

```bash
aws sts get-caller-identity
```

### Step 3: Initialize Terraform

```bash
terraform init
```

### Step 4: Validate Configuration

```bash
terraform validate
```

### Step 5: Review Infrastructure Plan

```bash
terraform plan
```

### Step 6: Deploy Infrastructure

```bash
terraform apply
```

Review the proposed resources before confirming deployment.

### Step 7: Test the Application

After the application instances become healthy, obtain the Application Load Balancer DNS name from AWS.

```bash
curl -i http://YOUR-ALB-DNS/tasks
```

A successful request should return HTTP 200 and application data.

## Auto Scaling Testing

The Auto Scaling policy was tested by temporarily increasing CPU utilization on an application instance.

The following behavior was observed:

| Test | Result |
|---|---|
| Normal application load | One EC2 instance |
| Increased CPU utilization | Automatic scale-out |
| Increased application capacity | Two EC2 instances |
| Reduced CPU utilization | Automatic scale-in |
| Final application capacity | One EC2 instance |

The experiment demonstrates automatic infrastructure capacity adjustment based on workload.

## Deployment and Testing Evidence

The following screenshots were captured during actual infrastructure deployment, application verification, scaling tests, and resource cleanup.

Selected infrastructure identifiers were redacted for public sharing.

### 1. Terraform Deployment

Successful provisioning of the Auto Scaling Group using Terraform.

![Terraform Deployment](screenshots/01-terraform-apply-asg.png)

### 2. Amazon RDS PostgreSQL

The managed PostgreSQL database was deployed successfully with private network access.

![RDS PostgreSQL](screenshots/02-rds-database.png)

### 3. Application Load Balancer Health

Application instances successfully passed load balancer health checks.

![ALB Healthy Targets](screenshots/03-alb-healthy-targets.png)

### 4. Flask API Verification

The application successfully returned an HTTP 200 response and task data through the load balancer.

![Application Response](screenshots/04-api-response.png)

### 5. Auto Scaling Baseline

The initial Auto Scaling Group capacity was one EC2 instance.

![Auto Scaling Baseline](screenshots/05-autoscaling-baseline.png)

### 6. Automatic Scale-Out

Increased CPU utilization triggered automatic scaling from one to two instances.

![Automatic Scale-Out](screenshots/06-scale-out.png)

### 7. Automatic Scale-In

After CPU utilization decreased, the Auto Scaling Group returned to one instance.

![Automatic Scale-In](screenshots/07-scale-in.png)

### 8. Scaling Activity Verification

AWS scaling activity confirmed successful automatic instance termination.

![Scaling Activity](screenshots/08-scale-in-activity.png)

### 9. Infrastructure Cleanup

Terraform successfully destroyed all 35 remaining managed resources.

![Terraform Destroy](screenshots/09-terraform-destroy.png)

## Security Practices

- Network isolation using public and private subnets.
- Private application and database infrastructure.
- Security group-based traffic restrictions.
- IAM-based access management.
- Database credential management using AWS Secrets Manager.
- Terraform state and local cache files excluded from Git.
- Sensitive infrastructure identifiers redacted from screenshots.

## Cost Management

This project was deployed for educational and practical testing purposes.

AWS services such as EC2, RDS, NAT Gateway, Application Load Balancer, and Secrets Manager may generate charges.

After completing the experiments, the infrastructure was destroyed using:

```bash
terraform destroy
```

Terraform state was checked using:

```bash
terraform state list
```

The empty Terraform state confirmed that no resources remained under this project's Terraform management.

Additional AWS CLI checks were performed in the Frankfurt region for major infrastructure resources.

## Project Results

| Objective | Result |
|---|---|
| Terraform infrastructure deployment | Successful |
| Three-tier network architecture | Implemented |
| PostgreSQL database integration | Successful |
| Flask REST API deployment | Successful |
| Application Load Balancer health checks | Successful |
| Application HTTP response | HTTP 200 |
| Automatic scale-out | Successful |
| Automatic scale-in | Successful |
| Terraform infrastructure cleanup | Successful |

## Skills Demonstrated

- AWS Cloud Engineering
- Infrastructure as Code
- Cloud Networking
- Infrastructure Automation
- Linux Administration
- Application Deployment
- Database Integration
- Cloud Security Fundamentals
- Identity and Access Management
- Load Balancing
- Auto Scaling
- Cloud Monitoring
- Infrastructure Troubleshooting
- Cloud Cost Management

## Future Improvements

Potential production-oriented enhancements include:

- HTTPS using AWS Certificate Manager.
- Custom domain using Amazon Route 53.
- AWS WAF integration.
- CI/CD using GitHub Actions.
- Remote Terraform state using Amazon S3.
- Automated security scanning.
- Multi-AZ database deployment.
- Centralized application logging.
- Automated backup and disaster recovery.
- Infrastructure modularization using Terraform modules.

## Project Status

Completed and practically tested.

The AWS infrastructure has been decommissioned to minimize ongoing cloud costs. The source code and genuine testing evidence remain available for reference and reproducible deployment.

## Author

**Masud**

M.Eng. Information and Communications Engineering

Berliner Hochschule für Technik (BHT), Berlin, Germany

Interests: Cloud Engineering, DevOps, Infrastructure Automation, Cloud Security, and Artificial Intelligence.

GitHub: https://github.com/masud427

