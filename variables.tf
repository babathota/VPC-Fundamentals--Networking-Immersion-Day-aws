variable "aws_region" {
    description = "aws region deploy"
    type = string
    default = "ap-south-1"
  
}

variable "vpc_cidr" {
    description = "CIDR block for the vpc"
    type = string
    default = "10.0.0.0/16"
  
}

variable "public_subnet_cidr" {
    description = "CIDR block for the public subnet"
    type = list(string)
    default = ["10.0.1.0/24","10.0.2.0/24"]
  
}
variable "private_subnet_cidr" {
    description = "CIDT block for the private subnet"
    type = list(string)
    default = ["10.0.11.0/24","10.0.12.0/24"]
  
}



