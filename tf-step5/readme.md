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

# 구성도
- 트래픽 이동 중심 표현 -> `ec 앞에 오토스케일링, 로드밸런서 배치된다, 멀티AZ`
```
Internet (외부망, 퍼블릭, 인터넷)
   │
  IGW    (인터넷 게이트웨이) -> 멀티 az 설정
   │
Public ALB (EIP, 도메인, 퍼블릿 서브넷)
   │
WEB Auto Scaling Group (ASG, 최소 2개 구성, 확장성 조건 명시, 최대 n개)
├─ WEB EC2 / AZ-a (가용영역-a -> 서브넷 a존)
└─ WEB EC2 / AZ-c (가용영역-c -> 서브넷 c존)
   │
Internal ALB (프라이빗 서브넷, web<->was, 로드밸런싱)
   │
WAS Auto Scaling Group
├─ WAS EC2 / AZ-a
└─ WAS EC2 / AZ-c
   │
RDS MySQL Multi-AZ (고가용성, db 용량이 부족 -> 자동증가 설정 -> AWS RDS 자동 처리, 활성화 하면 적용)
├─ Primary
└─ Standby
```

- 네트워크 중심 구조 -> `멀티 AZ 고려 설계`
```
vpc : 10.0.0.0/16
ap-northeast-2a               ap-northeast-2c
───────────────────────────────────────────────
Public-A                       Public-C
   (10.0.1.0/24)                  (10.0.2.0/24)
├─ Public ALB                  ├─ Public ALB
└─ (-)NAT Gateway-A            └─ (-)NAT Gateway-C

App-Private-A                  App-Private-C
   (10.0.11.0/24)                 (10.0.12.0/24)
├─ WEB ASG                     ├─ WEB ASG
├─ Internal ALB                ├─ Internal ALB
└─ WAS ASG                     └─ WAS ASG

DB-Private-A                   DB-Private-C
   (10.0.21.0/24)                 (10.0.22.0/24)
           └─ RDS Primary/Standby....ㅣ
```

# 인프라 코드 : [v]:완료, [*]:작성중
```
/tf-step5
L infra
    L [v]version.tf    : 복사, tf 버전(tf-step4)
    L [v]provider.tf   : 복사, aws 리전(tf-step4)
    L [v]variables.tf  : 복사 후 수정, 변수 정의(tf-step4)
    L [v]locals.tf     : 신규, 반복 값 세팅

    L [v]vpc.tf        : vpc, subnet, igw, route table/az, nat gateway(포함되지만 이번 step에선 사용하지 않음), alb 연결, rds 연결
    L [v]sg.tf                  : 보안그룹, alb, web, interal alb, was, db
    L [v]alb.tf                 : 로드밸런서 신규
    L [*]asg.tf                 : 오토 스케일링 그룹 신규 -> 장애 발생 시 대응 시나리오 반영 -> 조건 부여
    L [v]launch_template.tf     : ec2 구성
    L [v]data.tf                : 데이터 조회 전용
    L [v]iam.tf                 : 권한, 역할, 정책, 프로필 등 구성 용도

    L [v]userdata-web.sh.tftpl  : web용 ec2에 인스턴스 생성 후 즉시 실행될 쉘스크립트 (ci/cd 없어서 대체한 것)
    L [v]userdata-was.sh.tftpl  : was용 ec2에 인스턴스 생성 후 즉시 실행될 쉘스크립트 (ci/cd 없어서 대체한 것)
    L [v]rds.tf                 : mysql 생성


    L [*]outputs.tf        : 생성 값, 변수등 출력
```

# 실행
```
terraform -chdir=./tf-step5/infra init
terraform -chdir=./tf-step5/infra fmt
terraform -chdir=./tf-step5/infra validate
terraform -chdir=./tf-step5/infra plan
```

# 인프라 구성 관계도
- terraform graph => 이미지로 저장(png|svg) => 관계도 시각화
```
# graphviz 설치(cmd)
winget install --id Graphviz.Graphviz -e

# 설치 확인
dot -V
```