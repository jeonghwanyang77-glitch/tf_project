# 서비스 별 인스턴스 유형 정의
locals {
  servers = {
    web = "t3.micro"
    was = "t3.small"
    db = "t3.medium"
  }
}

output "servers_spec" {
  value = {
    # 출력을 위해 for 활용
    # 반복을 통해서 key, value 획득
    for name, type in local.servers:
    # 변수 값을 직접 사용, 문자열 내에서는 ${변수} 활용
    name => "서버명: ${name}, 인스턴스: ${type}"
  }
}

# terraform_data : 외부 인프라 없이 테라폼 자체 관리 리소스용
# 리소스 생성 시 유용
resource "terraform_data" "server" {
  # 아래 형태가 가장 많이 활용됨
  for_each = local.servers

  input = {
    # for_each에 세팅, each로 접근, 각각은 key, value
    name = each.key
    type = each.value
  }
}