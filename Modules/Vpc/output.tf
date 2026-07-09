output "public_subnet_id" {
  value = aws_subnet.Public_subnet.id
}

output "private_subnet_id" {
  value = aws_subnet.Private_subnet.id
}

output "private_subnet_2_id" {
  value = aws_subnet.Private_subnet_2.id
}

output "vpc_id" {
  value = aws_vpc.task_vpc.id
}