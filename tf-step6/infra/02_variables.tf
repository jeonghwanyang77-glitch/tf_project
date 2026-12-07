# ───────────────────────────
# 공통 환경 변수
# ───────────────────────────
variable "aws_region" {
  default     = "ap-northeast-2"
  description = "AWS내 구성된 인프라의 리전"
  type        = string
}

variable "environment" {
  default     = "dev"
  description = "구동환경, 단 workspace로 state 대체 가능"
  type        = string
}

variable "project_name" {
  default     = "ai-cp2-08-eks-auto"
  description = "리소스에 적용할 프로젝트명"
  type        = string
}