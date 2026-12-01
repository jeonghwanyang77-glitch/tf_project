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
  enable_dns_support   = true
}
# # 2. subnet 생성 (public)
resource "aws_subnet" "public" {
  # Name 태그
  tags = {
    Name = "ai-cp2-08-public-subnet"
  }
  # 암묵적 의존성 -> 서브넷은 반드시 vpc 소속임 -> vpc 먼저 생성되어야 한다
  vpc_id = aws_vpc.ai-cp2-08-vpc.id
  # CIDR 가용영역 설정, VPC 보다 작게 구성, 10.0.1 고정하겠다 (24비트 고정) -> IP는 총 256개 가능함(0~255)
  cidr_block = "10.0.1.0/24"
  # 가용영역(AZ) 지정 (리전+a|b|c|d) -> a동으로 지정 (설정) -> 서브넷 1세트만 만들겟다 의도
  availability_zone = "ap-northeast-2a"
  # 퍼블릭 IP 할당될수 있다 -> map 형태로 관리하겟다
  map_public_ip_on_launch = true
}
# # 3. IGW 생성
resource "aws_internet_gateway" "public" {
  # Name 태그
  tags = {
    Name = "ai-cp2-08-igw"
  }
  # vpc 설정
  vpc_id = aws_vpc.ai-cp2-08-vpc.id
}
# # 4. 라우트테이블 생성
resource "aws_route_table" "public" {
  # Name 태그
  tags = {
    Name = "ai-cp2-08-public-rt"
  }
  # vpc 설정
  vpc_id = aws_vpc.ai-cp2-08-vpc.id
  # 라우트 정보 (IGW <-> 라우트 테이블 연결)
  route {
    cidr_block = "0.0.0.0/0"                    # 모든 대역폭
    gateway_id = aws_internet_gateway.public.id # IGW 설정
  }
}
# # 5. 연결 생성 (퍼블릭 서브넷 <-> 라우트 테이블 연결)
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}