# --------------------------------------------------------------------------------------
# 1. DB Subnet Group
# --------------------------------------------------------------------------------------
# RDS instances must be deployed into a DB Subnet Group, which uses private subnets.
resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-db-subnet-group"
  subnet_ids = var.private_subnet_ids # Databases always go in private subnets
  description = "DB subnet group for ${var.name_prefix} RDS instances"

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-db-subnet-group"
  })
}

# --------------------------------------------------------------------------------------
# 2. Database Security Group
# --------------------------------------------------------------------------------------
# Controls network access to the database instance.
resource "aws_security_group" "db_sg" {
  name_prefix = "${var.name_prefix}-db-sg-"
  vpc_id      = var.vpc_id
  description = "Security group for ${var.name_prefix} RDS instance"

  # Egress: Allow all outbound by default (e.g., for patching, monitoring)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-db-sg"
  })
}

# --------------------------------------------------------------------------------------
# 3. Security Group Ingress Rules (allowing access from specific sources)
# --------------------------------------------------------------------------------------
resource "aws_security_group_rule" "db_ingress" {
  count                    = length(var.db_sg_source_security_group_ids) # Terraform can determine the length
  type                     = "ingress"
  from_port                = var.db_port
  to_port                  = var.db_port
  protocol                 = "tcp"
  security_group_id        = aws_security_group.db_sg.id
  # Reference elements using count.index instead of each.key
  source_security_group_id = var.db_sg_source_security_group_ids[count.index]
  description              = "Allow traffic from application SG to DB port ${var.db_port}"
}

# --------------------------------------------------------------------------------------
# 4. Secrets Manager for Database Credentials (CRUCIAL FOR SECURITY)
# --------------------------------------------------------------------------------------
# Do NOT hardcode database passwords. Store them securely in AWS Secrets Manager.
resource "aws_secretsmanager_secret" "db_password" {
  name_prefix = "${var.name_prefix}-db-password-"
  description = "Master password for RDS instance ${var.db_name}"

  tags = var.common_tags
}

resource "aws_secretsmanager_secret_version" "db_password_version" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = var.db_password # This variable should be marked as sensitive in root module!

  depends_on = [aws_secretsmanager_secret.db_password]
}

# --------------------------------------------------------------------------------------
# 5. RDS Instance
# --------------------------------------------------------------------------------------
resource "aws_db_instance" "this" {
  allocated_storage    = var.db_allocated_storage
  engine               = var.db_engine
  engine_version       = var.db_engine_version
  instance_class       = var.db_instance_class
  identifier           = "${var.name_prefix}-${var.db_name}" # Unique identifier for the instance
  db_name              = var.db_name
  username             = var.db_username
  password             = aws_secretsmanager_secret_version.db_password_version.secret_string # Retrieved from Secrets Manager
  db_subnet_group_name = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  parameter_group_name = var.db_parameter_group_name

  multi_az             = var.multi_az
  publicly_accessible  = false # Always set to false for security in a VPC

  storage_encrypted    = true # Always encrypt storage at rest
  kms_key_id           = var.db_kms_key_arn # Optional: use custom KMS key

  skip_final_snapshot  = var.skip_final_snapshot # False for prod, true for dev
  backup_retention_period = var.backup_retention_period
  deletion_protection  = var.enable_deletion_protection # Set to true for prod

  # For Oracle databases specifically, set attributes conditionally using ternary or 'null'

  license_model = (
    var.db_engine == "oracle-ee" || var.db_engine == "oracle-se2" || var.db_engine == "oracle-se1" || var.db_engine == "oracle-se"
    ? var.oracle_license_model
    : null
  )

  character_set_name = (
    var.db_engine == "oracle-ee" || var.db_engine == "oracle-se2" || var.db_engine == "oracle-se1" || var.db_engine == "oracle-se"
    ? var.oracle_character_set_name
    : null
  )

  nchar_character_set_name = (
    var.db_engine == "oracle-ee" || var.db_engine == "oracle-se2" || var.db_engine == "oracle-se1" || var.db_engine == "oracle-se"
    ? var.oracle_nchar_character_set_name
    : null
  )

  option_group_name = var.db_option_group_name

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-${var.db_name}-instance"
  })
}