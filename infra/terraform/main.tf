terraform {
  required_version = "~> 1.17"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project   = "wedding-card-invitation-web"
      ManagedBy = "terraform"
    }
  }
}

# For resources that must be globally unique (Cognito domain, S3)
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}
