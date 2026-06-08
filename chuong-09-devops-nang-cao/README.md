# Chuong 9: DevOps Nang Cao

## 9.1 Docker

### Gioi Thieu Docker
Docker la nen tang container hoa, cho phep dong goi ung dung va moi truong vao mot container doc lap.

### Cai Dat Docker
```bash
# Ubuntu
sudo apt update
sudo apt install docker.io
sudo systemctl enable docker
sudo systemctl start docker

# Them user vao group docker (khong can sudo)
sudo usermod -aG docker $USER
# Dang xuat va dang nhap lai

# Kiem tra
docker --version
docker run hello-world
```

### Cac Lenh Docker Co Ban
```bash
# Quan ly images
docker images                      # Liet ke images
docker pull nginx                  # Tai image
docker rmi nginx                   # Xoa image
docker build -t myapp:1.0 .        # Build image tu Dockerfile

# Quan ly containers
docker ps                          # Container dang chay
docker ps -a                       # Tat ca container
docker run -d -p 80:80 nginx       # Chay container
docker stop container_id           # Dung container
docker start container_id          # Chay lai
docker rm container_id             # Xoa container
docker logs container_id           # Xem log
docker exec -it container_id bash  # Truy cap vao container

# Quan ly tai nguyen
docker system df                   # Xem dung luong
docker system prune -a             # Don dep
```

### Dockerfile
```dockerfile
# Base image
FROM node:18-alpine

# Thu muc lam viec
WORKDIR /app

# Copy package files truoc (tan dung cache)
COPY package*.json ./

# Cai dependencies
RUN npm ci --only=production

# Copy source code
COPY . .

# Expose port
EXPOSE 3000

# Tao user khong phai root
RUN addgroup -g 1001 appgroup && \
    adduser -S -u 1001 -G appgroup appuser
USER appuser

# Lenh chay ung dung
CMD ["node", "server.js"]
```

### Docker Compose
File: `docker-compose.yml`
```yaml
version: '3.8'

services:
  web:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - DB_HOST=db
    depends_on:
      - db
      - redis
    restart: unless-stopped

  db:
    image: postgres:15
    volumes:
      - pgdata:/var/lib/postgresql/data
    environment:
      - POSTGRES_DB=myapp
      - POSTGRES_USER=admin
      - POSTGRES_PASSWORD_FILE=/run/secrets/db_password
    restart: unless-stopped

  redis:
    image: redis:7-alpine
    restart: unless-stopped

volumes:
  pgdata:
```

```bash
# Cac lenh docker compose
docker compose up -d               # Chay tat ca services
docker compose down                # Dung va xoa
docker compose logs -f web         # Xem log
docker compose ps                  # Trang thai
docker compose exec web bash       # Truy cap container
docker compose build               # Build lai images
```

## 9.2 Nginx

### Cai Dat Va Cau Hinh Co Ban
```bash
# Cai dat
sudo apt install nginx
sudo systemctl enable nginx
sudo systemctl start nginx
```

### Cau hinh Server Block (Virtual Host)
File: `/etc/nginx/sites-available/myapp`
```nginx
server {
    listen 80;
    server_name myapp.com www.myapp.com;

    root /var/www/myapp;
    index index.html;

    # Access va error log
    access_log /var/log/nginx/myapp_access.log;
    error_log /var/log/nginx/myapp_error.log;

    location / {
        try_files $uri $uri/ =404;
    }

    # Static files caching
    location ~* \.(css|js|png|jpg|jpeg|gif|ico|svg)$ {
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
```

```bash
# Kich hoat site
sudo ln -s /etc/nginx/sites-available/myapp /etc/nginx/sites-enabled/
sudo nginx -t          # Kiem tra cu phap
sudo systemctl reload nginx
```

### Reverse Proxy
```nginx
server {
    listen 80;
    server_name api.myapp.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
```

### Load Balancing
```nginx
upstream backend {
    least_conn;
    server 192.168.1.101:3000;
    server 192.168.1.102:3000;
    server 192.168.1.103:3000;
}

server {
    listen 80;
    server_name myapp.com;

    location / {
        proxy_pass http://backend;
    }
}
```

