terraform {
  required_version = ">= 1.5"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

resource "docker_network" "network" {
  name = "application-network"
}

resource "docker_volume" "pgdata" {
  name = "pgdata"
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_image" "postgres" {
    name = "postgres:16-alpine"
    keep_locally = true
}

resource "docker_container" "db" {
  name  = "postgres-db"
  image = docker_image.postgres.image_id

  volumes {
    volume_name = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.network.name
  }

  env = [
    "POSTGRES_PASSWORD=${random_password.db.result}",
    "POSTGRES_DB=application",
  ]
}

resource "docker_image" "nginx" {
    name = "nginx:1.27-alpine"
    keep_locally = true
}

resource "docker_container" "web-application" {
  count = 2
  name  = "web-application-${count.index}"
  image = docker_image.nginx.image_id
  
  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = file("${path.module}/web.conf")
  }

  networks_advanced {
    name = docker_network.network.name
  }
}

resource "docker_container" "proxy" {
  name  = "proxy"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = var.port
    ip = var.bind_ip
  }

  upload {
    file = "/etc/nginx/nginx.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.web-application[*].name
    })
  }

  networks_advanced {
    name = docker_network.network.name
  }
}