resource "aws_security_group" "ping_test_sg" {

    name = "ping-test-sg"
    description = "Allow ICMP FOR TESTING "
    vpc_id = aws_vpc.main.id

    # Allow Ping (ICMP)
  ingress {
    description = "ICMP Echo Request"
    from_port   = -1 
    to_port     = -1 
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"] # We could even restrict this to the VPC CIDR later!
  }

  # Allow all outbound traffic (Required for SSM Agent to reach AWS)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
     
  }

  tags = {
    Name = "ping-test-sg"
  }

}