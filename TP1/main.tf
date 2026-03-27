terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.5.0"
    }
  }
}

provider "docker" {
  host = "tcp://localhost:2375"
}

resource "docker_image" "nginx" {
  name         = var.image_name
  keep_locally = true
}

resource "docker_network" "nginx_network" {
  name = "nginx_network"
}

resource "docker_container" "nginx" {
  name  = var.container_name
  image = docker_image.nginx.image_id

  ports {
    internal = var.internal_port
    external = var.external_port
  }

  networks_advanced {
    name    = docker_network.nginx_network.name
    aliases = ["nginx"]
  }
}

resource "docker_container" "client" {
  for_each = toset(var.client_names)

  name  = "server-${each.value}"
  image = "appropriate/curl"

  command = [
    "sh",
    "-c",
    "curl http://nginx:80 && sleep 30"
  ]

  depends_on = [docker_container.nginx]

  networks_advanced {
    name = docker_network.nginx_network.name
  }
}

output "nginx_container_id" {
  description = "ID du conteneur nginx créé par Terraform"
  value       = docker_container.nginx.id
}

resource "null_resource" "test_nginx_url" {

  depends_on = [docker_container.nginx]

  provisioner "local-exec" {
    command = "curl -s http://localhost:${var.external_port} | findstr Welcome"
  }
}