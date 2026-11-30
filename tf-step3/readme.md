# 목표 시스템
- VPC 구성 / 서브넷 구성 / 게이트웨이 구성 등 -> 네트워크 구성
```
                  Internet
                      │
              Internet Gateway
                      │
               ┌──────────────┐
               │     VPC      │
               │10.0.0.0/16   │
               └──────────────┘
                 │          │
        ┌────────┘          └────────┐
        │                            │
 Public Subnet                 Private Subnet
10.0.1.0/24                   10.0.2.0/24
        │                            │
      EC2(Web)                   EC2(DB, WAS)
        │                            │
    Public IP                    Private IP
```