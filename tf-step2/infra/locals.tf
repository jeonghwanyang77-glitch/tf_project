# 정의
locals {
  # local {} 내부에서 변수들을 정의
  project = "인프라 자동화"
  env     = "dev"
  # 로컬 변수 참조시 => ${local.이름}
  # 여러 변수를 조합하여 리소스명 구성, 태그 값 구성등등 활용
  name    = "${local.project}-${local.env}-${var.environment}"
}

# 출력확인
output "local_value" {
  value = local.name
}