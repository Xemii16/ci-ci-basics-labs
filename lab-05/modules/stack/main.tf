resource "docker_network" "private" {
  name = "${var.environment_name}-application-network"
}

resource "docker_volume" "pgdata" {
  name = "${var.environment_name}-pgdata"
}

resource "docker_image" "postgres" {
    name = "postgres:16-alpine"
    keep_locally = true
}

resource "docker_container" "db" {
  name  = "${var.environment_name}-postgres-db"
  image = docker_image.postgres.image_id

  volumes {
    volume_name = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.private.name
  }

  env = [
    "POSTGRES_PASSWORD=${var.db_password}",
    "POSTGRES_DB=application",
  ]
}

resource "docker_image" "nginx" {
    name = "nginx:1.27-alpine"
    keep_locally = true
}

resource "docker_container" "web-application" {
  count = 2
  name  = "${var.environment_name}-web-application-${count.index}"
  image = var.image_digest

  env = [
    "APP_ENV=${var.environment_name}",
    "LOG_LEVEL=${var.log_level}",
    "CAT_GREETING=${var.cat_greeting}",
    "CATS_PER_PAGE=${var.cats_per_page}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=postgresql://postgres:${var.db_password}@${docker_container.db.name}:5432/application",
    "IMAGE_DIGEST=${var.image_digest}",
  ]

  networks_advanced {
    name = docker_network.private.name
  }
}

resource "docker_container" "proxy" {
  name  = "${var.environment_name}-proxy"
  image = docker_image.nginx.image_id

  upload {
    file = "/etc/nginx/nginx.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.web-application[*].name
    })
  }

  networks_advanced {
    name = var.edge_network_name
  }

  networks_advanced {
    name = docker_network.private.name
  }

  lifecycle {
    replace_triggered_by = [
      docker_container.web-application
    ]
  }
}