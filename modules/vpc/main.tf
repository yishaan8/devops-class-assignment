# creating a vpc
resource "aws_vpc" "main" {
  cidr_block = var.vpccidr
}

#creating first public subnet
resource "aws_subnet" "public1" {
  vpc_id=aws_vpc.main.id
  cidr_block=var.publicsubnet1
    availability_zone="ap-south-1a"
  map_public_ip_on_launch = true
}

#creating our second public subnet
resource "aws_subnet" "public2" {
  vpc_id=aws_vpc.main.id
  cidr_block=var.publicsubnet2
    availability_zone = "ap-south-1b"
  map_public_ip_on_launch = true
}

#creating my first private subnet
resource "aws_subnet" "private1" {
  vpc_id=aws_vpc.main.id
  cidr_block=var.privatesubnet1
  availability_zone="ap-south-1a"
}

#creatign my second private subnet
resource "aws_subnet" "private2" {
  vpc_id=aws_vpc.main.id
  cidr_block=var.privatesubnet2
  availability_zone="ap-south-1b"
}

#creating my internet gateway
resource "aws_internet_gateway" "igw" {
  vpc_id=aws_vpc.main.id
}
#routing table for public
resource "aws_route_table" "publicrt" {
  vpc_id=aws_vpc.main.id
}

resource "aws_route" "publicinternet" {
  route_table_id= aws_route_table.publicrt.id
  destination_cidr_block="0.0.0.0/0"
  gateway_id= aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public1association" {
  subnet_id= aws_subnet.public1.id
  route_table_id = aws_route_table.publicrt.id
}

resource "aws_route_table_association" "public2association" {
  subnet_id= aws_subnet.public2.id
  route_table_id = aws_route_table.publicrt.id
}

resource "aws_eip" "natgateway" {
  domain="vpc"
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.natgateway.id
  subnet_id= aws_subnet.public1.id
}

resource "aws_route_table" "privatert" {
  vpc_id=aws_vpc.main.id
}

resource "aws_route" "privateinternet" {
  route_table_id= aws_route_table.privatert.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id=aws_nat_gateway.nat.id
}

resource "aws_route_table_association" "private1association" {
  subnet_id= aws_subnet.private1.id
  route_table_id = aws_route_table.privatert.id
}

resource "aws_route_table_association" "private2association" {
  subnet_id= aws_subnet.private2.id
  route_table_id = aws_route_table.privatert.id
}