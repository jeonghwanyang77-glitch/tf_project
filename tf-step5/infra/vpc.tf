#####################################
# VPC 및 관련 리소스 구성
#####################################

# 1. VPC

# 2. subnet
## 2-1. public alb/nat(x) subnet   - alb, nat gateway(x)
## 2-2. private application subnet - web, internal alb, was
## 2-3. private db/rds subnet      - rds/db

# 3. public igw

# 4. public route table

# 5. public route table association

# 6. (x) eip
# 7. (x) nat gateway
# 8. private route table - nat (x), was는 ok
# 9. private route table association

# 10. private route table - rds/db
# 11. private route table association