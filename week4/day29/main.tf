provider "aws" {
  region = "us-east-1"
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_vpc" "PathnexVPC" {
  cidr_block = "10.10.0.0/16"

  tags = {
    Name = "Pathnex-VPC"
  }
}

resource "aws_subnet" "PathnexSubnet" {
  vpc_id                  = aws_vpc.PathnexVPC.id
  cidr_block              = "10.10.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "Pathnex-Subnet"
  }
}

resource "aws_security_group" "PathnexSG" {
  name   = "pathnex-sg"
  vpc_id = aws_vpc.PathnexVPC.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Pathnex-SG"
  }
}

resource "aws_key_pair" "PathnexKey" {
  key_name   = "PathnexKey"
  public_key = file("~/.ssh/id_rsa.pub")
}

resource "aws_instance" "PathnexEC2" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "c5.xlarge"
  subnet_id                   = aws_subnet.PathnexSubnet.id
  vpc_security_group_ids      = [aws_security_group.PathnexSG.id]
  key_name                    = aws_key_pair.PathnexKey.key_name
  associate_public_ip_address = true

  tags = {
    Name = "Pathnex-EC2"
  }
}

resource "aws_ebs_volume" "PathnexVolume" {
  availability_zone = aws_instance.PathnexEC2.availability_zone
  size              = 20

  tags = {
    Name = "Pathnex-Volume"
  }
}

resource "aws_volume_attachment" "PathnexAttach" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.PathnexVolume.id
  instance_id = aws_instance.PathnexEC2.id
}

output "pathnex_ip" {
  value = aws_instance.PathnexEC2.public_ip
}
