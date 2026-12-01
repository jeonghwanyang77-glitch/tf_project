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
#-----------------------------------------------------
# 2. 퍼블릭 서브넷
resource "aws_subnet" "public" {
  tags = {
    Name = "ai-cp2-08-public-subnet"
  }
  vpc_id                  = aws_vpc.ai-cp2-08-vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-northeast-2a"
  map_public_ip_on_launch = true
}
# 3. 인터넷 게이트웨이
resource "aws_internet_gateway" "public" {
  # Name 태그
  tags = {
    Name = "ai-cp2-08-igw"
  }
  # vpc 설정
  vpc_id = aws_vpc.ai-cp2-08-vpc.id
}
# 4. 라우트 테이블 (igw와 라우트테이블 연결)
resource "aws_route_table" "public" {
  tags = {
    Name = "ai-cp2-08-public-rt"
  }
  vpc_id = aws_vpc.ai-cp2-08-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.public.id
  }
}
# 5. 라우트 테이블과 퍼블릭 서브넷 연결
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}
#-----------------------------------------------------
# 6. 프라이빗 서브넷
resource "aws_subnet" "private" { # 이름 교체
  tags = {
    Name = "ai-cp2-08-private-subnet" # 이름 교체
  }
  vpc_id            = aws_vpc.ai-cp2-08-vpc.id
  cidr_block        = "10.0.2.0/24" # CIDR 교체
  availability_zone = "ap-northeast-2a"
  # map_public_ip_on_launch = true    # 제외
}
# 7. Nat용 EIP 단독 생성
resource "aws_eip" "private" {
  domain = "vpc"
  tags = {
    Name = "ai-cp2-08-nat-eip"
  }
}
# 8. Nat 게이트웨이 (1회성으로만 실습)
resource "aws_nat_gateway" "private" {
  tags = {
    Name = "ai-cp2-08-nat-gw"
  }
  # was/db -> eip -> nat -> igw -> 인터넷
  # EIP 할당 (nat에서 직접 연결함)
  allocation_id = aws_eip.private.id
  # 서브넷 연결
  subnet_id = aws_subnet.public.id
  # 명시적 의존성 표기 -> IGW가 선행적 생성된 후 진행
  # NAT의 pull행위는 IGW를 통해서 외부 인터넷으로 전달됨
  # IGW가 선행적으로 구성되어야 함
  depends_on = [
    aws_internet_gateway.public
  ]

}
# 9. 라우트 테이블 (nat와 라우트테이블 연결)
resource "aws_route_table" "private" {      # 이름 변경
  tags = {
    Name = "ai-cp2-08-private-rt"           # 이름 변경
  }
  vpc_id = aws_vpc.ai-cp2-08-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.private.id # nat로 교체
  }
}
# 10. 라우트 테이블과 프라이빗 서브넷 연결
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}
#-----------------------------------------------------