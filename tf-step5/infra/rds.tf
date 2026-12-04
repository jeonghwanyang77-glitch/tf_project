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

  # 저장 공간 -> 20Gib ~ 6133(?)
  allocated_storage = 20
  # 최대 증가 가능 값 지정 (필요 시 자동증가)
  max_allocated_storage = 100
  # 범용 스토리지
  storage_type = "gp3"
  # 스냅샷 사용 시 암호화 설정
  storage_encrypted = true

  # 초기 디비명
  db_name = var.db_name
  # 초기 사용자명 -> 현재는 관리자명
  username = var.db_username
  # 초기 비밀번호 직접 설정 => AWS Secrets Manager (최대보안)
  manage_master_user_password = true

  # db의 위치 => vpc, 시크릿그룹, 서브넷, multi-az

  # 삭제 방지 등

  # 태그
}