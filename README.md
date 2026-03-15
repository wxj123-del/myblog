# VON's Blog

个人博客网站 — 科技感设计

## 技术栈

- **前端:** Flutter Web (Material 3 Dark Theme)
- **后端:** Java 17 + Spring Boot 3
- **数据库:** MySQL 8
- **前端部署:** Cloudflare Pages
- **后端部署:** Hetzner CX22 (海外免备案)

## 栏目

| 栏目 | 路径 | 说明 |
|------|------|------|
| 博客 | /blog | 技术/深度文章 |
| 日常 | /daily | 生活碎片 |
| 旅游 | /travel | 旅行记录（支持图集） |
| 随笔 | /essay | 随想短文 |
| 留言 | /guestbook | 访客留言板（支持回复+通知） |
| 日记 | /diary | 仅管理员可查看 |

## 项目结构

```
myblog/
├── backend/          # Spring Boot 后端
│   └── src/main/
│       ├── java/com/vonblog/
│       │   ├── controller/    # REST API
│       │   ├── service/       # 业务逻辑
│       │   ├── model/         # 实体/DTO/VO
│       │   ├── repository/    # 数据访问
│       │   ├── config/        # 配置类
│       │   ├── security/      # JWT 认证
│       │   └── common/        # 通用工具
│       └── resources/
│           ├── application.yml
│           └── db/            # SQL 脚本
├── frontend/         # Flutter Web 前端
│   └── lib/
│       ├── models/      # 数据模型
│       ├── services/    # API 调用
│       ├── screens/     # 页面
│       ├── widgets/     # 组件
│       ├── config/      # 配置
│       └── utils/       # 工具
└── README.md
```

## 开发

```bash
# 后端
cd backend
./mvnw spring-boot:run

# 前端
cd frontend
flutter run -d chrome
```

## 部署

详见各目录下的部署文档。
