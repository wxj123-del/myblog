# VON's Blog 部署指南

## 架构

```
用户 → Cloudflare Pages (前端) → Cloudflare DNS → Hetzner CX22 (后端+DB)
       vonblog.pages.dev            api.vonblog.com    Nginx → Spring Boot → MySQL
```

## 1. 服务器准备 (Hetzner CX22)

### 购买服务器
- 登录 https://console.hetzner.cloud
- 创建 CX22 实例：2C4G, €4.85/月
- 选择 Ubuntu 22.04
- 添加 SSH key

### 初始化服务器
```bash
ssh root@YOUR_SERVER_IP

# 更新系统
apt update && apt upgrade -y

# 安装 Docker
curl -fsSL https://get.docker.com | sh
apt install -y docker-compose-plugin

# 创建项目目录
mkdir -p /opt/vonblog
```

## 2. 部署后端

### 上传代码
```bash
# 在本地
scp -r E:\myblog\backend root@YOUR_SERVER_IP:/opt/vonblog/
scp E:\myblog\docker-compose.yml root@YOUR_SERVER_IP:/opt/vonblog/
scp E:\myblog\nginx.conf root@YOUR_SERVER_IP:/opt/vonblog/
scp E:\myblog\.env.example root@YOUR_SERVER_IP:/opt/vonblog/.env
```

### 配置环境变量
```bash
ssh root@YOUR_SERVER_IP
cd /opt/vonblog
nano .env
# 修改所有密码和密钥！
```

### 启动服务
```bash
cd /opt/vonblog
docker compose up -d --build
docker compose logs -f  # 查看日志
```

### 验证
```bash
curl http://localhost:8080/api/stats
# 应返回 {"code":200,"message":"success","data":{...}}
```

## 3. 域名配置 (Cloudflare)

### 添加 DNS 记录
- `api.vonblog.com` → A 记录 → YOUR_SERVER_IP (Proxy 开启)

### SSL 设置
- Cloudflare Dashboard → SSL/TLS → Full (strict)
- Edge Certificates → Always Use HTTPS: ON

### 服务器 Nginx 配置 (已包含在 nginx.conf)
Cloudflare Proxy 模式下，Nginx 监听 80 即可，SSL 由 Cloudflare 处理。

## 4. 部署前端 (Cloudflare Pages)

### 构建生产版本
```bash
cd E:\myblog\frontend
flutter build web --release --dart-define=API_BASE_URL=https://api.vonblog.com/api
```

### 方式一：直接上传
1. 登录 https://dash.cloudflare.com
2. Pages → Create a project → Direct Upload
3. 上传 `E:\myblog\frontend\build\web` 目录
4. 项目名称: vonblog

### 方式二：Git 集成
1. 推送代码到 GitHub/GitLab
2. Cloudflare Pages → Connect to Git
3. Build settings:
   - Framework: None
   - Build command: (留空，手动上传 build 产物)
   - Output directory: `frontend/build/web`

### 自定义域名
- Cloudflare Pages → Custom domains → 添加 `vonblog.pages.dev` 或自定义域名

## 5. CORS 配置

确保后端 `CorsConfig.java` 包含生产域名：
```
https://vonblog.pages.dev
https://yourdomain.com  (如果使用自定义域名)
```

## 6. 运维

### 查看日志
```bash
docker compose logs -f backend
docker compose logs -f db
```

### 重启服务
```bash
docker compose restart backend
```

### 更新部署
```bash
cd /opt/vonblog
git pull  # 或重新 scp
docker compose up -d --build
```

### 数据库备份
```bash
docker compose exec db mysqldump -u vonblog -pvonblog123 vonblog > backup_$(date +%Y%m%d).sql
```

### 数据库恢复
```bash
docker compose exec -T db mysql -u vonblog -pvonblog123 vonblog < backup.sql
```

## 费用

| 项目 | 费用 |
|------|------|
| Hetzner CX22 | €4.85/月 (~35 RMB) |
| Cloudflare Pages | 免费 |
| 域名 (可选) | ~60 RMB/年 |
| **总计** | **~35 RMB/月** |

## 注意事项

- ⚠️ 首次部署后立即修改 admin 密码
- ⚠️ 修改 JWT_SECRET 为随机长字符串
- ⚠️ 服务器在海外，无需 ICP 备案
- ⚠️ 上传的图片存储在 Docker volume `uploads_data` 中，备份时注意
