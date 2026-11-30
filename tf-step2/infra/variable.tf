##########################
# 변수 정의
##########################
variable "name" {
  # 기본값 세팅
  default = "테라폼" # 타입은 값이 세팅되면 결정 -> 문자열
}
variable "age" {
  # nubmer 타입
  default = 100
}
variable "is_old" {
  # bool 타입
  default = false
}
variable "books" {
  # list 타입
  default = ["1", "2"]
}
variable "stations" {
  # map 타입
  default = {
    A = "영등포역",
    B = 100
  }
}
##########################
# *.tfvars
##########################
variable "environment" {
  type = string # 타입 강제화
  default = "dev"
  description = "개발환경(dev->prod)"
}
variable "instance_count" {
  type = number # 타입 강제화
  default = 1
  description = "생성할 서버 개수"
}

##########################
# 값 출력
##########################
output "name" {
  value = var.name
}
output "age" {
  value = var.age
}
output "is_old" {
  value = var.is_old
}
output "books" {
  value = var.books
}
output "stations" {
  value = var.stations
}
output "environment" {
  value = var.environment
}
output "instance_count" {
  value = var.instance_count
}

##########################
# 사용자 인터렉션
##########################
# variable "my_port" {
#   description = "입력 테스트용 포트"
#   type = number
# }