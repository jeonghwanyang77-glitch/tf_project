# 내장함수는 필요 시 찾아서 사용
output "upper" {
  # upper( 변수 ) => 변수 값을 모두 대문자 변환 (알파벳 문자만 해당)
  value = upper( local.name )
}