provider "aws" {
    region = "ap-southeast-2"
}

resource "aws_vpc" "example_vpc" {
    cidr_block = "10.0.0.0/16"
    instance_tenancy = "default"
    enable_dns_hostnames = "true"
    tags = {
      Name ="hafeez_vpc"
    }
  
}