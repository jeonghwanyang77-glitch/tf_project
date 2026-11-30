# 개요
- 테라폼 연습 -> IaC 실습

# 정의
- `Terraform은 HCL(HashiCorp Configuration Language)을 기반으로 인프라 코드를 정의하고 관리하는 선언헌 IaC 도구`
- 선언적 구성 언어

# 구성
- terraform : IaC 도구, 인프라 생성, 변경, 삭제, ... 관리
- HCL       : 인프라 구성을 코드로 표현
- Provider  : aws, azure, gcp등 API 호출
- *.tf      : HXL 기반 설정 저장하는 단위
- *.tfvars  : 변수를 외부에서 관리하는 파일
- *.tfstate : 인프라 생성 후 각종 설정 값, 해쉬 값 등 저장하는 파일