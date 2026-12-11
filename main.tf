terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}
## 1. Create VPC
resource "aws_vpc" "main1" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "cloud-project-vpc"
    Environment = "learning"
  }
}
## CREATE PUBLIC SUBNET
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "cloud-project-vpc"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main1.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "cloud-project-public-subnet"
  }
}

# 3. Create Internet Gateway

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main1.id

  tags = {
    Name = "cloud-project-igw"
  }
}

# 4. Create Public Route Table

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "cloud-project-public-rt"
  }
}

# 5. Associate Public Route Table

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# 6. Create Web Security Group

resource "aws_security_group" "web" {
  name        = "cloud-project-web-sg"
  description = "Allow HTTP and HTTPS traffic"
  vpc_id      = aws_vpc.main1.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cloud-project-web-sg"
  }
}


# 1. Find the latest Amazon Linux 2023 AMI

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 2. Create Web Server Security Group

resource "aws_security_group" "ec2_web" {
  name        = "cloud-project-ec2-web-sg"
  description = "Allow HTTP traffic from ALB"
  vpc_id      = aws_vpc.main1.id

  ingress {
    description     = "Allow HTTP only from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cloud-project-ec2-web-sg"
  }
}

# 3. Create EC2 Instance

resource "aws_instance" "web" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.ec2_web.id]
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y httpd
    systemctl enable httpd
    systemctl start httpd

    cat > /var/www/html/index.html <<'HTML'
    <!DOCTYPE html>
    <html>
    <head>
      <title>My AWS Portfolio</title>
      <style>
        body {
          font-family: Arial;
          text-align: center;
          background: #f0f4f8;
          padding: 80px;
        }
        h1 { color: #2563eb; }
        p { font-size: 20px; }
      </style>
    </head>
    <body>
      <h1>My First AWS Website!</h1>
      <p>Hosted on Amazon EC2.</p>
      <p>Infrastructure deployed with Terraform.</p>
    </body>
    </html>
    HTML
  EOF

  tags = {
    Name        = "cloud-project-web-server"
    Environment = "learning"
  }
}



# 4. Output EC2 public IP

output "web_server_public_ip" {
  value = aws_instance.web.public_ip
}

# 5. Output website URL

output "website_url" {
  value = "http://${aws_instance.web.public_ip}"
}





# 7. Create the second public subnet

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main1.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name        = "cloud-project-public-subnet-2"
    Environment = "learning"
  }
}

# 8. Associate the second subnet with public route table

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# 9. Output second subnet details

output "public_subnet_2_id" {
  value = aws_subnet.public_2.id
}

output "public_subnet_2_availability_zone" {
  value = aws_subnet.public_2.availability_zone
}
##Create a security group for the ALB
resource "aws_security_group" "alb" {
  name        = "cloud-project-alb-sg"
  description = "Allow HTTP traffic to the load balancer"
  vpc_id      = aws_vpc.main1.id

  ingress {
    description = "Allow HTTP from the internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cloud-project-alb-sg"
  }
}

##Create the target group
resource "aws_lb_target_group" "web" {
  name     = "cloud-project-web-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main1.id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "cloud-project-web-tg"
  }
}
##Attach your EC2 instance
resource "aws_lb_target_group_attachment" "web" {
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.web.id
  port             = 80
}
##Create the Application Load Balancer
resource "aws_lb" "web" {
  name               = "cloud-project-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.alb.id]

  subnets = [
    aws_subnet.public.id,
    aws_subnet.public_2.id
  ]

  tags = {
    Name = "cloud-project-alb"
  }
}
##Create the HTTP listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}


output "alb_dns_name" {
  value = aws_lb.web.dns_name
}

output "alb_url" {
  value = "http://${aws_lb.web.dns_name}"
}

##Create the Launch Template
resource "aws_launch_template" "web" {
  iam_instance_profile {
    name = aws_iam_instance_profile.web.name
  }
  name_prefix   = "cloud-project-web-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.ec2_web.id
  ]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y httpd
    systemctl enable httpd
    systemctl start httpd

    cat > /var/www/html/index.html <<'HTML'
    <!DOCTYPE html>
    <html>
    <head>
      <title>AWS Auto Scaling Website</title>
      <style>
        body {
          font-family: Arial;
          text-align: center;
          background: #eef3f9;
          padding-top: 60px;
        }
        h1 { color: #2563eb; }
      </style>
    </head>
    <body>
      <h1>My AWS Auto Scaling Website!</h1>
      <p>Hosted on Amazon EC2.</p>
      <p>Infrastructure deployed with Terraform.</p>
    </body>
    </html>
    HTML
  EOF
  )

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name        = "cloud-project-asg-instance"
      Environment = "learning"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}
