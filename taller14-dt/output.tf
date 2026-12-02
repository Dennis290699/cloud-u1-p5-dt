output "ids_instancias" {
  description = "IDs de las instancias creadas"
  value       = aws_instance.mi_instancia_efs[*].id
}

output "ip_publica_instancias" {
  description = "IPs publicas de las instancias creadas"
  value       = aws_instance.mi_instancia_efs[*].public_ip
}

output "zonas_disponibilidad" {
  description = "Zonas de disponibilidad de las instancias creadas"
  value       = aws_instance.mi_instancia_efs[*].availability_zone
}

output "efs_dns_name" {
  description = "DNS del EFS para montar en las instancias"
  value       = aws_efs_file_system.mi_efs.dns_name
}