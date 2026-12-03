###########################################
# public ALB : internet <-> ALB <-> WEB ASG
###########################################

# 1. LB 생성
resource "aws_lb" "public" {
  load_balancer_type = "application"
  name               = "${local.project}-public-alb"
  internal           = false # 인터넷 경계, 인터넷과 경계 트래픽
  # 보안 그룹
  security_groups = [aws_security_group.public_alb.id]
  # 관련 서브넷 -> 서브넷의 id는 리소스가 생성된 후 확인 가능하므로, 하드코딩 불가함
  # 반복문을 이용하여 표기 -> 전체는 []로 감싸서 자료구조 맞춤
  subnets = [for subnet in aws_subnet.public : subnet.id]
  tags = {
    Name = "${loca.project}-public-ALB"
  }
}

# 2. LB가 주기적으로 대상 WEB EC2의 상태를 체크하는 설정
resource "aws_lb_target_group" "web" {
  # 기본 정보
  name        = "${local.project}-web-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = aws_vpc.main.id

  # 주기적 점검 내용

  # 태그
  tags = {
    Name = "${local.project}-web-TG"
  }
}

# 3. 80요청 -> 전달, 리스너 구성
resource "aws_lb_listener" "public_http" {

}


#####################################################
# internal ALB : WEB ASG <-> internal ALB <-> WAS ASG
#####################################################

# 4. LB 생성
resource "aws_lb" "internal" {
  load_balancer_type = "application"
  name               = "${local.project}-internal-alb"
  internal           = true # 내부용
  # 보안 그룹
  security_groups = [aws_security_group.internal_alb.id]
  # 관련 서브넷 -> 서브넷의 id는 리소스가 생성된 후 확인 가능하므로, 하드코딩 불가함
  # 반복문을 이용하여 표기 -> 전체는 []로 감싸서 자료구조 맞춤
  subnets = [for subnet in aws_subnet.app : subnet.id]
  tags = {
    Name = "${loca.project}-internal-ALB"
  }
}

# 5. LB가 주기적으로 대상 WAS EC2의 상태를 체크하는 설정
resource "aws_lb_target_group" "was" {

}

# 6. 8000요청 -> 전달, 리스너 구성
resource "aws_lb_listener" "internal_http" {

}