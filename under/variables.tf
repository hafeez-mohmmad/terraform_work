variable "region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "eu-west-3"
}

variable "vpc_name" {
  description = "Name tag for the VPC"
  type        = string
  default     = "example_vpc"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "pub_subnet_name" {
  description = "Name tag for the public subnet"
  type        = string
  default     = "pub-hz-net"
}

variable "pub_subnet_az" {
  description = "Availability Zone for the public subnet"
  type        = string
  default     = "eu-west-3b"
}

variable "pub_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "priv_subnet_name" {
  description = "Name tag for the private subnet"
  type        = string
  default     = "pvt-hz-net"
}

variable "priv_subnet_az" {
  description = "Availability Zone for the private subnet"
  type        = string
  default     = "eu-west-3a"
}

variable "priv_subnet_cidr" {
  description = "CIDR block for the private subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "public_instance_name" {
  description = "Name tag for the public EC2 instance"
  type        = string
  default     = "open_web"
}

variable "public_instance_type" {
  description = "Instance type for the public EC2 server"
  type        = string
  default     = "t2.medium"
}

variable "private_instance_name" {
  description = "Name tag for the private EC2 instance"
  type        = string
  default     = "private_web"
}

variable "private_instance_type" {
  description = "Instance type for the private EC2 server"
  type        = string
  default     = "t2.micro"
}