### SSL/TLS voi Let's Encrypt
```bash
# Cai dat certbot
sudo apt install certbot python3-certbot-nginx

# Tao certificate
sudo certbot --nginx -d myapp.com -d www.myapp.com

# Tu dong gia han
sudo crontab -e
# 0 0 1 * * certbot renew --quiet
```

## 9.3 Ansible

### Gioi Thieu
Ansible la cong cu tu dong hoa IT, su dung SSH de quan ly nhieu server cung luc ma khong can cai agent.

### Cai Dat
```bash
sudo apt install ansible
# hoac
pip install ansible
```

### Inventory File
File: `hosts.ini`
```ini
[webservers]
web1 ansible_host=192.168.1.101
web2 ansible_host=192.168.1.102

[dbservers]
db1 ansible_host=192.168.1.201

[all:vars]
ansible_user=deploy
ansible_ssh_private_key_file=~/.ssh/id_ed25519
```

### Ad-hoc Commands
```bash
# Ping tat ca hosts
ansible all -i hosts.ini -m ping

# Chay lenh tren nhom
ansible webservers -i hosts.ini -m shell -a "uptime"

# Cai dat package
ansible webservers -i hosts.ini -m apt -a "name=nginx state=present" --become

# Copy file
ansible all -i hosts.ini -m copy -a "src=./config.conf dest=/etc/app/config.conf"
```

### Playbook
File: `deploy-web.yml`
```yaml
---
- name: Deploy web application
  hosts: webservers
  become: yes
  vars:
    app_name: myapp
    app_dir: /opt/myapp
    app_user: www-data

  tasks:
    - name: Update apt cache
      apt:
        update_cache: yes
        cache_valid_time: 3600

    - name: Install required packages
      apt:
        name:
          - nginx
          - nodejs
          - npm
        state: present

    - name: Create app directory
      file:
        path: "{{ app_dir }}"
        state: directory
        owner: "{{ app_user }}"
        group: "{{ app_user }}"
        mode: '0755'

    - name: Copy application files
      copy:
        src: ./app/
        dest: "{{ app_dir }}/"
        owner: "{{ app_user }}"
      notify: Restart application

    - name: Copy nginx config
      template:
        src: templates/nginx.conf.j2
        dest: /etc/nginx/sites-available/{{ app_name }}
      notify: Reload nginx

    - name: Enable site
      file:
        src: /etc/nginx/sites-available/{{ app_name }}
        dest: /etc/nginx/sites-enabled/{{ app_name }}
        state: link
      notify: Reload nginx

    - name: Ensure services are running
      systemd:
        name: "{{ item }}"
        state: started
        enabled: yes
      loop:
        - nginx
        - myapp

  handlers:
    - name: Restart application
      systemd:
        name: myapp
        state: restarted

    - name: Reload nginx
      systemd:
        name: nginx
        state: reloaded
```

```bash
# Chay playbook
ansible-playbook -i hosts.ini deploy-web.yml

# Kiem tra truoc khi chay (dry run)
ansible-playbook -i hosts.ini deploy-web.yml --check

# Chi chay tren 1 host
ansible-playbook -i hosts.ini deploy-web.yml --limit web1
```

### Ansible Roles
```
roles/
└── webserver/
    ├── tasks/
    │   └── main.yml
    ├── handlers/
    │   └── main.yml
    ├── templates/
    │   └── nginx.conf.j2
    ├── files/
    ├── vars/
    │   └── main.yml
    └── defaults/
        └── main.yml
```

## 9.4 CI/CD

### Khai Niem
- **CI (Continuous Integration)**: Tu dong build va test code khi co thay doi
- **CD (Continuous Delivery/Deployment)**: Tu dong deploy len moi truong

### GitHub Actions
File: `.github/workflows/deploy.yml`
```yaml
name: Build and Deploy

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '18'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: Run tests
        run: npm test

      - name: Run linter
        run: npm run lint

  deploy:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4

      - name: Deploy to server
        uses: appleboy/ssh-action@master
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          script: |
            cd /opt/myapp
            git pull
            npm ci --production
            sudo systemctl restart myapp
```

