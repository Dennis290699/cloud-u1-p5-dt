provider "aws" {
  region = var.region
}

# SECURITY GROUPS

// Security Group para el EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "Prueba desde terraform"
  vpc_id      = var.vpc_id
}

// Security Group para el ELB
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"
  description = "Prueba desde terraform"
  vpc_id      = var.vpc_id
}

# REGLAS DE ENTRADA Y SALIDA - ELB

// Entrada HTTP (80) al ELB desde cualquier IP
resource "aws_vpc_security_group_ingress_rule" "elb_entrada_http" {
  security_group_id = aws_security_group.mi-sg-elb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "elb_salida_ec2" {
  security_group_id            = aws_security_group.mi-sg-elb.id
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# REGLAS DE ENTRADA Y SALIDA - EC2

// Entrada HTTP (80) a las EC2 SOLO desde el Security Group del ELB
resource "aws_vpc_security_group_ingress_rule" "ec2_entrada_desde_elb" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

// Entrada SSH (22) para conectarse a las instancias
resource "aws_vpc_security_group_ingress_rule" "ec2_entrada_ssh" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

// Salida de todo el tráfico hacia internet (actualizaciones, instalación de Apache/Nginx, etc.)
resource "aws_vpc_security_group_egress_rule" "ec2_salida_internet" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# INSTANCIAS EC2 (3 INSTANCIAS)

resource "aws_instance" "mi_instancia_ec2" {
  ami                    = var.ami_id
  instance_type          = var.tipo_instancia
  key_name               = var.nombre_llave
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
  count                  = var.cantidad_instancias

  user_data = <<-EOF
      #!/bin/bash
      #Actualizar paquetes
      dnf update -y
      #Instalar apache
      dnf install -y httpd
      #inicializar y habilitar apache
      systemctl enable --now httpd
      #Declarar las variables
      IP=$(hostname -I)
      USUARIO=$(whoami)
      HOSTNAME=$(hostname)
      FECHA=$(date)
      #Construir la pagina HTML
      cat > /var/www/html/index.html <<EOF
      <!DOCTYPE html>
      <html lang="es">
      <head>
      <meta charset="UTF-8">
      <title>Mi primera instancia por Dennis Trujillo</title>
      </head>
      <body>
      <h1>IP: $IP</h1>
      <h1>Usuario: $USUARIO</h1>
      <h1>Hostname: $HOSTNAME</h1>
      <h1>Fecha: $FECHA</h1>
      </body>
      </html>
    EOF

  tags = {
    Name = "Mi Instancia EC2 - ${count.index + 1}"
  }
}

# Crear el ALB
resource "aws_alb" "mi-alb-dt" {
  name = "mi-alb-terraform-dt"
  # false: balanceador publico, true: balanceador interno/privado
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"
  security_groups    = [aws_security_group.mi-sg-elb.id]
  subnets            = var.subnets_ids
  tags = {
    Name = "mi-alb-terraform-dt"
  }
}

# Crear el target group
resource "aws_lb_target_group" "mi-target-group" {
  name                          = "mi-target-group-terraform-dt"
  port                          = 80
  protocol                      = "HTTP"
  protocol_version              = "HTTP1"
  target_type                   = "instance"
  vpc_id                        = var.vpc_id
  load_balancing_algorithm_type = "round_robin"
  health_check {
    enabled             = true
    protocol            = "HTTP"
    port                = 80
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
  tags = {
    Name = "mi-target-group-terraform-dt"
  }
}

# Asociar las instancias EC2 al target group
resource "aws_lb_target_group_attachment" "mi-target-group-attachment" {
  count            = 3
  target_group_arn = aws_lb_target_group.mi-target-group.arn
  target_id        = aws_instance.mi_instancia_ec2[count.index].id
  port             = 80
}

# Creacion de listener del ALB
resource "aws_lb_listener" "mi-listener" {
  load_balancer_arn = aws_alb.mi-alb-dt.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mi-target-group.arn
  }
}
