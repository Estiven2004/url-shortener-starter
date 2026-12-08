output "frontend_url" {
  description = "URL publica del frontend (va en ENTREGA.yaml)"
  value       = google_cloud_run_v2_service.frontend.uri
}

output "backend_url" {
  value = google_cloud_run_v2_service.backend.uri
}

output "artifact_registry" {
  description = "Prefijo para las imagenes de Docker"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.images.repository_id}"
}

output "sql_connection_name" {
  value = google_sql_database_instance.main.connection_name
}
