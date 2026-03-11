#!/bin/bash
# Update & install packages
yum update -y
yum install -y python3 git nginx

# Install Flask
pip3 install flask

# Create project directory
mkdir -p /home/ec2-user/flask_app
cd /home/ec2-user/flask_app

# Create Flask app
cat <<EOT >> app.py
from flask import Flask, render_template
app = Flask(__name__)

@app.route("/")
def home():
    return render_template("index.html")

if __name__ == "__main__":
    app.run(host='0.0.0.0', port=5000)
EOT

# Create templates folder
mkdir -p templates

# Create animated UI HTML
cat <<EOT >> templates/index.html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Terraform Flask App</title>
<script src="https://cdn.tailwindcss.com"></script>
<style>
@keyframes float { 0% { transform: translatey(0px); } 50% { transform: translatey(-20px); } 100% { transform: translatey(0px); } }
.floating { animation: float 3s ease-in-out infinite; }
</style>
</head>
<body class="bg-gradient-to-r from-blue-200 via-purple-200 to-pink-200 h-screen flex items-center justify-center">
<div class="text-center p-8 bg-white bg-opacity-80 rounded-xl shadow-lg floating">
<h1 class="text-4xl font-bold text-blue-800 mb-4">Welcome to Terraform + AWS!</h1>
<p class="text-lg text-gray-700 mb-6">This is a responsive and animated UI hosted on EC2.</p>
<button class="bg-blue-500 hover:bg-blue-700 text-white font-bold py-2 px-4 rounded transition transform hover:scale-105" onclick="alert('Hello!')">Click Me!</button>
<button class="bg-blue-500 hover:bg-blue-700 text-white font-bold py-2 px-4 rounded transition transform hover:scale-105" onclick="alert('Hello!')">Click Me!</button>
</div>
</body>
</html>
EOT

# Create systemd service for Flask
cat <<EOT >> /etc/systemd/system/flask.service
[Unit]
Description=Flask Application
After=network.target

[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user/flask_app
ExecStart=/usr/bin/python3 /home/ec2-user/flask_app/app.py
Restart=always

[Install]
WantedBy=multi-user.target
EOT

# Enable and start Flask service
systemctl daemon-reload
systemctl enable flask
systemctl start flask

# Configure Nginx to reverse-proxy Flask
cat <<EOT >> /etc/nginx/nginx.conf
user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log;
pid /run/nginx.pid;
events { worker_connections 1024; }
http {
    log_format main '\$remote_addr - \$remote_user [\$time_local] "\$request" '
                    '\$status \$body_bytes_sent "\$http_referer" '
                    '"\$http_user_agent" "\$http_x_forwarded_for"';
    access_log /var/log/nginx/access.log main;
    sendfile on;
    keepalive_timeout 65;
    server {
        listen 80;
        location / {
            proxy_pass http://127.0.0.1:5000;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$scheme;
        }
    }
}
EOT

# Enable & start nginx
systemctl enable nginx
systemctl start nginx