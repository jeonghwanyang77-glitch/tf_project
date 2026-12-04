# 목표
- v1 버전을 기반으로 쿠버네티스 도입 -> 리팩토링 진행(구조 전면 조정)
- 쿠버네티스
    - 구성
        - 디테일하게 직접 전체 구성
            - 온프레미스, 클라우드 내 커스텀 구성
        - [v] auto mode(관리파트)를 기반 + 데이터파트 직접 구성
            - EKS, ECR을 활용 + IaC 적용 구성

# 쿠버네티스
- 컨테이너를 여러 서버에 배치, 장애 발생 시 복구, 트래픽에 따라 컨테이너 확장/감소하는 시스템
- 수많은 컨테이너화된 애플리케이션의 배포, 확장, 관리를 자동화하는 오픈소스 기반화 `컨테이너 오케이스트레이션 표준 플랫폼`
- 클러스터 단위로 작동
    - aws eks에서 쿠버네티스 1개 생성 -> 클러스터 하나 생성
        - 구성
            - 컨트롤 플레인 (마스터 노드) > 전체클러스터의 두뇌 역활 > auto mode 사용 시 자동구성
            - 데이터 플레인 (워커   노드) > 실체 컨테이너 어플리케이션 구동/실제 일을 하는 역활 > auto mode 사용 시 집중적 커스텀 영역

# 쿠버네티스 구조
- 쿠버네티스 중심 기반 구성
![쿠버네티스 중심 기반 구성](./쿠버네티스구조_2.png)

- AWS EKS 중심 기반 구성
![AWS EKS 중심 기반 구성](./쿠버네티스구조_1.png)

# 트레픽 흐름도
```
                         Internet
                            │
                            ▼
                 AWS Application Load Balancer
                            │
                      Kubernetes Ingress
                            │
                            ▼
                    WEB Service(ClusterIP)
                            │
                ┌───────────┴───────────┐
                ▼                       ▼
          WEB Pod 1                 WEB Pod 2
        Nginx Container           Nginx Container
                │
                └───────────┬───────────┘
                            │
                            ▼
                    WAS Service(ClusterIP)
                            │
                ┌───────────┴───────────┐
                ▼                       ▼
          WAS Pod 1                 WAS Pod 2
        FastAPI Container         FastAPI Container
                │                       │
                └───────────┬───────────┘
                            │
                            ▼
                     Amazon RDS MySQL
                      Multi-AZ 구성
```

# 개별 요소 역활
- Control Plane : 마스터 노드
- Data Plane : 워커 노드(Worker Node)

| Kubernetes      | AWS에서 실제 반영되는 대상          | 역할                   |
| --------------- | ------------------------- | -------------------- |
| 두뇌 - Control Plane  |  |  |
| Control Plane   | EKS 관리 영역                 | API, 스케줄링, 상태 관리     |
|    | API Server    | kubectl(CLI 명령어)·YAML(구성플랜) 요청(명령) 접수  |
|    | Scheduler     | Pod가 실행될 Node 결정 - 요청에 대한 처리 누가 할지 (노드 선택)  |
|    | Controller    | 원하는 상태와 실제 상태 비교 - 차이가 있으면 반영  |
|    | etcd          | 클러스터 선언·상태 저장  |
| Auto Mode       | EKS 관리 기능                 | Node 생성·축소와 네트워크 자동화, 컨트롤 플레인 역활 담당 |
| 클러스터 - Data Plane |  |  |
| Cluster         | Amazon EKS                | Kubernetes 전체 환경, 1개 클러스터 내에서 namespace로 쿠버네티스 프로젝트당 리소스 논리적 격기      |
|             | Ingress         | 외부 라우팅 규칙, Application Load Balancer         |
|             | Deployment         | Pod 개수·버전·복구 관리         |
|             | HPA · PDB         | 확장과 최소유지등 가용성 정책 <br>Kubernetes + Metrics, <br>Pod 수 자동 증가·감소 처리          |
|             | ConfigMap · Secret         | 설정과 민감정보 주입 <br> Kubernetes Secret, DB 계정 및 암호 전달         |
| Node            | Auto Mode 관리형 컴퓨팅         | Pod가 실행되는 물리적 서버, EKS에서는 EC2, AZ-a~d 까지 가용영역에 n개 배치됨         |
| Pod             | Node 내부 컨테이너              | Pod 안에는 통상 1개(필요시 n개) 컨테이너, <br/>Nginx, FastAPI 실행,<br/>Web Pod(내부에 nginx 컨테이너)    |
| Service         | Kubernetes 내부 네트워크        | 변경되는 WEB Pod를 하나의 고정 주소로 묶음 <br/>Pod 간 고정 접속 주소, WEB Service, WAS Service       |
| VPC 네트워크        | VPC/Subnet/ENI            | Node와 Pod 통신         |
| 기타 구성 | |  |
| Container Image | Amazon ECR                | WEB/WAS 이미지 저장       |
| Database        | Amazon RDS                | MySQL 데이터 저장         |

# 구조
```
/tf-step6
L apps                      : 컨테이너를 구성하는 이미지 작성용
    L web                   : nginx
        L Dockerfile
        L index.html
        L nginx.conf
    L was                   : fastapi 관련
        L Dockerfile
        L app.py
        L requirements.txt
L infra                     : 인프라 구성
    L 01_versions.tf        : 버전
    L 02_variables.tf       : 변수(필요 시 외부 입력처리)
    L 03_locals.tf          : 반복, 상수, 공용
    L 04_providers.tf       : aws, 리전, 공용태그
    L 05_vpc.tf             : vpc, subnet, igw. nat(x), route table
    L 06_iam.tf             : eks cluster role, auto mode role 구성
    L 07_logging.tf         : eks 컨트롤 plane -> 발생 로그 -> cloud watch
    L 08_eks.tf             : 쿠버네티스 구성, Auto mode 기반
    L 09_security.tf        : 보안그룹
    L 10_ecr.tf             : web/was 이미지 저장소, 관리 정책 => ci/cd 연계
    L 11_rds.tf             : mysql, secret manager
    L 12_output.tf          : 접속 정보, 기타 정보 출력 -> 스크립트파일이 사용
    L terraform.tfvars
L k8s                       : 쿠버네티스 구성
    L app.yaml.tpl            : 인프라 구성 후 참조할 리소스를 전달하기 위한 용도
    (탬플릿) -> yaml에 전달되어 구성 완료됨
L 스크립트파일(bat|sh)       : 인프라 구성, 이미지 구성 등 연계 작업용, 리소스 접속 정보 등, 시작 ~> 끝까지 전체 구성 담당
    L apply-all.bat
    L apply-all.sh
    L destroy-all.bat
    L destroy-all.sh
```