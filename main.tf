data "aws_availability_zones" "available" {
    state = "available"
  
}
#vpc 
resource "aws_vpc" "main" {
    cidr_block = var.vpc_cidr
    enable_dns_hostnames = true 
    enable_dns_support = true

    tags = {

        Name = "main-vpc"
    }
  
}

#public subnet 
resource "aws_subnet" "public" {

    count = length(var.public_subnet_cidr)
    vpc_id = aws_vpc.main.id
    cidr_block = var.public_subnet_cidr[count.index]
    availability_zone =  data.aws_availability_zones.available.names[count.index]
    map_public_ip_on_launch = true 

    tags = {
      Name = "public-subnet-${count.index + 1 }"
    }
     
}

#Private subnet 
resource "aws_subnet" "private" {
    count = length(var.private_subnet_cidr)
    vpc_id = aws_vpc.main.id
    cidr_block = var.private_subnet_cidr[count.index]
    availability_zone = data.aws_availability_zones.available.names[count.index]
     tags = {
       Name = "private-subnet-${count.index + 1 }"
     }
     
}

#internet Gateway 
resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.main.id
    tags = {
        Name = "main-igw"
    }
  
}

resource "aws_eip" "nat" {

    domain = "vpc"
    tags = {
      Name = "nat-eip"
    }
  
}

resource "aws_nat_gateway" "nat" {

    allocation_id = aws_eip.nat.id
    subnet_id = aws_subnet.public[0].id
    depends_on = [ aws_internet_gateway.igw ]

     tags = {
      Name = "main-nat-gw"
    }
  
}

resource "aws_route_table" "public_route" {
    vpc_id = aws_vpc.main.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
  }

     tags = {
      Name = "public-rt"
    }
}

resource "aws_route_table" "private_route" {
    vpc_id = aws_vpc.main.id

   route  {
        cidr_block     = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat.id
  }

     tags = {
      Name = "private-rt"
    }
  
}

resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidr)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public_route.id
}

resource "aws_route_table_association" "private" {
  count = length(var.private_subnet_cidr)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private_route.id
}

resource "aws_network_acl" "public_nacl" {
    vpc_id = aws_vpc.main.id
    subnet_ids = aws_subnet.public[*].id

    # Allow inbound HTTP
  ingress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 80
    to_port    = 80
  }

  # Allow inbound HTTPS
  ingress {
    protocol   = "tcp"
    rule_no    = 110
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }

  # Allow inbound Ephemeral Ports (Return traffic)
  ingress {
    protocol   = "tcp"
    rule_no    = 120
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }
  ingress {
    protocol   = "icmp"
    rule_no    = 130
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    icmp_type  = -1 # -1 means all ICMP types
    icmp_code  = -1 # -1 means all ICMP codes
    from_port  = 0  # Required by Terraform syntax for this block
    to_port    = 0  # Required by Terraform syntax for this block
  }

  # Allow all outbound
  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "public-nacl"
  }
  
}