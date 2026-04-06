resource "aws_db_subnet_group" "db_subnets" {
  name = "photo-gallery-db-subnet-group"
  subnet_ids = aws_subnet.gallery_privatesubnet[*].id

  tags = {
    Name = "photo-gallery-db-subnets"
  }
}

resource "aws_db_instance" "mysql" {
  identifier = "photo-gallery-db"
  engine = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"
  allocated_storage = 20
  storage_encrypted = true

  db_name = var.db_name
  username = var.db_username
  password = var.db_password

  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name = aws_db_subnet_group.db_subnets.name

  publicly_accessible = false
  multi_az = false
  skip_final_snapshot = true

  tags = {
    Name ="photo-gallery-mysl"
  }
}