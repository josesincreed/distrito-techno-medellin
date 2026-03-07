terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket         = "distrito-techno-medellin-tf-state-dev"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "distrito-techno-medellin-tf-lock-dev"
    encrypt        = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

#####################################
# DynamoDB Module
#####################################

module "dynamodb" {
  source = "../../modules/dynamodb"

  project_name = var.project_name
  environment  = "dev"
}

#####################################
# Lambda Module
#####################################

module "lambda" {
  source = "../../modules/lambda"

  project_name    = var.project_name
  environment     = "dev"
  lambda_zip_path = "../../../backend/functions/events-handler/lambda.zip"
  dynamodb_table_arn = module.dynamodb.table_arn
  dynamodb_table_name = module.dynamodb.table_name


}

#####################################
# API Module
#####################################

module "api" {
  source = "../../modules/api"

  project_name         = var.project_name
  environment          = "dev"
  lambda_invoke_arn    = module.lambda.invoke_arn
  lambda_function_name = module.lambda.function_name
}

#####################################
# Terraform Backend Infrastructure
#####################################

module "tf_backend" {
  source = "../../modules/tf-backend"

  project_name = var.project_name
  environment  = "dev"
}
