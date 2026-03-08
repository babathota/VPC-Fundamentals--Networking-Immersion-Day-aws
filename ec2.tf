data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}


# 1. Public Bastion Host (in AZ 2)
resource "aws_instance" "public_bastion" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public[1].id 
  vpc_security_group_ids = [aws_security_group.ping_test_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ssm_profile.name # Added this line

  tags = {
    Name = "Public-Bastion-AZ2"
  }
}

# 2. Private Server (in AZ 2)
resource "aws_instance" "private_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.private[0].id 
  vpc_security_group_ids = [aws_security_group.ping_test_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ssm_profile.name # Added this line

  tags = {
    Name = "Private-Server-AZ2"
  }
}