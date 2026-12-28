
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Existing S3 bucket
# Created previously in AWS Academy.
# We reference it directly because the Academy SCP blocks
# Terraform's Object Lock configuration read.

locals {
  bucket_name = "bun-sengleang-cc-lab10-2026-638252938850"
  bucket_arn  = "arn:aws:s3:::bun-sengleang-cc-lab10-2026-638252938850"
}

# Bucket ownership controls
resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = local.bucket_name

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Allow public access configuration
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = local.bucket_name

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Bucket ACL
resource "aws_s3_bucket_acl" "bucket_acl" {
  depends_on = [
    aws_s3_bucket_ownership_controls.ownership,
    aws_s3_bucket_public_access_block.public_access
  ]

  bucket = local.bucket_name
  acl    = "public-read"
}

# Upload index.html
resource "aws_s3_object" "index" {
  bucket       = local.bucket_name
  key          = "index.html"
  source       = "index.html"
  content_type = "text/html"
}

# Public read policy
data "aws_iam_policy_document" "allow_access" {
  statement {
    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "s3:GetObject"
    ]

    resources = [
      local.bucket_arn,
      "${local.bucket_arn}/*"
    ]
  }
}

resource "aws_s3_bucket_policy" "bucket_policy" {
  bucket = local.bucket_name
  policy = data.aws_iam_policy_document.allow_access.json

  depends_on = [
    aws_s3_bucket_public_access_block.public_access
  ]
}


# Use the existing LabRole
data "aws_iam_role" "LambdaRole" {
  name = "LabRole"
}

# Package Lambda Python code into ZIP
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "lambda.py"
  output_path = "lambda_function_payload.zip"
}

# Create Lambda function
resource "aws_lambda_function" "LambdaFunction" {
  filename         = "lambda_function_payload.zip"
  function_name    = "LambdaFunction"
  role             = data.aws_iam_role.LambdaRole.arn
  handler          = "lambda.lambda_handler"
  source_code_hash = data.archive_file.lambda.output_base64sha256
  runtime          = "python3.11"
}


# Create Lambda Function URL
resource "aws_lambda_function_url" "lambda_url" {
  function_name      = aws_lambda_function.LambdaFunction.function_name
  authorization_type = "NONE"
}

# Allow public access through Function URL
resource "aws_lambda_permission" "allow_public_url" {
  statement_id           = "AllowPublicFunctionUrl"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.LambdaFunction.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# Output Function URL
output "function_url" {
  value = aws_lambda_function_url.lambda_url.function_url
}


# Additional permission required for public Function URL invocation
resource "aws_lambda_permission" "allow_public_invoke" {
  statement_id  = "AllowPublicInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.LambdaFunction.function_name
  principal     = "*"
}


# Security Group for React Application
resource "aws_security_group" "instance_sg" {
  name        = "allow-port-3000"
  description = "Allow inbound traffic on port 3000"

  ingress {
    description = "React application"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}


# Default VPC
data "aws_vpc" "default" {
  default = true
}

# Public subnet
resource "aws_subnet" "public_subnet" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = "172.31.100.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "lab10-public-subnet"
  }
}

# Associate subnet with existing default route table
resource "aws_route_table_association" "public_subnet_association" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = "rtb-0677d832509e1bb28"
}


# EC2 Instance
resource "aws_instance" "my_app" {
  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = "t2.micro"

  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.instance_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y git

    curl -fsSL https://rpm.nodesource.com/setup_16.x | bash -
    yum install -y nodejs

    cd /home/ec2-user
    git clone https://github.com/Educative-Content/my-reactapp.git
    cd my-reactapp

    npm install
    nohup npm start > /var/log/react-app.log 2>&1 &
  EOF

  tags = {
    Name = "clab-app"
  }
}

# Output EC2 Public IP
output "public_ip" {
  value = aws_instance.my_app.public_ip
}
