/*
DEBER 07

provider "aws" {
  region = "us-east-1"
}

// CREAR SECURITY GROUP EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "Security Group para mi instancia de Terraform"
  vpc_id      = "vpc-0b00fca964fd3d8d5"
}

// CREAR SECURITY GROUP ELB ---
resource "aws_security_group" "mi-sg-terraform-elb" {
  name        = "mi-security-group-terraform-elb"
  description = "Security Group para mi load balancer de Terraform"
  vpc_id      = "vpc-0b00fca964fd3d8d5"
}

// REGLAS DE ENTRADA INSTANCIAS
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "entrada_http_instancias" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  referenced_security_group_id = aws_security_group.mi-sg-terraform-elb.id
}

// REGLAS DE SALIDA INSTANCIAS
resource "aws_vpc_security_group_egress_rule" "salida_all_traffic_instancias" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

// REGLAS DE ENTRADA ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_elb" {
  security_group_id = aws_security_group.mi-sg-terraform-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

// REGLAS DE SALIDA ELB
resource "aws_vpc_security_group_egress_rule" "salida_all_traffic_elb" {
  security_group_id = aws_security_group.mi-sg-terraform-elb.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

// INSTANCIAS EC2
resource "aws_instance" "mi_instancia_web" {
  ami             = "ami-03131b864b200af53"                                 
  instance_type   = "t2.medium"                            
  key_name        = "mi-primera-llaves-fc"                             
  count           = 3      
  tags = {
    Name = "Instancia ELB - ${count.index + 1}" 
  }

  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
}
*/

provider "aws" {
  region = "us-east-1"
}

// CREAR SECURITY GROUP EC2 ----
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "Security Group para mi instancia de Terraform"
  vpc_id      = "vpc-0b00fca964fd3d8d5"
}

// CREAR SECURITY GROUP ELB ---
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"
  description = "Security Group para mi load balancer de Terraform"
  vpc_id      = "vpc-0b00fca964fd3d8d5"
}

// REGLAS ENTRADA SG EC2 -------------------------------------------
// Regla de entrada HTTP
resource "aws_vpc_security_group_ingress_rule" "http_ingress_ec2" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

// Regla SSH (Opcional)

// REGLAS SALIDA SG EC2 -------------------------------------------
// Regla de salida a Internet
resource "aws_vpc_security_group_egress_rule" "internet_egress_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

// REGLAS ENTRADA SG ELB -------------------------------------------
// Regla de entrada HTTP
resource "aws_vpc_security_group_ingress_rule" "http_ingress_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

// REGLAS SALIDA SG ELB -------------------------------------------
// Regla de salida a HTTP
resource "aws_vpc_security_group_egress_rule" "http_egress_elb" {
  security_group_id            = aws_security_group.mi-sg-elb.id
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

// Creación de las 3 instancias EC2
resource "aws_instance" "mi-instancia-ec2" {
  ami                    = "ami-03131b864b200af53"
  instance_type          = "t2.micro"
  key_name               = "mi-par-clabees-elb"
  count                  = 3
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
  user_data              = <<-USERDATA
  #!/bin/bash

  # Actualizar el sistema
  dnf update -y

  # Instalar Apache
  dnf install -y httpd

  # Habilitar e iniciar Apache
  systemctl enable --now httpd

  # Declarar las variables
  IP=$(hostname -I)
  USUARIO=$(whoami)
  HOSTNAME=$(hostname)
  FECHA=$(date)

  # Crear página HTML
  cat > /var/www/html/index.html <<HTML
  <!DOCTYPE html>
  <html lang="es">
  <head>
      <meta charset="UTF-8">
      <title>Mi primera instancia EC2</title>
  </head>
  <body>
      <h1>Bienvenidos a AWS</h1>
      <h2>IP: $IP</h2>
      <h2>Usuario: $USUARIO</h2>
      <h2>Hostname: $HOSTNAME</h2>
      <h2>Fecha: $FECHA</h2>
  </body>
  </html>
  HTML
USERDATA

  tags = {
    Name = "mi-instancia-ec2-${count.index + 1}"
  }

}

// Crear ALB
resource "aws_alb" "mi-alb" {
  name = "mi-alb-terraform"
  // false: Es un balanceador público, true: Es un balanceador privado
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"
  security_groups    = [aws_security_group.mi-sg-elb.id]
  subnets = ["subnet-0ab93f67c68ff46f4",
    "subnet-074c101ecd47cd1d7",
    "subnet-038e1dee80502abfd",
    "subnet-0367b231c90c185b3",
    "subnet-0463f1c3979338547",
  "subnet-00c3c4e86916d37fe"]

  tags = {
    Name = "mi-alb-terraform"
  }
}

// Crear el Target Group
resource "aws_lb_target_group" "mi-target-group" {
  name                          = "mi-target-group-terraform"
  port                          = 80 // protocolo con el que se comunica con las instancias
  protocol                      = "HTTP"
  protocol_version              = "HTTP1"
  target_type                   = "instance"
  vpc_id                        = "vpc-0b00fca964fd3d8d5" // VPC donde se encuentran las instancias
  load_balancing_algorithm_type = "round_robin"
  // Health Checks
  health_check {
    //Habilitar comprobaciones de salud
    enabled = true
    // Protocolo para el health check
    protocol            = "HTTP"
    port                = 80
    path                = "/"
    interval            = 30    // Tiempo para preguntar
    timeout             = 5     // tiempo máximo de espera
    healthy_threshold   = 2     // Número de respuestas exitosas para considerarlo saludables
    unhealthy_threshold = 2     // Número de respuestas fallidas para considerar la instancia no saludable
    matcher             = "200" // Código de respusta para declararlo como válido
  }
  tags = {
    Name = "mi-target-group-terraform"
  }
}

// Asociar las instanias al target group
resource "aws_lb_target_group_attachment" "mi-target-group-attachment" {
  count = 3
  // Identificador arn del target group
  target_group_arn = aws_lb_target_group.mi-target-group.arn // arn es el nombre con el que se identifica a un recurso de aws
  // Identificador de la instancia EC2 con la que se asociará el target group
  target_id = aws_instance.mi-instancia-ec2[count.index].id
  // Puerto donde están escuchando las instancias, debe ser el mismo que del target group
  port = 80
}

// Crear el listener del ALB
// Es donde va a estar escuchando el balanceador
resource "aws_lb_listener" "mi-listener" {
  // Identificador arn del balanceador
  load_balancer_arn = aws_alb.mi-alb.arn
  // Puerto donde está escuchando el listener
  port     = 80
  protocol = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mi-target-group.arn
  }
}
