# WMS 仓库管理系统 - 前端

基于 Vue 3 + Element Plus 的现代化仓库管理系统前端应用。

## 技术栈

- **Vue 3** - 渐进式 JavaScript 框架
- **Element Plus** - 基于 Vue 3 的组件库
- **Vue Router** - 官方路由管理器
- **Axios** - HTTP 客户端
- **Vite** - 下一代前端构建工具

## 项目结构

```
src/
├── api/              # API 接口封装
│   └── index.js      # 商品、库存、进出货 API
├── router/           # 路由配置
│   └── index.js      # 路由定义
├── utils/            # 工具函数
│   └── request.js    # Axios 封装
├── views/            # 页面组件
│   ├── Layout.vue    # 布局组件
│   ├── Product.vue   # 商品管理
│   ├── Inventory.vue # 库存管理
│   └── Stock.vue     # 进出货记录
├── App.vue           # 根组件
└── main.js           # 入口文件
```

## 功能模块

### 1. 商品管理
- ✅ 商品列表查询（分页、筛选）
- ✅ 添加新商品
- ✅ 编辑商品信息
- ✅ 删除商品
- ✅ 支持按商品编号、名称、分类搜索

### 2. 库存管理
- ✅ 库存列表查看
- ✅ 库存详情查询
- ✅ 库存预警设置
- ✅ 低库存筛选
- ✅ 库存一致性验证

### 3. 进出货管理
- ✅ 商品入库操作
- ✅ 商品出库操作
- ✅ 进出货记录查询
- ✅ 按类型、商品筛选
- ✅ 库存预警提示

## 快速开始

### 1. 安装依赖

```bash
cd src/main/resources/static
npm install
```

### 2. 启动开发服务器

```bash
npm run dev
```

访问 http://localhost:5173

### 3. 构建生产版本

```bash
npm run build
```

## API 配置

API 代理配置在 `vite.config.js` 中：

```javascript
server: {
  port: 5173,
  proxy: {
    '/api': {
      target: 'http://localhost:8080',  // 后端 API 地址
      changeOrigin: true
    }
  }
}
```

## 页面截图

### 商品管理
- 商品列表展示
- 添加/编辑商品对话框
- 搜索筛选功能

### 库存管理
- 库存状态展示（低于预警值标红）
- 库存详情查看
- 预警值设置

### 进出货记录
- 入库/出库操作面板
- 进出货记录列表
- 类型筛选功能

## 开发规范

### 代码风格
- 使用 Vue 3 Composition API
- 遵循 ESLint 规范
- 组件采用 SFC (Single File Component) 格式

### 命名规范
- 组件名：大驼峰 (PascalCase)
- 方法名：小驼峰 (camelCase)
- 常量：全大写下划线 (UPPER_SNAKE_CASE)

### API 调用
所有 API 调用统一使用 `@/api/index.js` 中封装的方法：

```javascript
import { productApi, inventoryApi, stockApi } from '@/api'

// 示例
const res = await productApi.list({ pageNum: 1, pageSize: 10 })
```

## 特性

### 1. 统一错误处理
- 自动拦截 HTTP 错误
- 显示友好的错误提示
- 统一的响应格式处理

### 2. 响应式设计
- 适配不同屏幕尺寸
- 表格自动滚动
- 移动端友好

### 3. 用户体验优化
- Loading 状态提示
- 表单验证
- 操作确认对话框
- 成功/失败消息提示

## 浏览器支持

- Chrome (推荐)
- Firefox
- Safari
- Edge

## 注意事项

1. **后端服务**：确保后端 Spring Boot 服务已启动（端口 8080）
2. **数据库**：确保 MySQL 数据库已初始化
3. **Node 版本**：建议使用 Node.js 16+
4. **开发模式**：开发时使用 `npm run dev`，生产环境使用 `npm run build`

## 常见问题

### API 请求失败
- 检查后端服务是否启动
- 检查 API 代理配置是否正确
- 查看浏览器控制台网络请求

### 页面加载慢
- 检查网络连接
- 清除浏览器缓存
- 使用生产构建版本

## 后续优化建议

- [ ] 添加用户登录认证
- [ ] 添加数据导出功能
- [ ] 添加图表统计展示
- [ ] 支持批量操作
- [ ] 添加操作日志记录
- [ ] 优化移动端体验

## 维护说明

本项目采用模块化设计，易于维护和扩展：

- **新增页面**：在 `views/` 目录添加组件，在 `router/` 配置路由
- **新增 API**：在 `api/index.js` 添加接口方法
- **修改样式**：使用 Element Plus 主题定制或修改组件样式

---

💡 **提示**：本项目采用 Vue 3 + Element Plus 技术栈，代码简洁易懂，适合学习和二次开发。
