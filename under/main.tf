terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
   backend "s3" {
    bucket       = "ration-dabba"
    key          = "vpc-infra/terraform.tfstate"
    region       = "eu-west-3"
    encrypt      = true
    use_lockfile = true # Enables S3 native state locking (no DynamoDB needed)
  }
}

provider "aws" {
  region = var.region
}

# Fetch latest Ubuntu 24.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_vpc" "example_vpc" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true

  tags = {
    Name = var.vpc_name
  }
}

resource "aws_internet_gateway" "hz-ig" {
  vpc_id = aws_vpc.example_vpc.id

  tags = {
    Name = "hz-ig"
  }
}

resource "aws_subnet" "pvt-hz-net" {
  vpc_id            = aws_vpc.example_vpc.id
  availability_zone = var.priv_subnet_az
  cidr_block        = var.priv_subnet_cidr

  tags = {
    Name = var.priv_subnet_name
  }
}

resource "aws_subnet" "pub-hz-net" {
  vpc_id                  = aws_vpc.example_vpc.id
  availability_zone       = var.pub_subnet_az
  cidr_block              = var.pub_subnet_cidr
  map_public_ip_on_launch = true

  tags = {
    Name = var.pub_subnet_name
  }
}

resource "aws_eip" "NAT-hz-eip" {
  domain = "vpc"

  tags = {
    Name = "NAT-hz-eip"
  }
}

resource "aws_nat_gateway" "hz-nat" {
  allocation_id = aws_eip.NAT-hz-eip.id
  subnet_id     = aws_subnet.pub-hz-net.id
  depends_on    = [aws_internet_gateway.hz-ig]

  tags = {
    Name = "hz-nat"
  }
}

resource "aws_route_table" "hz-route-pub" {
  vpc_id = aws_vpc.example_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.hz-ig.id
  }

  tags = {
    Name = "hz-route-pub"
  }
}

resource "aws_route_table" "hz-route-priv" {
  vpc_id = aws_vpc.example_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.hz-nat.id
  }

  tags = {
    Name = "hz-route-priv"
  }
}

resource "aws_route_table_association" "pub-ass" {
  subnet_id      = aws_subnet.pub-hz-net.id
  route_table_id = aws_route_table.hz-route-pub.id
}

resource "aws_route_table_association" "priv-ass" {
  subnet_id      = aws_subnet.pvt-hz-net.id
  route_table_id = aws_route_table.hz-route-priv.id
}

resource "aws_security_group" "pub_sg" {
  name        = "hz-public-sg"
  description = "Allow SSH and HTTP inbound"
  vpc_id      = aws_vpc.example_vpc.id

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP access"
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
    Name = "pub_sg"
  }
}

resource "aws_security_group" "priv-sg" {
  name        = "hz-private-sg"
  description = "Allow traffic only from Public Security Group"
  vpc_id      = aws_vpc.example_vpc.id

  ingress {
    description     = "SSH from Public Bastion/Web server"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.pub_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "priv_sg"
  }
}

resource "aws_instance" "open_web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.public_instance_type
  subnet_id              = aws_subnet.pub-hz-net.id
  vpc_security_group_ids = [aws_security_group.pub_sg.id]

  tags = {
    Name = var.public_instance_name
  }
}

resource "aws_instance" "private_web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.private_instance_type
  subnet_id              = aws_subnet.pvt-hz-net.id
  vpc_security_group_ids = [aws_security_group.priv-sg.id]

  tags = {
    Name = var.private_instance_name
  }
}

output "public_web_ip" {
  description = "Public IP of the web/bastion server"
  value       = aws_instance.open_web.public_ip
}

output "private_app_ip" {
  description = "Private IP of the backend server"
  value       = aws_instance.private_web.private_ip
}
