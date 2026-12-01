# 1. locals : 반복적인 부분 정의
locals {
  security_groups = {
    web = {
        ingress = {
            ssh = {
                port = 22,
                cidr = ["0.0.0.0/0"]
            }
            http = {
                port = 80,
                cidr = ["0.0.0.0/0"]
            }
        }
    }
    was = {
        # 관리 : web => was
        ingress = {
            ssh = {
                port = 22,
                cidr = ["0.0.0.0/0"]
            }
            # web -> was 진입 -> 방식 변경
            # tcp = {
            #     port = 8000,
            #     cidr = ["0.0.0.0/0"]
            # }
        }
    }
    db = {
        ingress = {
            # 관리 : web => db
            ssh = {
                port = 22,
                cidr = ["0.0.0.0/0"]
            }
            # was -> db 진입 -> 방식 변경
            # tcp = {
            #     port = 3306,
            #     cidr = ["0.0.0.0/0"]
            # }
        }
    }
  }
}
# 2. sg 구성

# 3. Web -> Was Role 선언

# 4. Web -> db Role 선언