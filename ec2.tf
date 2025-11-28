resource "aws_security_group" "app_sg" {
  name        = "app-sg"
  description = "Allow HTTP inbound traffic from ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "app-sg"
  }
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_launch_template" "app" {
  name_prefix   = "app-launch-template"
  image_id      = data.aws_ami.amazon_linux_2.id
  instance_type = "t3.micro"

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.app_sg.id]
  }

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  user_data = base64encode(<<-EOF
              #!/bin/bash
              yum update -y
              curl -sL https://rpm.nodesource.com/setup_18.x | bash -
              yum install -y nodejs git

              # Create app directory
              mkdir -p /opt/app
              cd /opt/app

              # Create package.json
              cat <<EOT > package.json
              {
                "name": "simple-backend",
                "version": "1.0.0",
                "main": "server.js",
                "dependencies": {
                  "express": "^4.18.2",
                  "mysql2": "^3.6.0",
                  "aws-sdk": "^2.1450.0",
                  "dotenv": "^16.3.1"
                },
                "scripts": {
                  "start": "node server.js"
                }
              }
              EOT

              # Create server.js
              # In a real scenario, you'd git clone or s3 cp the code
              # For this demo, we inject the code directly or assume it's fetched
              
              npm install
              
              # Start app
              npm start &
              EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "app-instance"
    }
  }
}
