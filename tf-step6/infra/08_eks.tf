# ───────────────────────────
# EKS Auto Mode 클러스터 생성 선언
# ───────────────────────────
resource "aws_eks_cluster" "main" {
  # 구성옵션 (자동 관리 옵션 세팅, 직접 세팅 x)
  bootstrap_self_managed_addons = false

  # eks 클러스터 이름
  name = local.cluster_name

  # 버전 (kubectl 1.37, kubernetes 버전 1.37)
  # 하위버전 기재 -> 이슈 -> 1.37
  version = var.kubernetes_version

  # 클러스터 iam role
  role_arn = aws_iam_role.eks_cluster.arn

  # EKS 접근 권한 관리 방식
  access_config {
    # kubectl -> rest API => 전송
    authentication_mode = "API"
    # 테라폼으로 클러스터를 생성한 IAM 사용자/[v]Role에 최초 클러스터 관리자 권한 부여
    bootstrap_cluster_creator_admin_permissions = true
  }
}