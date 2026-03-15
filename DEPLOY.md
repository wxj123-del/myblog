# 部署指南

## 一、后端部署（Hetzner CX22）

### 1. 购买服务器
- 访问 [Hetzner Cloud](https://www.hetzner.com/cloud)
- 选择 CX22（2vCPU / 4GB RAM / 40GB SSD）约 €4.85/月
- 地区推荐：Falkenstein（德国）或 Ashburn（美东）
- 系统选 Ubuntu 22.04

### 2. 初始化服务器
```bash
# SSH 登录
ssh root@your-server-ip

# 更新系统
apt update && apt upgrade -y

# 安装 JDK 17
apt install -y openjdk-17-jdk

# 安装 MySQL 8
apt install -y mysql-server
mysql_secure_installation

# 创建数据库
mysql -u root -p
> CREATE DATABASE vonblog DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
> CREATE USER 'vonblog'@'localhost' IDENTIFIED BY 'your_strong_password';
> GRANT ALL PRIVILEGES ON vonblog.* TO 'vonblog'@'localhost';
> FLUSH PRIVILEGES;
> EXIT;

# 安装 Nginx（可选，反代用）
apt install -y nginx
```

### 3. 配置 Nginx 反代
```nginx
# /etc/nginx/sites-available/vonblog
server {
    listen 80;
    server_name api.vonblog.com;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

```bash
ln -s /etc/nginx/sites-available/vonblog /etc/nginx/sites-enabled/
nginx -t && systemctl restart nginx

# 配置 SSL（免费）
apt install -y certbot python3-certbot-nginx
certbot --nginx -d api.vonblog.com
```

### 4. 部署后端
```bash
# 本地打包
cd E:\myblog\backend
mvnw clean package -DskipTests

# 上传到服务器
scp target/vonblog-backend-1.0.0.jar root@your-server-ip:/opt/vonblog/

# 在服务器上创建配置文件
cat > /opt/vonblog/application-prod.yml << 'EOF'
server:
  port: 8080

spring:
  datasource:
    url: jdbc:mysql://localhost:3306/vonblog?useUnicode=true&characterEncoding=utf-8&serverTimezone=UTC
    username: vonblog
    password: your_strong_password

  mail:
    host: smtp.qq.com
    port: 465
    username: your_email@qq.com
    password: your_smtp_auth_code

jwt:
  secret: your-production-secret-key-at-least-256-bits-long-here

blog:
  admin:
    username: admin
    password: YourStrongAdminPassword123!
    email: your_email@qq.com
EOF

# 创建 systemd 服务
cat > /etc/systemd/system/vonblog.service << 'EOF'
[Unit]
Description=VON Blog Backend
After=network.target mysql.service

[Service]
Type=simple
User=root
WorkingDirectory=/opt/vonblog
ExecStart=/usr/bin/java -jar -Dspring.profiles.active=prod -Dspring.config.additional-location=/opt/vonblog/application-prod.yml vonblog-backend-1.0.0.jar
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# 启动服务
systemctl daemon-reload
systemctl enable vonblog
systemctl start vonblog
systemctl status vonblog
```

## 二、前端部署（Cloudflare Pages）

### 1. 本地构建
```bash
cd E:\myblog\frontend

# 设置生产 API 地址
flutter build web --release --dart-define=API_BASE_URL=https://api.vonblog.com/api

# 构建产物在 build/web/ 目录
```

### 2. 部署到 Cloudflare Pages

**方式 A：通过 Git（推荐）**
1. 将代码推到 GitHub
2. 登录 [Cloudflare Dashboard](https://dash.cloudflare.com/)
3. Pages → 创建项目 → 连接 GitHub
4. 构建设置：
   - 构建命令：`flutter build web --release --dart-define=API_BASE_URL=https://api.vonblog.com/api`
   - 输出目录：`build/web`
5. 部署

**方式 B：直接上传**
1. 登录 Cloudflare Dashboard
2. Pages → 创建项目 → 直接上传
3. 将 `build/web/` 目录拖入
4. 部署完成后会得到 `xxx.pages.dev` 域名

### 3. 自定义域名（可选）
- 在 Cloudflare Pages 设置中添加自定义域名
- 如 `blog.vonblog.com`
- Cloudflare 会自动配置 DNS 和 SSL

## 三、域名配置

推荐在 Cloudflare 管理域名：
- `vonblog.com` → Cloudflare Pages（前端）
- `api.vonblog.com` → Hetzner 服务器（后端）

## 四、CORS 配置

部署后记得更新后端 `CorsConfig.java` 中的允许域名：
```java
config.setAllowedOrigins(List.of(
    "https://vonblog.com",
    "https://blog.vonblog.com",
    "https://vonblog.pages.dev"
));
```

## 五、费用总结

| 项目 | 费用 | 周期 |
|------|------|------|
| Hetzner CX22 | ~€4.85 (≈35元) | /月 |
| Cloudflare Pages | 免费 | - |
| 域名 (.com) | ~60元 | /年 |
| SSL | 免费 (Let's Encrypt) | - |
| **总计** | **约 40元/月** | |

## 六、维护命令

```bash
# 查看后端日志
journalctl -u vonblog -f

# 重启后端
systemctl restart vonblog

# 更新后端
scp target/vonblog-backend-1.0.0.jar root@your-server-ip:/opt/vonblog/
ssh root@your-server-ip "systemctl restart vonblog"

# 数据库备份
mysqldump -u vonblog -p vonblog > backup_$(date +%Y%m%d).sql
```
