data "aws_vpc" "default" {
  default = true
}
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}
resource "aws_security_group" "ai-cp2-08-sg" {
  name        = "ai-cp2-08-sg"
  description = "ai-cp2-08 security group"
  vpc_id      = data.aws_vpc.default.id
  ingress {
    protocol    = "tcp"
    from_port   = 22
    to_port     = 22
    cidr_blocks = ["0.0.0.0/0"]
    #description = "SSH"
  }
  ingress {
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = ["0.0.0.0/0"]
    #description = "HTTP"
  }
  ingress {
    protocol    = "tcp"
    from_port   = 443
    to_port     = 443
    cidr_blocks = ["0.0.0.0/0"]
    #description = "HTTPS"
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
resource "aws_instance" "ai-cp2-08-ec2" {
  tags = {
    # 리소스별 고유한 이름 부여
    Name = "ai-cp2-08-ec2-${count.index+1}"
  }
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = var.key_name
  subnet_id     = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [
    aws_security_group.ai-cp2-08-sg.id
  ]
  # 동일 스펙의 ec2를 n개 구성하고 싶다면 count = n
  count = 2
}
# 서울 리전의 쿼터 수 고려하여 배제
# resource "aws_eip" "ai-cp2-08-eip" {
#   instance = aws_instance.ai-cp2-08-ec2.id
#   domain   = "vpc"
# }