##Create the Auto Scaling Group
resource "aws_autoscaling_group" "web" {
  name             = "cloud-project-asg"
  min_size         = 1
  max_size         = 2
  desired_capacity = 1
  vpc_zone_identifier = [
    aws_subnet.public.id,
    aws_subnet.public_2.id
  ]

  target_group_arns = [
    aws_lb_target_group.web.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 180

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "cloud-project-asg-instance"
    propagate_at_launch = true
  }
}


output "autoscaling_group_name" {
  value = aws_autoscaling_group.web.name
}

output "launch_template_id" {
  value = aws_launch_template.web.id
}


# Private Subnet 1
resource "aws_subnet" "private_1" {
  vpc_id                  = aws_vpc.main1.id
  cidr_block              = "10.0.3.0/24"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "cloud-project-private-subnet-1"
  }
}

# Private Subnet 2
resource "aws_subnet" "private_2" {
  vpc_id                  = aws_vpc.main1.id
  cidr_block              = "10.0.4.0/24"
  availability_zone       = "eu-north-1b"
  map_public_ip_on_launch = false

  tags = {
    Name = "cloud-project-private-subnet-2"
  }
}

# Private Route Table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main1.id

  tags = {
    Name = "cloud-project-private-rt"
  }
}

# Associate Private Subnet 1
resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}

# Associate Private Subnet 2
resource "aws_route_table_association" "private_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}

output "private_subnet_1_id" {
  value = aws_subnet.private_1.id
}

output "private_subnet_2_id" {
  value = aws_subnet.private_2.id
}

##Create the RDS security group
resource "aws_security_group" "rds" {
  name        = "cloud-project-rds-sg"
  description = "Allow MySQL from EC2 instances"
  vpc_id      = aws_vpc.main1.id

  ingress {
    description     = "MySQL from EC2"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_web.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cloud-project-rds-sg"
  }
}

##Create the RDS subnet group
resource "aws_db_subnet_group" "main" {
  name = "cloud-project-db-subnet-group"

  subnet_ids = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]

  tags = {
    Name = "cloud-project-db-subnet-group"
  }
}
##Create database password variables
variable "db_username" {
  description = "RDS database username"
  type        = string
  default     = "dbadmin"
}

variable "db_password" {
  description = "RDS database password"
  type        = string
  sensitive   = true
}

##Create the RDS database
resource "aws_db_instance" "main" {
  identifier = "cloud-project-mysql-db"

  engine         = "mysql"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "cloudproject"
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  publicly_accessible = false

  multi_az                = false
  backup_retention_period = 0

  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name        = "cloud-project-mysql-db"
    Environment = "learning"
  }
}
output "rds_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "rds_database_name" {
  value = aws_db_instance.main.db_name
}


##AWS Secrets Manager
resource "aws_secretsmanager_secret" "db_credentials" {
  name        = "cloud-project-db-credentials"
  description = "Credentials for cloud project MySQL database"

  tags = {
    Name        = "cloud-project-db-secret"
    Environment = "learning"
  }
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id

  secret_string = jsonencode({
    username = var.db_username
    password = var.db_password
    engine   = "mysql"
    host     = aws_db_instance.main.address
    port     = 3306
    dbname   = aws_db_instance.main.db_name
  })
}


output "db_secret_arn" {
  description = "ARN of the database credentials secret"
  value       = aws_secretsmanager_secret.db_credentials.arn
}

##Create an IAM role for EC2
resource "aws_iam_role" "ec2_secrets_role" {
  name = "cloud-project-ec2-secrets-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}


resource "aws_iam_policy" "secrets_access" {
  name = "cloud-project-secrets-access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "secretsmanager:GetSecretValue"
      ]
      Resource = aws_secretsmanager_secret.db_credentials.arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "secrets_access" {
  role       = aws_iam_role.ec2_secrets_role.name
  policy_arn = aws_iam_policy.secrets_access.arn
}

resource "aws_iam_instance_profile" "web" {
  name = "cloud-project-web-profile"
  role = aws_iam_role.ec2_secrets_role.name
}

##Create a CloudWatch alarm for your Auto Scaling Group
resource "aws_cloudwatch_metric_alarm" "asg_instances" {
  alarm_name        = "cloud-project-asg-no-instances"
  alarm_description = "Alert when the Auto Scaling Group has no in-service instances"

  namespace           = "AWS/AutoScaling"
  metric_name         = "GroupInServiceInstances"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "LessThanThreshold"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web.name
  }

  treat_missing_data = "notBreaching"
}

















