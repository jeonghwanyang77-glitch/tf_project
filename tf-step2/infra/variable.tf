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