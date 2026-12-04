################################################
# web ec2 -> ASG에 의해 초기구성/ec2 증가 시 사용
################################################
resource "aws_launch_template" "web" {
  name_prefix            = "${local.project}-web-"      # 고정이름-해시값 (수시로 증감을 해도 충돌 x)
  image_id               = data.aws_ami.amazon_linux.id # AMI 리소스 조회하여 적용
  instance_type          = var.instance_type            # 인스턴스 유형
  vpc_security_group_ids = [aws_security_group.web.id]  # 보안그룹

  # ec2 인스턴스에 접속하는 방식 SSM접속 지정 (pem x) -> iam.tf
  iam_instance_profile {
    # 커스텀 구성한 role 부여 => ec2권한, ssm권한을 가진 role
    name = aws_iam_instance_profile.ec2_ssm.name
  }
  # 서버 구성 후 초기 작업 -> 쉘스크립트를 구성 배치 (임의편성, cicd가 없어서 배치)
  # 쉘스크립트를 읽어서 base64encode 처리 -> user_data 세팅 -> ec2 구성되면 -> 자동 실행 처리
  user_data = base64encode(templatefile("${path.module}/userdata-web.sh.tftpl",
    # 테라폼에 의해 인프라가 구성될 때 internal_alb의 dns값을 알게 됨 -> 동적 배치하여 전달해야함
    { internal_alb_dns = aws_lb.internal.dns_name })
  )
  # 태그
  tag_specifications {
    resource_type = "instance"
    # 기존 태그 + 커스텀 내용 병합하여 태그로 재구성
    tags = merge(local.common_tags, {
      Name = "${local.project}-WEB"
      Tier = "web"
    })
  }
  # 라이프사이클 -> 삭제전 생성 -> ec2 숫자 유지 시 유용하게 활용
  lifecycle {
    create_before_destroy = true
  }
}

################################################
# was ec2 -> ASG에 의해 초기구성/ec2 증가 시 사용
################################################
resource "aws_launch_template" "was" {
  name_prefix            = "${local.project}-was-"
  image_id               = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.was.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_ssm.name
  }
  user_data = base64encode(templatefile("${path.module}/userdata-was.sh.tftpl",
    {
      # rds 서비스 통해서 동적으로 생성된 db의 정보 전달
      db_host = aws_db_instance.mysql.address
      db_port = aws_db_instance.mysql.port
      db_name = var.db_name
      db_user = var.db_username
    }
  ))
  tag_specifications {
    resource_type = "instance"
    tags = merge(local.common_tags, {
      Name = "${local.project}-WAS"
      Tier = "was"
    })
  }
  lifecycle {
    create_before_destroy = true
  }
}