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












# 3. pem파일 등 키 이름 설정
variable "key_name" {
  default = "ai-cp2-08-key"
}

# 4. 관리자 표식
variable "my_id" {
  default = "ai-cp2-08"
}