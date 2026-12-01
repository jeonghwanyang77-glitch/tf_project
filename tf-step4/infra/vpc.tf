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

# 4. 라우트 테이블 (igw와 라우트테이블 연결)

# 5. 라우트 테이블과 퍼블릭 서브넷 연결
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
# 7. Nat용 EIP

# 8. Nat 게이트웨이

# 9. 라우트 테이블 (nat와 라우트테이블 연결)

# 10. 라우트 테이블과 프라이빗 서브넷 연결
#-----------------------------------------------------