# Cuentas de servicio de cada servicio (minimo privilegio)
resource "google_service_account" "backend" {
  account_id   = "acortador-backend"
  display_name = "Backend del acortador"

  depends_on = [google_project_service.apis]
}

resource "google_service_account" "frontend" {
  account_id   = "acortador-frontend"
  display_name = "Frontend del acortador"

  depends_on = [google_project_service.apis]
}

resource "google_project_iam_member" "backend_cloudsql" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.backend.email}"
}

# Cada servicio solo lee los secretos que necesita
resource "google_secret_manager_secret_iam_member" "backend_db_password" {
  secret_id = google_secret_manager_secret.db_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.backend.email}"
}

resource "google_secret_manager_secret_iam_member" "backend_shared_secret" {
  secret_id = google_secret_manager_secret.shared_secret.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.backend.email}"
}

resource "google_secret_manager_secret_iam_member" "frontend_shared_secret" {
  secret_id = google_secret_manager_secret.shared_secret.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.frontend.email}"
}

# Acceso del evaluador: EXACTAMENTE estos dos roles y ninguno mas.
# Se usa iam_member (aditivo) para no pisar otros permisos del proyecto.
resource "google_project_iam_member" "evaluator_viewer" {
  project = var.project_id
  role    = "roles/viewer"
  member  = "user:${var.evaluator_email}"
}

resource "google_project_iam_member" "evaluator_project_deleter" {
  project = var.project_id
  role    = "roles/resourcemanager.projectDeleter"
  member  = "user:${var.evaluator_email}"
}

# Opcional: companeros del equipo. Ojo: si haces destroy, pierden este rol.
resource "google_project_iam_member" "teammates" {
  for_each = toset(var.teammates)

  project = var.project_id
  role    = "roles/owner"
  member  = "user:${each.value}"
}
