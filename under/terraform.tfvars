region                = "eu-west-3"
vpc_name              = "example_vpc"
vpc_cidr              = "10.0.0.0/16"

pub_subnet_name       = "pub-hz-net"
pub_subnet_az         = "eu-west-3b"
pub_subnet_cidr       = "10.0.1.0/24"

priv_subnet_name      = "pvt-hz-net"
priv_subnet_az        = "eu-west-3a"
priv_subnet_cidr      = "10.0.2.0/24"

public_instance_name  = "open_web"
public_instance_type  = "t2.medium"

private_instance_name = "private_web"
private_instance_type = "t2.micro"
