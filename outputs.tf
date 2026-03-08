output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "The ID of the public subnet"
  value       = aws_subnet.public[*].id
}

output "private_subnet_id" {
  description = "The ID of the private subnet"
  value       = aws_subnet.private[*].id
}

output "bastion_public_ip" {
  description = "Public IP of the Bastion Host"
  value       = aws_instance.public_bastion.public_ip
}

output "private_server_internal_ip" {
  description = "Private IP of the Internal Server to ping"
  value       = aws_instance.private_server.private_ip
}
 