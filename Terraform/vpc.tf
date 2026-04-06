resource "aws_vpc" "gallery_vpc" {
  cidr_block = var.vpc_cidr
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "photo-gallery-vpc"
  }

}

resource "aws_internet_gateway" "gallery_igw" {
  vpc_id = aws_vpc.gallery_vpc.id

  tags = {
    Name = "photo-gallery-igw"
  }
}

resource "aws_subnet" "gallery_publicsubnet" {
  count = length(var.public_subnets)
  vpc_id = aws_vpc.gallery_vpc.id
  cidr_block = var.public_subnets[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "photo-gallery-publicsubnet-${count.index + 1 }"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "gallery_privatesubnet" {
  count = length(var.private_subnets)
  vpc_id = aws_vpc.gallery_vpc.id
  cidr_block = var.private_subnets[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "photo-gallery-privatesubnet-${count.index + 1}"
  }
}

resource "aws_eip" "gallery_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "gallery_nat" {
  allocation_id = aws_eip.gallery_eip.id
  subnet_id = aws_subnet.gallery_publicsubnet[0].id

  tags = {
    Name = "gallery-nat"
  }
}

resource "aws_route_table" "gallery_public_table" {
  vpc_id = aws_vpc.gallery_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gallery_igw.id
  }

  tags = {
    Name = "gallery-public-RT"
  }
}

resource "aws_route_table" "gallery_private_table" {
  vpc_id = aws_vpc.gallery_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.gallery_nat.id
  }

  tags = {
    Name = "gallery-private-RT"
  }
}

resource "aws_route_table_association" "gallery_public_ass" {
  count = length(aws_subnet.gallery_publicsubnet)
  subnet_id = aws_subnet.gallery_publicsubnet[count.index].id
  route_table_id = aws_route_table.gallery_public_table.id
}

resource "aws_route_table_association" "gallery_private_ass" {
  count = length(aws_subnet.gallery_privatesubnet)
  subnet_id = aws_subnet.gallery_privatesubnet[count.index].id
  route_table_id = aws_route_table.gallery_private_table.id
}