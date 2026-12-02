# IDs de las instancias
output "ids_instancias" {
  description = "IDs de las instancias creadas"
  value       = aws_instance.mi_instancia_efs[*].id
}

# Cantidad de instancias
output "cantidad_instancias" {
  description = "Cantidad de instancias creadas"
  value       = length(aws_instance.mi_instancia_efs)
}

# IPs públicas de las instancias
output "ip_publica_instancias" {
  description = "IPs públicas de las instancias creadas"
  value       = aws_instance.mi_instancia_efs[*].public_ip
}

# Zonas de disponibilidad
output "zonas_disponibilidad" {
  description = "Zonas de disponibilidad de las instancias"
  value       = aws_instance.mi_instancia_efs[*].availability_zone
}

# ID del sistema de archivos EFS
output "efs_id" {
  description = "ID del sistema de archivos EFS"
  value       = aws_efs_file_system.mi_efs.id
}

# DNS del sistema de archivos EFS
output "efs_dns" {
  description = "DNS del sistema de archivos EFS"
  value       = aws_efs_file_system.mi_efs.dns_name
}

# Security Group de EC2
output "sg_ec2_id" {
  description = "ID del Security Group de EC2"
  value       = aws_security_group.mi-sg-efs-instancias-14.id
}

# Security Group de EFS
output "sg_efs_id" {
  description = "ID del Security Group de EFS"
  value       = aws_security_group.mi-sg-efs-14.id
}
