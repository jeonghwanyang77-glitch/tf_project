# 1. vpc 생성
resource "aws_vpc" "ai-cp2-08-vpc" {
  # 이름 태그
  tags = {
    Name = "ai-cp2-08-vpc"
  }
  # IPv4 CIDR 블록, 앞에서부터 16비트 고정 => 제약사항 부여
  cidr_block = "10.0.0.0/16"
  # 구성상 설정
  enable_dns_hostnames = true
  enable_dns_support =  true
}
# # 2. subnet 생성 (public)
# resource "aws_subnet" "public" {
  
# }
# # 3. IGW 생성
# resource "aws_internet_gateway" "public" {
  
# }
# # 4. 라두트 테이블 생성
# resource "aws_route_table" "publci" {
  
# }
# # 5. 연결 생성
# resource "aws_route_table_association" "public" {
  
# }