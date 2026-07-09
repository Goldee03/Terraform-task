resource "aws_instance" "task_Pub_instance" {
    ami           = var.ami_id
    instance_type = var.instance_type
    associate_public_ip_address = true
    key_name = aws_key_pair.task_ec2_key.key_name
    subnet_id = var.public_subnet_id
}

resource "aws_instance" "task_Pvt_instance" {
    ami           = var.ami_id
    instance_type = var.instance_type
    associate_public_ip_address = false
    subnet_id = var.private_subnet_id
}

resource "tls_private_key" "ec2_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "task_ec2_key" {
  key_name   = "terraform-key"
  public_key = tls_private_key.ec2_key.public_key_openssh
}

resource "local_file" "private_key" {
  content         = tls_private_key.ec2_key.private_key_pem
  filename        = "${path.root}/terraform-key.pem"
  file_permission = "0400"
}

resource "aws_security_group" "sg"{
  name = "vpcsg"
  vpc_id = var.vpc_id
  ingress{
  from_port = 0
  to_port = 65535
  protocol = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}

  egress{
  from_port = 0
  to_port = 65535
  protocol = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}
}    
