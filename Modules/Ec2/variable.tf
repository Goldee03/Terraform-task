variable "ami_id" {
    type    = string
    default = "ami-0795a1d68c086ce01"
}

variable "instance_type" {
    type    = string
    default = "t3.micro"
}

variable "public_subnet_id" {
  type = string
}

variable "private_subnet_id" {
  type = string
}

variable "vpc_id" {
  type = string
}