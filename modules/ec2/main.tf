
# Data source to get the latest Amazon Linux 2 AMI for the region
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_security_group" "ec2_sg" {
  name_prefix = "${var.name_prefix}-ec2-sg-"
  vpc_id      = var.vpc_id

  # Ingress rules (SSH from anywhere, HTTP from anywhere for testing; tighten this for prod!)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.120.0.0/16"] # Limit to VPC CIDR for security
    description = "Allow SSH access"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.120.0.0/16"] # Limit to VPC CIDR for security
    description = "Allow HTTP access"
  }

  # Egress rules (Allow all outbound traffic)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"] # Allow all outbound traffic
    description = "Allow all outbound traffic"
  }

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-ec2-sg"
  })
}


resource "aws_instance" "this" {
  ami                         = var.ami_id == null ? data.aws_ami.amazon_linux_2.id : var.ami_id # Use input var or data source
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  associate_public_ip_address = var.associate_public_ip_address
  key_name                    = var.key_name
  vpc_security_group_ids      = concat([aws_security_group.ec2_sg.id], var.additional_security_group_ids) # Combine with created SG and any additional ones

  tags = merge(var.common_tags, {
    Name = var.instance_name
  })
}