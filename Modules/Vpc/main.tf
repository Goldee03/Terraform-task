# This file contains the main Terraform configuration for creating a VPC, subnets, an internet gateway, and a NAT gateway.

#VPC Configuration
resource "aws_vpc" "task_vpc" {
  cidr_block = var.vpc_cidr_block
}

#public Subnet Configuration
resource "aws_subnet" "Public_subnet" {
  vpc_id     = aws_vpc.task_vpc.id
  cidr_block = var.public_subnet_cidr
}

#private Subnet Configuration
resource "aws_subnet" "Private_subnet" {
  vpc_id     = aws_vpc.task_vpc.id
  cidr_block = var.private_subnet_cidr
  availability_zone = "ap-south-2a"
}

resource "aws_subnet" "Private_subnet_2" {
  vpc_id                  = aws_vpc.task_vpc.id
  cidr_block              = var.private_subnet2_cidr
  availability_zone       = "ap-south-2b"

}

#creating an Internet Gateway
resource "aws_internet_gateway" "task_igw" {
}

#attaching the Internet Gateway to the VPC
resource "aws_internet_gateway_attachment" "task_igw_attachment" {
  internet_gateway_id = aws_internet_gateway.task_igw.id
  vpc_id              = aws_vpc.task_vpc.id
}

resource "aws_route_table" "igw-route-table" {
  vpc_id = aws_vpc.task_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.task_igw.id
  }
}

resource "aws_route_table_association" "igw-route-table-association" {
  subnet_id      = aws_subnet.Public_subnet.id
  route_table_id = aws_route_table.igw-route-table.id
}

#creating an Elastic IP for the NAT Gateway
resource "aws_eip" "nat_eip" {
  domain = "vpc"

}

#creating a NAT Gateway in the private subnet
resource "aws_nat_gateway" "task_nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.Public_subnet.id

  depends_on = [aws_internet_gateway.task_igw]
}

resource "aws_route_table" "nat-route-table" {
  vpc_id = aws_vpc.task_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.task_nat.id
  }
}

resource "aws_route_table_association" "nat-route-table-association" {
  subnet_id      = aws_subnet.Private_subnet.id
  route_table_id = aws_route_table.nat-route-table.id 
}