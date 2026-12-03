###############################################
# 인프라 구성 후 생성되는 동적 값, 변수 값등 출력
###############################################
output "common_tags" {
  value       = local.common_tags
  description = "모든 리소스에 삽입되는 공용 태그"
}

output "azs" {
  value       = local.azs
  description = "멀티 az 사용 값"
}











# # 각종 정보 출력 용도. 통상적으로 인프라 구성 후 결과물 값을 출력하는 용도로 활용
# # 1. vpc 정보 출력
# output "default_vpc_id" {
#   description = "서울 리전의 기본 vpc의 id"
#   value       = aws_vpc.ai-cp2-08-vpc.id
# }

# # 2. 서브넷 정보 출력
# output "default_subnet_ids" {
#   description = "서울 리전의 기본 vpc의 속한 서브넷들의 id 리스트"
#   value       = aws_subnet.public.id
# }

# # 3. AMI 아이디 출력
# output "aws_ami_amazon_linux_id" {
#   description = "아마존 리눅스 ami id"
#   value       = data.aws_ami.amazon_linux.id
# }

# #4. eip 출력
# output "public_ip" {
#   value = aws_eip.ai-cp2-08-eip.public_ip
# }

# # 5. ec2 인스턴스 id 출력
# output "ec2_instance_id" {
#   value = aws_instance.ai-cp2-08-ec2.id
# }

# # 모든 정보 조회
# # output "workspace_ec2_id" {
# #   value = aws_instance.web
# # }