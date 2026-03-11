# Security Group
resource "aws_security_group" "flask_sg" {
  name        = "flask-sg"
  description = "Allow HTTP and SSH"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # SSH from anywhere (not secure for production)
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Flask HTTP
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "flask_instance" {
  ami                    = var.ami
  instance_type          = var.instance_type
  key_name               = "terraform-key-pair" # Create an EC2 keypair in AWS console
  security_groups        = [aws_security_group.flask_sg.name]
  user_data              = file("user-data.sh")

  tags = {
    Name = "TerraformFlaskApp"
  }
}