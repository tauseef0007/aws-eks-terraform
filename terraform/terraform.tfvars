aws_region = "ap-south-1"

project_name = "eks"

environment = "dev"

common_tags = {

  Owner = "Tauseef"

  ManagedBy = "Terraform"

}

vpc = {

  name = "eks-vpc"

  cidr = "10.0.0.0/16"

  enable_dns_support = true

  enable_dns_hostnames = true

}

subnets = {

  public-a = {

    name = "public-a"

    cidr = "10.0.1.0/24"

    az = "ap-south-1a"

    map_public_ip_on_launch = true

  }

  public-b = {

    name = "public-b"

    cidr = "10.0.2.0/24"

    az = "ap-south-1b"

    map_public_ip_on_launch = true

  }

  private-a = {

    name = "private-a"

    cidr = "10.0.101.0/24"

    az = "ap-south-1a"

    map_public_ip_on_launch = false

  }

  private-b = {

    name = "private-b"

    cidr = "10.0.102.0/24"

    az = "ap-south-1b"

    map_public_ip_on_launch = false

  }

}