# 목표시스템
```
                    Internet
                        │
                Internet Gateway
                        │
                Public Route Table
                        │
      ┌─────────────────┴─────────────────┐
      │                                   │
 Public Subnet (10.0.1.0/24)        Private Subnet (10.0.2.0/24) 
      │                                   │
      │                                   │
 ┌────────────┐                    ┌────────────┐
 │ Web EC2    │                    │ WAS EC2    │
 │ nginx      │     -(SSH)->       │ FastAPI    │
 └────────────┘                    └────────────┘
                                          │
                                    ┌────────────┐
                                    │ DB EC2     │
                                    │ mysql      │
                                    └────────────┘
```