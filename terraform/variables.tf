variable "project_id" {
  description = "ID del proyecto de Google Cloud"
  type        = string
  default     = "url-shortener-20262"
}

variable "region" {
  description = "Region donde se despliega todo"
  type        = string
  default     = "us-central1"
}

variable "evaluator_email" {
  description = "Cuenta del evaluador (solo viewer y projectDeleter)"
  type        = string
  default     = "vdrestrepot@unal.edu.co"
}

variable "teammates" {
  description = "Correos del equipo que reciben roles/owner (opcional)"
  type        = list(string)
  default     = []
}

variable "backend_image" {
  description = "Imagen del backend. Por defecto una imagen de prueba publica"
  type        = string
  default     = "us-central1-docker.pkg.dev/url-shortener-20262/acortador/backend:63b367b"
}

variable "frontend_image" {
  description = "Imagen del frontend. Por defecto una imagen de prueba publica"
  type        = string
  default     = "us-central1-docker.pkg.dev/url-shortener-20262/acortador/frontend:63b367b"
}
