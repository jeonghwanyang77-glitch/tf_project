############################################################################################################
# web/was 대상으로 ec2의 개수를 최소 2대 ~ 최대 4대까지 스케일링 관리하도록 구성
# 증감 기준 : CPU 측정(트래픽에 나름 비례한다는 설정) -> 50% 기준 설정(임의) -> EC2 증감 -> Scaling -> 자동처리
############################################################################################################

# 1. 증감 대상 web, was asg 각각 생성
resource "aws_autoscaling_group" "web" {
  name = "${local.project}-web-asg"
  # 평시(장애 발생 시) 2대, 트래픽 몰릴 때는 최대 4대 배치
  min_size = 2
  max_size = 4
  # 기본 디자인 -> 2개의 가용영역이므로 최소 2개를 배치 적절함
  desired_capacity = var.web_desired_capacity

  # n개의 ec2는 서브넷의 가용영역별로 구성
  vpc_zone_identifier = [for subnet in aws_subnet.app : subnet.id]
  # 로드밸런서 타겟 그룹 배치
  target_group_arns = [aws_lb_target_group.web.arn]
  # 해시 체크 타입 => ELB 지정
  health_check_type = "ELB" # 탄력적 부하 분산 서비스
  # ec2 서버 구성된 후 서비스를 즉시 안될 수 있음 -> 헬스 체크는 실패할 수 있음
  # -> 최초 구정/업데이트 등 이슈 -> 특정 시간까지 정상 간수
  health_check_grace_period = 180 # 설정 값

  # asg에서 ec2 구성 -> 런치 템플릿 활용 -> 필요시 찍어내듯이 구성
  launch_template {
    # 템플릿 참조 구성
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  # ec2가 내용이 변경되거나, 버전이 변경되는 등 -> 실제 이슈가 발생한다면
  instance_refresh {
    # 이슈가 발생 -> 순차적 처리 -> (1개 생성 -> 1개 삭제)
    strategy = "Rolling"

    # 순차 교체 세부 조건
    preferences {
      # 최고 50% 성능 유지(기준 제시)
      min_healthy_percentage = 50 # 설정 값
    }
  }

  # 태그
  dynamic "tag" {
    # 반복 내용이 추가된 (key-value 세트가 기존 3개에서 +2개 추가됨)
    # Map의 요소만큼 반복하라, merge()를 통해서 요소의 수가 3 => 5로 중가
    # 일반 리소스에서 for_each 사용 시 => 변수명은 each로 고정됨 => dynamic "tag"로 사용 => 변수명은 tag가 됌
    # dynamic에서 for_each 사용 시 블록 이름은 기존 변수명으로 사용됨
    for_each = merge(local.common_tags, {
      Name = "${local.project}-ASG-WEB"
      Tier = "web"
    })
    # 반복 생성한 블록의 내부 내용 기술
    content {
      # 현재 반복중인 Map key, value
      key   = tag.key
      value = tag.value
      # ASG가 생성하는 ec2에도 해당 태그로 적용할지 경정 요소
      propagate_at_launch = true
    }
  }
}

resource "aws_autoscaling_group" "was" {
  name             = "${local.project}-was-asg"
  min_size         = 2
  max_size         = 4
  desired_capacity = var.was_desired_capacity

  vpc_zone_identifier       = [for subnet in aws_subnet.app : subnet.id]
  target_group_arns         = [aws_lb_target_group.was.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 240 # 백엔드 실체 -> 로드 속도가 소요될 가능성이 큼, 보수적으로 더 크게 잡음

  launch_template {
    id      = aws_launch_template.was.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
    }
  }

  dynamic "tag" {
    for_each = merge(local.common_tags, {
      Name = "${local.project}-ASG-WAS"
      Tier = "was"
    })
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}

# # 2. 증감 조건 -> CPU 측정등 각각 생성
resource "aws_autoscaling_policy" "web_cpu" {
  name = "${local.project}-web-cpu-50"
  # 정책을 생성하여서 특정 ASG에 연결
  autoscaling_group_name = aws_autoscaling_group.web.name
  # 정책타입 : 목표 추적 방식 스케일링 처리
  policy_type = "TargetTrackingScaling"
  # 설정 목표, 판단의 기준 명시
  target_tracking_configuration {
    # 평가기준
    predefined_metric_specification {
      # AWS ASG가 판단하는 지표 => CPU 사용량의 평균 값
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    # EC2 2대 => 각각 사용량이 60%, 45% => 평균 => 50% 초과 => 경보, 로그 검토 => 증가시킴(빠르게)
    # EC2 4대 => 각각 사용량이 20% => 평균 20% => 50% 이하 => 경보, 로그 검토 => 감소시킴(보수적)
    target_value = 50
  }
}

resource "aws_autoscaling_policy" "was_cpu" {
  name                   = "${local.project}-was-cpu-50"
  autoscaling_group_name = aws_autoscaling_group.was.name
  policy_type            = "TargetTrackingScaling"
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50
  }
}