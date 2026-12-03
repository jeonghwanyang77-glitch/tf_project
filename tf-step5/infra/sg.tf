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
}

# web : 인바운드 80포트
resource "aws_security_group" "web" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-web-sg"
  tags   = {
    Name = "${local.project}-web-SG"
  }
}
# internal ALB : 인바운드 8000포트
resource "aws_security_group" "internal_alb" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-internal-alb-sg"
  tags   = {
    Name = "${local.project}-internal-alb-SG"
  }
}
# was : 인바운드 8000포트
resource "aws_security_group" "was" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-was-sg"
  tags   = {
    Name = "${local.project}-was-SG"
  }
}
# rds : 인바운드 3306포트
resource "aws_security_group" "rds" {
  vpc_id = aws_vpc.main.id
  name   = "${local.project}-rds-sg"
  tags   = {
    Name = "${local.project}-rds-SG"
  }
}