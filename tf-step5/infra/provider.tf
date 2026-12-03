provider "aws" {
  region = var.region
  # 공통태그 적용 -> 기본 태그로 적용하겠다 -> 리소스에 기본 반영됨
  default_tags {
    tags = local.common_tags
  }
}