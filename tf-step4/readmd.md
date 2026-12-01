# 목표시스템
```
VPC CIDR (10.0.0.0/16), 멀티 AZ (X)

Internet
   ^
   |
[IGW]
   ^
   |
[Route Table]
   ^
   |
+----------------------------- VPC (10.0.0.0/16) -----------------------------+
|                                                                              |
|  Public Subnet (10.0.1.0/24)    -(SSH)->      Private Subnet (10.0.2.0/24)   |
|  ---------------------------                 ------------------------------  |
|  [ Web ]                                      [ WAS / DB ]                   |
|  [ NAT Gateway + EIP ]                               |                       |
|       |                                              |                       |
|       +-------------------- outbound only <----------+                       |
|                                                                              |
+------------------------------------------------------------------------------+

# 리소스 구성
```

# 리소스 구성
```
AWS
L VPC
    L Internet Gateway
        L public Route Table
            L public subnet
                L EC2 (web) - SG (22, 80, 443) - EIP
    --------------------------------------------------
    L Nat Gateway
        L private Route Table
            L private subnet
                L EC2 (was) - SG (22, 8000)
                L EC2 (db)  - SG (22, 3306) or RDS
```

# 구성상 특징
- 반복
    - locals, for_each, dynamic 활용
- SG
    - 반복
        - SG (22, 80, 443)
        - SG (22, 8000)
        - SG (22, 3306)
- EC2
    - 반복
        - 인스턴스 유형 상이 예측, 소속 서브넷, SG가 상이함

# 인프라 구성 파일
```
/
L infra
    L version.tf
    L provider.tf
    L variables.tf
    L vpc.tf        : 네트워크 (vpc, subnet, igw, nat, routetable alloc, ...)
    L sg.tf         : 보안그룹 (sg)
    L ec2.tf        : ec2      (ec2, ami, eip)
    L outputs.tf    : 전부 주석 처리 후 진행 -> 추후 수정
```

# 구동
```
terraform -chdir=./tf-step4/infra init
terraform -chdir=./tf-step4/infra fmt
terraform -chdir=./tf-step4/infra validate
terraform -chdir=./tf-step4/infra plan
```