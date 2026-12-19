module "stack" {
  source = "../../modules/stack"
  environment_name = "integration"
  edge_network_name = var.edge_network_name
  image_digest = var.image_digest
  db_password = var.db_password
  app_secret = var.app_secret
  cat_greeting = var.cat_greeting
  log_level = var.log_level
  cats_per_page = var.cats_per_page
}