variable "docker_host" {
    type = string
    default = "localhost"
}

variable "bind_ip" {
    type = string
    default = "127.0.0.1"
}

variable "port" {
    type = number
    default = 8080
}

variable "public_url" {
  type    = string
  default = ""
}