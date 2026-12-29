locals {
  env     = terraform.workspace == "default" ? var.environnement : terraform.workspace
  prefixe = "${local.env}-roombook"
}

# ---------- Réseau et stockage
resource "docker_network" "reseau" {
  name = "${local.prefixe}-net"
}

# ---------- Base de données et administration (module)
module "base_donnees" {
  source = "./modules/base_donnees"

  prefixe      = local.prefixe
  reseau       = docker_network.reseau.name
  mot_de_passe = var.db_password
  port_adminer = lookup(var.ports_adminer, local.env, 8080)
}

# ---------- Application RoomBook
resource "docker_image" "roombook" {
  name         = "roombook-api:${var.version_app}"
  keep_locally = true

  build {
    context = "${path.module}/.."
    version = "2"
  }
}

resource "docker_container" "roombook" {
  name     = "${local.prefixe}-app"
  image    = docker_image.roombook.image_id
  must_run = false
  attach   = true
  logs     = true

  env = [
    "DB_HOST=db",
    "DB_NAME=roombook",
  ]

  networks_advanced {
    name = docker_network.reseau.name
  }

  depends_on = [module.base_donnees]
}
