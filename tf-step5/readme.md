# 목표 시스템
## v1
- infrastructure engineering : 운영 가능한 인프라 구축
```
# 키워드 중심
terraform -> production aws -> 3-tier -> multi az(멀티존) -> ALB(어플리케이션 로드밸런서) -> ASG(오토스케일링그룹) -> RDS

# 접속
SSM System Manager 적용 -> ec2 접속 -> pem 배제 (보안 강화)
```

## v2
- platform engineering : 컨테이너 플랫폼 구축 -> 쿠버네티스 기반으로 전체 재구성
```
terraform -> EKS -> 'Container' -> deployment -> service -> ingress
```

## v3
- Devops : CI/CD
- GitOps 구성
```
Github -> Githb Action : CI / ArgoCD : CD -> ECR/EKS 관여
```

## v4
- Obserability : 운영 및 모니터링
```
프로메테우스, 그라파나 => 매트릭 구성 => 알림(슬렉 연결 등) -> 관제
```