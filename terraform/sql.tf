# Cloud SQL no deja reutilizar el nombre de una instancia borrada durante varios
# dias, asi que el sufijo aleatorio permite destruir y recrear sin problemas.
resource "random_id" "sql_suffix" {
  byte_length = 3
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "google_sql_database_instance" "main" {
  name                = "acortador-db-${random_id.sql_suffix.hex}"
  region              = var.region
  database_version    = "POSTGRES_15"
  deletion_protection = false

  settings {
    tier              = "db-f1-micro"
    edition           = "ENTERPRISE"
    availability_type = "ZONAL"
    disk_size         = 10
    disk_autoresize   = false

    # IP publica sin redes autorizadas: nadie entra por IP.
    # Cloud Run se conecta por el conector integrado (socket /cloudsql).
    ip_configuration {
      ipv4_enabled = true
    }
  }

  depends_on = [google_project_service.apis]
}

resource "google_sql_database" "app" {
  name     = "shortener"
  instance = google_sql_database_instance.main.name

  # La instancia entera se borra al destruir; evita errores de borrado.
  deletion_policy = "ABANDON"
}

resource "google_sql_user" "app" {
  name     = "shortener"
  instance = google_sql_database_instance.main.name
  password = random_password.db.result

  # El usuario es dueno de la tabla que crea el backend; sin esto el
  # destroy puede fallar al intentar borrarlo.
  deletion_policy = "ABANDON"
}
