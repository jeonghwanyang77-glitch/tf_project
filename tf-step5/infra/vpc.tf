#####################################
# VPC 및 관련 리소스 구성
#####################################

# 1. VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${local.project}-vpc"
  }
}

# 2. subnet
## 2-1. public alb/nat(x) subnet   - alb, nat gateway(x)
resource "aws_subnet" "public" {
  # 반복 세팅 => cidr블록 n개 준비 -> multi az, tag 순서대로 세팅되게 구성
  for_each                = local.public_subnets
  availability_zone       = local.azs[each.key]
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  map_public_ip_on_launch = true # public
  tags = {
    Name = "${local.project}-public-${upper(each.key)}"
  }
}
## 2-2. private application subnet - web, internal alb, was
resource "aws_subnet" "app" {
  # 반복 세팅 => cidr블록 n개 준비 -> multi az, tag 순서대로 세팅되게 구성
  for_each          = local.app_subnets
  availability_zone = local.azs[each.key]
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  # map_public_ip_on_launch = false    # private(기본값)
  tags = {
    Name = "${local.project}-app-${upper(each.key)}"
  }
}
## 2-3. private db/rds subnet      - rds/db
resource "aws_subnet" "db" {
  # 반복 세팅 => cidr블록 n개 준비 -> multi az, tag 순서대로 세팅되게 구성
  for_each          = local.db_subnets
  availability_zone = local.azs[each.key]
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  # map_public_ip_on_launch = false    # private(기본값)
  tags = {
    Name = "${local.project}-db-${upper(each.key)}"
  }
}

# 3. public igw
resource "aws_internet_gateway" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.project}-igw"
  }
}
# 4. public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.public.id
  }
  tags = {
    Name = "${local.project}-public-rt"
  }
}
# 5. public route table association
resource "aws_route_table_association" "public" {
  # 퍼블릭 서브넷이 az 지원으로 2개로 변경되었음 -> 대응
  for_each       = aws_subnet.public # 동적으로 2개 생성
  subnet_id      = each.value.id     # 서브넷은 각각(a, c)
  route_table_id = aws_route_table.public.id
}

# # 6. (x) eip
# resource "aws_eip" "nat" {
#   for_each = local.azs # a존, c존 각각 ip할당
#   domain   = "vpc"
#   tags = {
#     Name = "${local.project}-nat-eip-${upper(each.key)}"
#   }
# }
# # 7. (x) nat gateway 해당부분을 주석처리하면 dns으로 접속할 때 bad gateway발생
# app-private 상태인데 install을 하려면 nat gateway가 필요하기 때문
# resource "aws_nat_gateway" "nat" {
#   for_each      = local.azs # a존, c존 각각 nat할당
#   allocation_id = aws_eip.nat[each.key].id
#   subnet_id     = aws_subnet.public[each.key].id
#   depends_on = [
#     aws_internet_gateway.public
#   ]
#   tags = {
#     Name = "${local.project}-nat-gw-${upper(each.key)}"
#   }
# }
# # 8. private route table - nat (x), was는 ok
# resource "aws_route_table" "app" {
#   for_each = local.azs
#   vpc_id   = aws_vpc.main.id
#   # az별로 라우트테이블과 nat 연결
#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_nat_gateway.nat[each.key].id
#   }
#   tags = {
#     Name = "${local.project}-private-rt-${upper(each.key)}"
#   }
# }
# # 9. private route table association
# resource "aws_route_table_association" "private" {
#   for_each       = aws_subnet.app
#   subnet_id      = each.value.id
#   route_table_id = aws_route_table.app[each.key].id
# }

# 10. private route table - rds/db
#     RDS 인스턴스는 1개만 사용, 서브넷 2개 사용한다면
#     a존의 was와 c존의 was는 각각 rds에 접속 가능(쿼리 가능) 해야함
resource "aws_route_table" "db" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.project}-db-rt"
  }
}
# 11. private route table association
resource "aws_route_table_association" "db" {
  for_each       = aws_subnet.db
  subnet_id      = each.value.id
  route_table_id = aws_route_table.db.id
}