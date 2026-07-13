module "vpc" {
  source = "./Modules/Vpc"

  vpc_cidr_block      = var.vpc_cidr_block
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
}

module "ec2" {
  source = "./Modules/Ec2"

  ami_id            = var.ami_id
  instance_type     = var.instance_type
  public_subnet_id  = module.vpc.public_subnet_id
  vpc_id            = module.vpc.vpc_id
  private_subnet_id = module.vpc.private_subnet_id
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name        = "rds-subnet-group"
  description = "RDS DB Subnet Group"

  subnet_ids = [
    module.vpc.private_subnet_id,
    module.vpc.private_subnet_2_id
  ]

  tags = {
    Name = "RDS Subnet Group"
  }
}

resource "aws_db_instance" "mysql_db" {
  identifier                 = "task-db-instance1234"
  engine                     = "mysql"
  engine_version             = "8.0.42" # Use an older supported version
  instance_class             = "db.t4g.micro"
  allocated_storage          = 20
  storage_type               = "gp3"
  db_name                    = "mydatabase"
  username                   = "admin"
  password                   = "Task#123456"
  db_subnet_group_name       = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids     = [module.ec2.security_group_id]
  publicly_accessible        = false
  multi_az                   = false
  storage_encrypted          = true
  skip_final_snapshot        = true
  deletion_protection        = false
  auto_minor_version_upgrade = true
  apply_immediately          = true
  tags = {
    Name        = "MySQL-RDS"
    Environment = "Dev"
  }
}

