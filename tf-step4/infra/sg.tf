# 목표 : ec2 3개, sg도 3개 구성되어야 함
# 1. locals : 반복적인 부분 정의
locals {
  security_groups = {
    web = {
      ingress = {
        ssh = {
          port = 22,
          cidr = ["0.0.0.0/0"]
        }
        http = {
          port = 80,
          cidr = ["0.0.0.0/0"]
        }
      }
    }
    was = {
      # 관리 : web => was
      ingress = {
        ssh = {
          port = 22,
          cidr = ["0.0.0.0/0"]
        }
        # web -> was 진입 -> 방식 변경
        # tcp = {
        #     port = 8000,
        #     cidr = ["0.0.0.0/0"]
        # }
      }
    }
    db = {
      ingress = {
        # 관리 : web => db
        ssh = {
          port = 22,
          cidr = ["0.0.0.0/0"]
        }
        # was -> db 진입 -> 방식 변경
        # tcp = {
        #     port = 3306,
        #     cidr = ["0.0.0.0/0"]
        # }
      }
    }
  }
}
# 2. sg 구성 -> 반복 적용
resource "aws_security_group" "sg" {
  # 반복 데이터 설정
  for_each = local.security_groups
  # 3개 생성 => 이름이 각각 부여, 누가 만들지. 그룹으로 묶어서 관리는 형태
  # 접두사 (공통이름)-키|해시등등 관리 ec) ai-cp2-08-web-sg-해시값, ...
  name_prefix = "${var.my_id}-${each.key}-sg-"
  description = "${upper(each.key)} Security Group"

  # vpc 지정
  vpc_id = aws_vpc.ai-cp2-08-vpc.id
  # 동적으로 세팅 => ingress
  dynamic "ingress" {
    for_each = each.value.ingress
    content {
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = "tcp" # 고정값
      cidr_blocks = ingress.value.cidr
    }

  }
  # 아웃바운드
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}
# 3. Web -> Was Role 선언, 포트 8000 오픈, 엑세스 가능하도록 규정
#    특정 보안그룹에 해당 처리가 가능토록 fule 적용
resource "aws_security_group_rule" "web-to-was" {
  type      = "ingress"
  from_port = 8000
  to_port   = 8000
  protocol  = "tcp"
  # 소스 보안그룹
  source_security_group_id = aws_security_group.sg["web"].id
  # 타겟 보안그룹
  security_group_id = aws_security_group.sg["was"].id
}
# 4. Was -> db Role 선언, 포트 3306 오픈, 엑세스 가능하도록 규정
#    특정 보안그룹에 해당 처리가 가능토록 fule 적용
resource "aws_security_group_rule" "was-to-db" {
  type      = "ingress"
  from_port = 3306
  to_port   = 3306
  protocol  = "tcp"
  # 소스 보안그룹
  source_security_group_id = aws_security_group.sg["was"].id
  # 타겟 보안그룹
  security_group_id = aws_security_group.sg["db"].id
}