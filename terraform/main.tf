module "networking" {
  source = "./modules/networking"
}

module "security" {
  source = "./modules/security"
  vpc_id = module.networking.vpc_id
}

module "compute" {
  source = "./modules/compute"

  app_subnet_ids        = module.networking.app_subnet_ids
  app_security_group_id = module.security.app_security_group_id

  public_subnet_ids     = module.networking.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
  vpc_id                = module.networking.vpc_id
  database_secret_arn   = module.database.master_secret_arn
}

module "database" {
  source = "./modules/database"

  database_subnet_ids        = module.networking.database_subnet_ids
  database_security_group_id = module.security.database_security_group_id
}
module "monitoring" {
  source = "./modules/monitoring"

  asg_name                = module.compute.asg_name
  alb_arn_suffix          = module.compute.alb_arn_suffix
  target_group_arn_suffix = module.compute.target_group_arn_suffix
}

module "frontend" {
  source = "./modules/frontend"

  alb_dns_name = module.compute.alb_dns_name
}

