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
- Obserability : 운영 및 모니터링, 대시보드
```
프로메테우스, 그라파나 => 매트릭 구성 => 알림(슬렉 연결 등) -> 관제
```

# infrastructure engineering
- 운영 가능한 인프라 구축
- 특징
    - 테라폼으로 운영 가능한 인프라 전체 구축
    - 고가용성
        - web1이 장애 발생/부하 높게 걸리면 (CPU 50% 초과) -> `ALB`가 web2로 트래픽 우회
        - 트래픽 분산 > 장애 대응 전략
    - 확장성
        - 접속 증가/감소 -> 직접 ec2 개수 증감 (휴먼에러, 시간소요 등등 문제존재) ->  자동 관리 구성(목표)
        - `ASG(Auto Scaling Group)` == 쿠버네티스 replica 개념 처리
    - 불변 인프라
        - ec2 구성 => 런치 템플릿 구성 => 신규 생성 시 자동 설치 => 자동화 구성
        - 내용 변경되었다 => 런치 템플릿 반응 => ec2 순차적 교체 => 무중단 구성 == 쿠버네티스 컨테이너 교체
    - 로드 밸런싱
        - 고가용성 목표 달성
        - 구성
            ```
            client -> web
            client -> alb(eip 연결) -> web1 or web2 : v1버전
            --------------------------------------------------------------
            ingress -> service -> pod               : v2버전 (쿠버네티스)
            ```
    - 데이터베이스
        - aws 전용 rbs 서비스 사용 -> 생성 시 대략 10분 전후로 소요됨
            - 한번 만들면 재사용으로 활용
    - 향후 쿠버네티스로 대체되는 구조 고려