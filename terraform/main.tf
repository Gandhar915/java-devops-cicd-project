terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }

    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }

    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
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
  description = "Name of the EC2 key pair"
  type        = string
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR format"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for DevOps tools"
  type        = string
  default     = "t3.xlarge"
}

# ---------------- Latest AMI ----------------

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ---------------- SSH Key Generation ----------------

resource "tls_private_key" "devops_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "devops_key" {
  key_name   = var.key_name
  public_key = tls_private_key.devops_key.public_key_openssh
}

resource "local_sensitive_file" "pem_file" {
  filename        = pathexpand("~/.ssh/${var.key_name}.pem")
  content         = tls_private_key.devops_key.private_key_pem
  file_permission = "0400"
}

# ---------------- Networking ----------------

resource "aws_default_vpc" "default" {}

locals {
  open_ports = {
    80    = "App (k3s LoadBalancer)"
    30090 = "Prometheus NodePort"
    22    = "SSH"
    8080  = "Jenkins"
    9000  = "SonarQube"
    9090  = "Prometheus"
    6443  = "k3s API"
    3000  = "Grafana"
  }
}

# ---------------- Security Group ----------------

resource "aws_security_group" "devops_sg" {

  name        = "${var.key_name}-sg"
  description = "Allow DevOps tools access from my IP only"

  vpc_id = aws_default_vpc.default.id

  dynamic "ingress" {
    for_each = local.open_ports

    content {
      description = ingress.value
      from_port   = ingress.key
      to_port     = ingress.key
      protocol    = "tcp"
      cidr_blocks = [var.my_ip_cidr, var.controller_ip_cidr]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.key_name}-sg"
  }
}

# ---------------- EC2 Instance ----------------

resource "aws_instance" "devops_box" {
  lifecycle {
    ignore_changes = [ami]
  }


  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  key_name               = aws_key_pair.devops_key.key_name
  vpc_security_group_ids = [aws_security_group.devops_sg.id]

  root_block_device {
    volume_size           = 50
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name = "devops-lab-server"
  }
}

# ---------------- Outputs ----------------

output "private_key_path" {
  description = "Local path where private key is saved"
  value       = local_sensitive_file.pem_file.filename
}

output "private_key_content" {
  description = "Private key content"
  value       = tls_private_key.devops_key.private_key_pem
  sensitive   = true
}

output "ssh_command" {
  description = "SSH command to connect to EC2"
  value       = "ssh -i ~/.ssh/${var.key_name}.pem ec2-user@${aws_instance.devops_box.public_ip}"
}

output "public_ip" {
  description = "Public IP of DevOps EC2"
  value       = aws_instance.devops_box.public_ip
}

output "instance_id" {
  description = "DevOps EC2 instance ID"
  value       = aws_instance.devops_box.id
}

