############################################
# RDS 서비스 구성, msql 제품 생성
# - RDS Mysql Multi-AZ
# - 비번을 AWS Secrets Manager 사용하여 관리
############################################

# db 인스턴스 생성
resource "aws_db_instance" "mysql" {
  # 다른 인스턴스와 구분 값
  identifier = "${local.project}-mysql"

  # 엔진
  engine = "mysql"

  # 인스턴스 유형
  instance_class = var.db_instance_class
}