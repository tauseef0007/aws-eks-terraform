terraform {

  backend "s3" {

    bucket = "tfstate-425680120117-aws-eks-dev"

    key = "eks/dev/terraform.tfstate"

    region = "ap-south-1"

    dynamodb_table = "terraform-lock"

    encrypt = true

  }

}