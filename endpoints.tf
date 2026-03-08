# Fetch your AWS Account ID dynamically for the bucket name
data "aws_caller_identity" "current" {}

# Create the S3 Bucket
resource "aws_s3_bucket" "test_bucket" {
  bucket = "vpc-endpoint-test-bucket-${data.aws_caller_identity.current.account_id}"
  
  tags = {
    Name = "VPC-Endpoint-Test-Bucket"
  }
}

# S3 Gateway Endpoint (Updated)
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.s3"
  vpc_endpoint_type = "Gateway"
  
  # Attach it to BOTH the private and public route tables
  route_table_ids   = [
    aws_route_table.private_route.id,
    aws_route_table.public_route.id
  ] 
  
  tags = {
    Name = "s3-gateway-endpoint"
  }
}


# KMS Interface Endpoint
resource "aws_vpc_endpoint" "kms" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${data.aws_region.current.name}.kms"
  vpc_endpoint_type   = "Interface"
  
  # Deploy these ONLY into your private subnets
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  
  # Enables the DNS resolution so 'dig' returns private IPv4 addresses
  private_dns_enabled = true 

  tags = {
    Name = "kms-interface-endpoint"
  }
}

# 1. Fetch the Current Region dynamically
data "aws_region" "current" {}

# 2. Security Group for Interface Endpoints (Like KMS)
resource "aws_security_group" "vpc_endpoint_sg" {
  name        = "vpc-endpoint-sg"
  description = "Allow HTTPS inbound from VPC to Endpoints"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS from within the VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr] # Only allows traffic originating from your VPC
  }

  tags = {
    Name = "vpc-endpoint-sg"
  }
}