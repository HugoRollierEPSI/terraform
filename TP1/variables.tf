variable "image_name" {
  description = "Nom de l'image Docker"
  type        = string
  default     = "nginx:latest"
}

variable "container_name" {
  description = "Nom du conteneur"
  type        = string
  default     = "nginx-terraform"
}

variable "external_port" {
  description = "Port exposé sur la machine hôte"
  type        = number
  default     = 8080
}

variable "internal_port" {
  description = "Port interne du conteneur"
  type        = number
  default     = 80
}

variable "client_count" {
  description = "Nombre de conteneurs client à lancer"
  type        = number
  default     = 3
}

variable "client_names" {
  description = "Liste des noms des conteneurs clients"
  type        = list(string)
  default     = ["Dylan", "Julien", "Nino"]
}

variable "machines" {
  description = "Liste des machines virtuelles à déployer"

  type = list(object({
    name      = string
    vcpu      = number
    disk_size = number
    region    = string
  }))

  default = [
    {
      name      = "vm-1"
      vcpu      = 2
      disk_size = 20
      region    = "eu-west-1"
    },
    {
      name      = "vm-2"
      vcpu      = 4
      disk_size = 50
      region    = "us-east-1"
    }
  ]

  # vCPU
  validation {
    condition = alltrue([
      for m in var.machines :
      m.vcpu >= 2 && m.vcpu <= 64
    ])
    error_message = "Le nombre de vCPU doit être entre 2 et 64."
  }

  # Disque
  validation {
    condition = alltrue([
      for m in var.machines :
      m.disk_size >= 20
    ])
    error_message = "La taille du disque doit être >= 20 Go."
  }

  # Région
  validation {
    condition = alltrue([
      for m in var.machines :
      contains(
        ["eu-west-1", "us-east-1", "ap-southeast-1"],
        m.region
      )
    ])
    error_message = "La région doit être : eu-west-1, us-east-1 ou ap-southeast-1."
  }
}