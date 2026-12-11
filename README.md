# AWS Cloud Infrastructure Project with Terraform

## Project Overview

This project demonstrates how to deploy and manage cloud infrastructure on Amazon Web Services (AWS) using Terraform.

The project includes a web application hosted on EC2, an Application Load Balancer, an Auto Scaling Group, a private network tier, an Amazon RDS MySQL database, AWS Secrets Manager, IAM permissions, and CloudWatch monitoring.

## Architecture

**AWS Region:** Europe (Stockholm) — `eu-north-1`

### Services Used

- **Amazon VPC:** Provides the project's isolated network.
- **Public and private subnets:** Separate public-facing and private resources across two Availability Zones.
- **Internet Gateway:** Provides internet connectivity for the public network.
- **Amazon EC2:** Hosts the website.
- **Application Load Balancer:** Distributes incoming HTTP traffic.
- **Auto Scaling Group:** Manages the EC2 web server capacity.
- **Launch Template:** Defines the configuration used to launch web instances.
- **Amazon RDS for MySQL:** Provides the relational database.
- **AWS Secrets Manager:** Stores database credentials.
- **AWS IAM:** Grants the EC2 role permission to retrieve the database secret.
- **Amazon CloudWatch:** Monitors the Auto Scaling Group with a metric alarm.
- **Terraform:** Provisions and manages the infrastructure as code.

## Architecture Flow

1. A visitor sends an HTTP request to the Application Load Balancer.
2. The load balancer forwards the request to a healthy EC2 web server.
3. The EC2 web server runs the website.
4. The RDS MySQL database is deployed in private subnets.
5. Database credentials are stored in Secrets Manager.
6. IAM permissions allow the EC2 role to retrieve the secret.
7. CloudWatch monitors the Auto Scaling Group.

## Deployment

### Prerequisites

- An AWS account
- Terraform installed
- AWS CLI installed and configured
- Git installed

### Steps

1. Clone this repository.
2. Configure AWS credentials locally.
3. Create your own `terraform.tfvars` file using the example as a guide.
4. Initialize Terraform:

   ```bash
   terraform init
   ```

5. Validate the configuration:

   ```bash
   terraform validate
   ```

6. Review the proposed infrastructure changes:

   ```bash
   terraform plan
   ```

7. Deploy the infrastructure:

   ```bash
   terraform apply
   ```

8. Review the Terraform outputs to find the website URL and resource information.

## Testing

The project was tested by:

- Opening the website through the Application Load Balancer.
- Checking the EC2 instance health in the Auto Scaling Group.
- Checking the target group's health status.
- Verifying that the RDS database was available.
- Verifying the Secrets Manager secret and IAM configuration.
- Checking the CloudWatch alarm.

## Security Considerations

- The database is configured as private rather than publicly accessible.
- The RDS security group restricts database access to the web server security group.
- Database credentials are stored in AWS Secrets Manager.
- IAM permissions grant access to the required secret.
- Terraform state and variable files must not be committed to GitHub.

## Cost Management

AWS resources can generate charges while running. Review the resources created before deployment.

When testing is complete, destroy the Terraform-managed infrastructure if it is no longer needed:

```bash
terraform destroy
```

Review the destruction plan carefully before confirming. Verify in the AWS Console that billable resources have been removed.

## Skills Demonstrated

- AWS networking and VPC design
- Infrastructure as Code with Terraform
- EC2 and Auto Scaling
- Application Load Balancing
- Amazon RDS and database security
- Secrets Manager and IAM
- CloudWatch monitoring
- Infrastructure testing and cost awareness

## Project Status

Core infrastructure deployed and website tested. Project documentation and final GitHub publication are in progress.
