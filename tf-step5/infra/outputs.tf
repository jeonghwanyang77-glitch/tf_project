###############################################
# 인프라 구성 후 생성되는 동적 값, 변수 값등 출력
###############################################
output "common_tags" {
  value       = local.common_tags
  description = "모든 리소스에 삽입되는 공용 태그"
}

output "azs" {
  value       = local.azs
  description = "멀티 az 사용 값"
}

# 인프라 구성 후 출력 값
output "public_alb_url" {
  value       = "http://${aws_lb.public.dns_name}"
  description = "브라우저상 접속 주소"
}

output "public_alb_dns" {
  value       = aws_lb.public.dns_name
  description = "alb 주소"
}

output "rds_endpoint" {
  value       = aws_db_instance.mysql.endpoint
  description = "db 엑세스 주소"
}

output "rds_secret_arn" {
  # try() 예외처리 함수, 오류 발생 시 2번 인자값으로 대체함
  value       = try(aws_db_instance.mysql.master_user_secret[0].secret_arn, null)
  description = "aws secret manager에서 관리하는 db 비밀번호 arn"
}