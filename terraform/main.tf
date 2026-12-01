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
  region = var.aws_region
}

# ---------------- Variables ----------------

variable "aws_region" {
  description = "AWS region for the lab"
  type        = string
  default     = "ap-south-1"
}

variable "key_name" {
  description = "Name of an EXISTING EC2 key pair in this region"
  type        = string
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR form, e.g. 203.0.113.10/32"
  type        = string
}

variable "instance_type" {
  description = "Jenkins + SonarQube + k3s + Prometheus on one box needs ~16 GB RAM"
  type        = string
  default     = "t3.xlarge"
}

# Latest Amazon Linux 2023 AMI, looked up automatically (no hard-coded AMI ID)
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ---------------- Networking ----------------

resource "aws_default_vpc" "default" {}

locals {
  # port => description. All restricted to your IP only.
  open_ports = {
    22    = "SSH"
    80    = "Application (k3s LoadBalancer)"
    8080  = "Jenkins UI"
    9000  = "SonarQube UI"
    30090 = "Prometheus UI (NodePort)"
  }
}

resource "aws_security_group" "devops_lab_sg" {
  name        = "java-devops-lab-sg"
  description = "Security group for the Java DevOps CI/CD lab"
  vpc_id      = aws_default_vpc.default.id

  dynamic "ingress" {
    for_each = local.open_ports
    content {
      description = ingress.value
      from_port   = ingress.key
      to_port     = ingress.key
      protocol    = "tcp"
      cidr_blocks = [var.my_ip_cidr]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "java-devops-lab-sg"
  }
}

# ---------------- Compute ----------------

resource "aws_instance" "devops_lab" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.devops_lab_sg.id]
  associate_public_ip_address = true

  # Default 8 GB is far too small for Docker images, SonarQube and k3s
  root_block_device {
    volume_size = 40
    volume_type = "gp3"
  }

  tags = {
    Name    = "java-devops-lab"
    Project = "Java-DevOps-CICD"
  }
}

# ---------------- Outputs ----------------

output "public_ip" {
  value = aws_instance.devops_lab.public_ip
}

output "jenkins_url" {
  value = "http://${aws_instance.devops_lab.public_ip}:8080"
}

output "sonarqube_url" {
  value = "http://${aws_instance.devops_lab.public_ip}:9000"
}

output "app_url" {
  value = "http://${aws_instance.devops_lab.public_ip}"
}

output "prometheus_url" {
  value = "http://${aws_instance.devops_lab.public_ip}:30090"
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/${var.key_name}.pem ec2-user@${aws_instance.devops_lab.public_ip}"
}
