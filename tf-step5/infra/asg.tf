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
}

# resource "aws_autoscaling_group" "was" {
#   name = "${local.project}-was-asg"
# }

# # 2. 증감 조건 -> CPU 측정등 각각 생성
# resource "aws_autoscaling_policy" "web_cpu" {

# }

# resource "aws_autoscaling_policy" "was_cpu" {

# }