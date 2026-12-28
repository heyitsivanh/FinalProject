terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Find the default VPC
data "aws_vpc" "default" {
  default = true
}

# Find available default subnets
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# Latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# SSH Key
resource "aws_key_pair" "hello_key" {
  key_name   = "hello-world-key"
  public_key = file(pathexpand(var.public_key_path))
}

# Security Group
resource "aws_security_group" "hello_sg" {
  name_prefix = "hello-world-sg-"
  description = "SSH access for HelloWorld EC2"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "HelloWorld-SecurityGroup"
  }
}

# Allow SSH from your public IP only
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.hello_sg.id

  cidr_ipv4   = var.ssh_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# Allow outbound connections
resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.hello_sg.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

# EC2 Instance
resource "aws_instance" "hello_ec2" {
  ami           = data.aws_ssm_parameter.amazon_linux.value
  instance_type = var.instance_type

  subnet_id = sort(data.aws_subnets.default.ids)[0]

  associate_public_ip_address = true

  key_name = aws_key_pair.hello_key.key_name

  vpc_security_group_ids = [
    aws_security_group.hello_sg.id
  ]

  user_data = file("${path.module}/user-data.sh")

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {
    Name    = "HelloWorld-EC2"
    Project = "DevOps-FinalProject"
  }
}
