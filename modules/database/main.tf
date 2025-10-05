resource "aws_rds_cluster" "aurora_serverless" {
  cluster_identifier      = var.cluster_identifier
  engine                  = "aurora-postgresql"
  engine_mode             = "provisioned" # still required, but serverless scaling is enabled
  engine_version          = var.engine_version
  database_name           = var.database_name
  master_username         = var.master_username
  master_password         = random_password.master_password.result
  enable_http_endpoint    = true # enables Data API
  skip_final_snapshot     = true
  apply_immediately       = true

  allow_major_version_upgrade = true

  # Serverless v2 scaling config
  serverlessv2_scaling_configuration {
    max_capacity = var.max_capacity
    min_capacity = var.min_capacity
  }

  vpc_security_group_ids = [aws_security_group.aurora_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.aurora.name
}

# 🔴 Removed aws_rds_cluster_instance – not needed for Aurora Serverless v2

resource "aws_db_subnet_group" "aurora" {
  name       = "${var.cluster_identifier}-subnet-group"
  subnet_ids = var.subnet_ids

  tags = {
    Name = "${var.cluster_identifier}-subnet-group"
  }
}

resource "aws_security_group" "aurora_sg" {
  name        = "${var.cluster_identifier}-sg"
  description = "Security group for Aurora Serverless"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.cluster_identifier}-sg"
  }
}

# Random password for master user
resource "random_password" "master_password" {
  length  = 16
  special = true
}

# Secrets Manager storage
resource "aws_secretsmanager_secret" "aurora_secret" {
  name                   = "${var.cluster_identifier}"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "aurora_secret_version" {
  secret_id = aws_secretsmanager_secret.aurora_secret.id
  secret_string = jsonencode({
    dbClusterIdentifier = aws_rds_cluster.aurora_serverless.cluster_identifier
    password            = random_password.master_password.result
    engine              = aws_rds_cluster.aurora_serverless.engine
    port                = 5432
    host                = aws_rds_cluster.aurora_serverless.endpoint
    username            = aws_rds_cluster.aurora_serverless.master_username
    db                  = aws_rds_cluster.aurora_serverless.database_name
  })
}