### GitLab CI/CD
File: `.gitlab-ci.yml`
```yaml
stages:
  - test
  - build
  - deploy

variables:
  DOCKER_IMAGE: $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA

test:
  stage: test
  image: node:18
  script:
    - npm ci
    - npm test
  only:
    - merge_requests
    - main

build:
  stage: build
  image: docker:latest
  services:
    - docker:dind
  script:
    - docker login -u $CI_REGISTRY_USER -p $CI_REGISTRY_PASSWORD $CI_REGISTRY
    - docker build -t $DOCKER_IMAGE .
    - docker push $DOCKER_IMAGE
  only:
    - main

deploy:
  stage: deploy
  script:
    - ssh deploy@$SERVER "docker pull $DOCKER_IMAGE && docker-compose up -d"
  only:
    - main
  environment:
    name: production
```

## 9.5 Monitoring Va Logging

### Prometheus + Grafana
```yaml
# docker-compose.yml cho monitoring stack
version: '3.8'
services:
  prometheus:
    image: prom/prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml

  grafana:
    image: grafana/grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=admin123

  node-exporter:
    image: prom/node-exporter
    ports:
      - "9100:9100"
```

### ELK Stack (Elasticsearch, Logstash, Kibana)
```bash
# Cai dat co ban
docker compose up -d elasticsearch kibana logstash
```

### Giam sat don gian bang script
```bash
#!/bin/bash
# Script canh bao co ban
THRESHOLD_CPU=80
THRESHOLD_MEM=80
THRESHOLD_DISK=80

cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d. -f1)
mem=$(free | grep Mem | awk '{printf "%.0f", $3/$2 * 100}')
disk=$(df / | tail -1 | awk '{print $5}' | tr -d '%')

if [ "$cpu" -gt "$THRESHOLD_CPU" ]; then
    echo "CANH BAO: CPU su dung $cpu%" | mail -s "CPU Alert" admin@example.com
fi
```

## 9.6 Infrastructure as Code

### Terraform (Tong quan)
```hcl
# main.tf - Tao VM tren AWS
provider "aws" {
  region = "ap-southeast-1"
}

resource "aws_instance" "web" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.medium"

  tags = {
    Name = "WebServer"
    Environment = "production"
  }

  user_data = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y nginx
    systemctl start nginx
  EOF
}
```

### Quy Trinh DevOps Tong Quat

```
Code -> Git Push -> CI (Test/Build) -> CD (Deploy) -> Monitor
  |                                                      |
  +<------- Feedback Loop (Alerts, Logs) <--------------+
```

1. Developer push code len Git
2. CI system tu dong chay test va build
3. Neu pass, tu dong deploy len staging
4. Sau khi kiem tra, deploy len production
5. Monitoring giam sat va gui canh bao
6. Team xu ly incident va cai tien

## 9.7 Best Practices DevOps

### Container
- Dung image nhe (Alpine)
- Khong chay container bang root
- Su dung multi-stage build
- Scan image de kiem tra vulnerability
- Tag version cu the, khong dung `latest` cho production

### CI/CD
- Moi thay doi phai qua test
- Tach rieng moi truong: dev, staging, production
- Su dung secrets management (khong hard-code)
- Rollback plan cho moi lan deploy
- Blue-green hoac canary deployment

### Infrastructure
- Infrastructure as Code (IaC)
- Immutable infrastructure
- Auto-scaling
- Backup va disaster recovery plan

## Bai Tap

1. Tao Dockerfile cho mot ung dung web don gian va deploy bang Docker Compose
2. Cau hinh Nginx lam reverse proxy cho ung dung Node.js
3. Viet Ansible playbook de cai dat LAMP stack (Linux, Apache, MySQL, PHP)
4. Tao GitHub Actions workflow de tu dong test va deploy
5. Cai dat monitoring co ban voi Prometheus + Grafana
6. Thiet ke quy trinh CI/CD cho mot du an thuc te
