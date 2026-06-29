######################################################
# VPC
######################################################

resource "aws_vpc" "this" {

  cidr_block           = var.vpc.cidr
  enable_dns_support   = var.vpc.enable_dns_support
  enable_dns_hostnames = var.vpc.enable_dns_hostnames

  tags = merge(
    var.common_tags,
    {
      Name = var.vpc.name
    }
  )
}

######################################################
# INTERNET GATEWAY
######################################################

resource "aws_internet_gateway" "this" {

  vpc_id = aws_vpc.this.id

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-${var.environment}-igw"
    }
  )
}

######################################################
# PUBLIC SUBNETS
######################################################

resource "aws_subnet" "public" {

  for_each = local.public_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = merge(
    var.common_tags,
    {
      Name = each.value.name

      "kubernetes.io/role/elb" = "1"

      "kubernetes.io/cluster/${var.project_name}" = "shared"
    }
  )
}

######################################################
# PRIVATE SUBNETS
######################################################

resource "aws_subnet" "private" {

  for_each = local.private_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = merge(
    var.common_tags,
    {
      Name = each.value.name

      "kubernetes.io/role/internal-elb" = "1"

      "kubernetes.io/cluster/${var.project_name}" = "shared"
    }
  )
}

######################################################
# ELASTIC IP
######################################################

resource "aws_eip" "nat" {

  domain = "vpc"

  depends_on = [
    aws_internet_gateway.this
  ]

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-${var.environment}-eip"
    }
  )
}

######################################################
# NAT GATEWAY
######################################################

resource "aws_nat_gateway" "this" {

  allocation_id = aws_eip.nat.id

  subnet_id = values(aws_subnet.public)[0].id

  depends_on = [
    aws_internet_gateway.this
  ]

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-${var.environment}-nat"
    }
  )
}

######################################################
# PUBLIC ROUTE TABLE
######################################################

resource "aws_route_table" "public" {

  vpc_id = aws_vpc.this.id

  route {

    cidr_block = "0.0.0.0/0"

    gateway_id = aws_internet_gateway.this.id

  }

  tags = merge(
    var.common_tags,
    {
      Name = "public-route-table"
    }
  )
}

######################################################
# PRIVATE ROUTE TABLE
######################################################

resource "aws_route_table" "private" {

  vpc_id = aws_vpc.this.id

  route {

    cidr_block = "0.0.0.0/0"

    nat_gateway_id = aws_nat_gateway.this.id

  }

  tags = merge(
    var.common_tags,
    {
      Name = "private-route-table"
    }
  )
}

######################################################
# PUBLIC ROUTE ASSOCIATION
######################################################

resource "aws_route_table_association" "public" {

  for_each = aws_subnet.public

  subnet_id = each.value.id

  route_table_id = aws_route_table.public.id

}

######################################################
# PRIVATE ROUTE ASSOCIATION
######################################################

resource "aws_route_table_association" "private" {

  for_each = aws_subnet.private

  subnet_id = each.value.id

  route_table_id = aws_route_table.private.id

}