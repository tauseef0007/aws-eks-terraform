module "network" {

  source = "./modules/vpc-network"

  project_name = var.project_name

  environment = var.environment

  vpc = var.vpc

  subnets = var.subnets

  common_tags = var.common_tags

}