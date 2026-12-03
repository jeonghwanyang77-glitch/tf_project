#############################################
# 보안 그룹 : ALB. web, internal ALB, was, rds
#############################################

# ALB : 인바운드 80포트
resource "aws_security_group" "public_alb" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-public-alb-sg"
  tags   = {
    Name = "${local.project}-public-alb-SG"
  }
  ingress {
    description = "HTTP from internet"
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = [ "0.0.0.0/0" ]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = [ "0.0.0.0/0" ]
  }
}

# web : 인바운드 80포트
resource "aws_security_group" "web" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-web-sg"
  tags   = {
    Name = "${local.project}-web-SG"
  }
  ingress {
    description = "HTTP from public ALB"
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    # cidr_blocks = [ "0.0.0.0/0" ]
    # public ALB 보안그룹 지정 -> 접근성 제한
    security_groups = [ aws_security_group.public_alb.id ]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = [ "0.0.0.0/0" ]
  }
}
# internal ALB : 인바운드 8000포트
resource "aws_security_group" "internal_alb" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-internal-alb-sg"
  tags   = {
    Name = "${local.project}-internal-alb-SG"
  }
  ingress {
    description = "was request from web"
    protocol    = "tcp"
    from_port   = 8000
    to_port     = 8000
    # cidr_blocks = [ "0.0.0.0/0" ]
    # web 보안그룹 지정 -> 접근성 제한
    security_groups = [ aws_security_group.web.id ]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = [ "0.0.0.0/0" ]
  }
}
# was : 인바운드 8000포트
resource "aws_security_group" "was" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-was-sg"
  tags   = {
    Name = "${local.project}-was-SG"
  }
  ingress {
    description = "application traffic from internal ALB"
    protocol    = "tcp"
    from_port   = 8000
    to_port     = 8000
    # cidr_blocks = [ "0.0.0.0/0" ]
    # internal ALB 보안그룹 지정 -> 접근성 제한
    security_groups = [ aws_security_group.internal_alb.id ]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = [ "0.0.0.0/0" ]
  }
}
# rds : 인바운드 3306포트
resource "aws_security_group" "rds" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-rds-sg"
  tags   = {
    Name = "${local.project}-rds-SG"
  }
  ingress {
    description = "mysql traffic from was"
    protocol    = "tcp"
    from_port   = 3306
    to_port     = 3306
    # cidr_blocks = [ "0.0.0.0/0" ]
    # was 보안그룹 지정 -> 접근성 제한
    security_groups = [ aws_security_group.was.id ]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = [ "0.0.0.0/0" ]
  }
}