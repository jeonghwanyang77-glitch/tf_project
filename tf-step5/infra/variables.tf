#####################################
# tf 전체에서 사용한 변수 정의
#####################################
variable "region" {
  default     = "ap-northeast-2"
  description = "AWS에 구성된 인프라의 리전"
  type        = string
}

variable "environment" {
  default     = "dev"
  description = "구동환경, 단 workspace로 state 대체 가능"
  type        = string
}

variable "instance_type" {
  default     = "t3.micro"
  description = "WEB/WAS 서비스의 EC2 인스턴스 유형"
  type        = string
}

variable "web_desired_capacity" {
  default     = 2
  description = "WEB 서비스의 EC2 인스턴스 개수"
  type        = number
}

variable "was_desired_capacity" {
  default     = 2
  description = "WAS 서비스의 EC2 인스턴스 개수"
  type        = number
}

# 4. 관리자 표식
variable "my_id" {
  default     = "ai-cp2-08"
  description = "인프라 관리자/프로젝트 관리 구분 값"
  type        = string
}

# rds-mysql(db) 섹션
variable "db_instance_class" {
  default     = "db.t3.micro"
  description = "DB 인스턴스 클래스 값"
  type        = string
}

variable "db_name" {
  default     = "appdb"
  description = "초기 생성될 데이터베이스 이름"
  type        = string
}

variable "db_username" {
  default     = "admin"
  description = "RDS 관리자명"
  type        = string
}