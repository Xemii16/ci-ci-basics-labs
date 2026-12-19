variable "environment_name" {
  type = string
}

variable "edge_network_name" {
  type    = string
  default = "lab-05-edge"
}

variable "image_digest" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "app_secret" {
  type      = string
  sensitive = true
}

variable "cat_greeting" {
  type = string
}

variable "log_level" {
  type    = string
  default = "info"
}

variable "cats_per_page" {
  type    = number
  default = 3
}