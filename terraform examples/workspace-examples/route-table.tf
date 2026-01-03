#############################
# PUBLIC ROUTE TABLE
#############################
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"                 # Route for all internet traffic
    gateway_id = aws_internet_gateway.igw.id # IGW created earlier
  }

  tags = {
    Name = "${local.name_prefix}-public-rt"
  }
}

#############################
# ROUTE TABLE ASSOCIATION
#############################
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_rt.id
}
