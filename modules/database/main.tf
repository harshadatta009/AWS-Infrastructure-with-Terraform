###############################################################################
# Local Values — resolve engine-specific settings
###############################################################################

locals {
  engine_config = {
    postgres = {
      engine         = "postgres"
      engine_version = "15.7"
      port           = 5432
      family         = "postgres15"
    }
    mysql = {
      engine         = "mysql"
      engine_version = "8.0.35"
      port           = 3306
      family         = "mysql8.0"
    }
  }

  selected = local.engine_config[var.db_engine]
}

###############################################################################
# Security Group — RDS Instance
###############################################################################

resource "aws_security_group" "rds" {
  name        = "${var.project_name}-${var.environment}-rds-sg"
  description = "Allow DB traffic only from the EC2 application security group."
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow DB port from EC2 instances only"
    from_port       = local.selected.port
    to_port         = local.selected.port
    protocol        = "tcp"
    security_groups = [var.ec2_security_group_id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-rds-sg"
  }
}

###############################################################################
# DB Subnet Group
###############################################################################

resource "aws_db_subnet_group" "main" {
  name        = "${var.project_name}-${var.environment}-db-subnet-group"
  description = "Subnet group for the ${var.project_name} RDS instance."
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name = "${var.project_name}-${var.environment}-db-subnet-group"
  }
}

###############################################################################
# DB Parameter Group
###############################################################################

resource "aws_db_parameter_group" "main" {
  name        = "${var.project_name}-${var.environment}-db-params"
  family      = local.selected.family
  description = "Custom parameter group for ${var.project_name} ${var.db_engine}."

  tags = {
    Name = "${var.project_name}-${var.environment}-db-params"
  }

  lifecycle {
    create_before_destroy = true
  }
}

###############################################################################
# RDS Instance
###############################################################################

resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-${var.environment}-db"

  # Engine
  engine         = local.selected.engine
  engine_version = local.selected.engine_version
  port           = local.selected.port

  # Instance
  instance_class    = var.db_instance_class
  multi_az          = var.db_multi_az

  # Storage
  allocated_storage     = var.db_allocated_storage
  max_allocated_storage = var.db_allocated_storage * 2 # Enable storage autoscaling up to 2x
  storage_type          = "gp3"
  storage_encrypted     = true

  # Credentials
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  # Network
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  # Parameter group
  parameter_group_name = aws_db_parameter_group.main.name

  # Backup & Maintenance
  backup_retention_period = var.db_backup_retention_period
  backup_window           = "03:00-04:00"
  maintenance_window      = "Mon:04:00-Mon:05:00"

  # Teardown settings — set skip_final_snapshot to false and provide a
  # final_snapshot_identifier for production environments.
  skip_final_snapshot       = true
  delete_automated_backups  = true
  deletion_protection       = false # Set to true for production

  # Performance Insights (free tier: 7 days retention)
  performance_insights_enabled          = true
  performance_insights_retention_period = 7

  tags = {
    Name = "${var.project_name}-${var.environment}-db"
  }
}
