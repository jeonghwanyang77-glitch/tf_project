# 1. locals 반복 내용 구성 (서브넷, sg), 인스턴스 유형은 고정(반복 x)
#    반복인데 데이터가 다름
locals {
  servers = {
    web = {
        subnet = aws_subnet.public.id
        sg     = aws_security_group.sg["web"].id
    }
    was = {
        subnet = aws_subnet.private.id
        sg     = aws_security_group.sg["was"].id
    }
    db  = {
        subnet = aws_subnet.private.id
        sg     = aws_security_group.sg["db"].id
    }
  }
}
# 2. ami 조회
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
# 3. 인스턴스 생성 -> 반복
resource "aws_instance" "server" {
  for_each      = local.servers # 3개 반복
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  subnet_id     = each.value.subnet # 각각 서브넷
  key_name      = var.key_name
  vpc_security_group_ids = [ # 각각 보안그룹
    each.value.sg
  ]
  tags = {
    Name = "${var.my_id}-ec2"
  }
  # ami 별로 이미 세팅된 것들도 존재함(ubuntu등, ..)
  user_data = <<-EOF
    #!/bin/bash
    dnf install -y ec2-instance-connect
  EOF
}
# 4. EIP (생략가능, 쿼터 고려)