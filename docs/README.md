# 库存管理系统 (WMS) 设计文档

## 📋 文档版本说明

本项目包含完整的设计文档，根据实际需求进行了优化调整：

### 最新版本：v3.3-final (推荐) ⭐
**主文件**:
- `design-document-with-plantuml.html` - 完整设计文档
- `API-INTERFACE.html` - API接口文档（浏览器查看）
- `database-schema-no-fk.sql` - 数据库建表脚本

**特点**:
- ✅ **完整的API文档** - 11个接口详细定义，包含请求/响应示例
- ✅ **PlantUML源码** - 可复制的UML源码，支持在线渲染
- ✅ **无外键设计** - 便于维护，由业务代码保证数据完整性
- ✅ **单用户系统** - Root用户，无需认证
- ✅ **数据一致性验证** - 支持全局和单个商品验证
- ✅ **低并发优化** - 简化的事务控制

**使用方法**:
1. 在浏览器中打开 `design-document-with-plantuml.html` 查看设计文档
2. 在浏览器中打开 `API-INTERFACE.html` 查看API接口文档
3. 按 Ctrl+P 导出为 PDF

---

## 📚 文档清单

### 1. 核心文档（推荐使用）⭐

| 文件名 | 说明 | 推荐度 |
|--------|------|--------|
| `design-document-with-plantuml.html` | **设计文档**：PlantUML源码 + 无外键 + 数据一致性验证 | ⭐⭐⭐⭐⭐ |
| `API-INTERFACE.html` | **API接口文档**：11个接口详细定义（HTML版） | ⭐⭐⭐⭐⭐ |
| `API-INTERFACE.md` | **API接口文档**：Markdown版本 | ⭐⭐⭐⭐ |
| `database-schema-no-fk.sql` | **数据库脚本**：无外键版本 + 验证SQL | ⭐⭐⭐⭐⭐ |
| `CHANGELOG.md` | **更新日志**：记录所有版本变更 | ⭐⭐⭐⭐ |

### 2. 早期版本（参考）

| 文件名 | 说明 | 推荐度 |
|--------|------|--------|
| `design-document-final-v2.html` | 尝试在线渲染UML（可能失败） | ⭐⭐ |
| `design-document-final.html` | 早期版本 | ⭐⭐ |
| `design-document-simplified.html` | 简化版：有外键 | ⭐⭐ |
| `design-document.html` | 原始版：多用户 | ⭐ |

### 3. UML源码文档

| 文件名 | 说明 |
|--------|------|
| `use-case-diagram-simplified.md` | 简化版用例图（PlantUML源码） |
| `data-flow-diagram-simplified.md` | 简化版数据流图（PlantUML源码） |
| `data-consistency-design.md` | 数据一致性详细设计文档 |
| `use-case-diagram.md` | 完整版用例图（PlantUML源码） |
| `data-flow-diagram.md` | 完整版数据流图（PlantUML源码） |

### 4. 其他文档

| 文件名 | 说明 |
|--------|------|
| `README-UML-GUIDE.md` | PlantUML图表渲染指南 |
| `README.md` | 本文件 - 文档索引 |

---

## 🎯 快速开始

### 步骤1: 查看文档
```bash
# 在浏览器中打开设计文档
start docs/design-document-with-plantuml.html   # Windows
open docs/design-document-with-plantuml.html    # macOS

# 在浏览器中打开API接口文档
start docs/API-INTERFACE.html   # Windows
open docs/API-INTERFACE.html    # macOS
```

### 步骤2: 导出PDF
1. 浏览器中按 `Ctrl+P` (或 `Cmd+P`)
2. 选择"另存为 PDF"
3. 保存文件

### 步骤3: 创建数据库
```bash
# 使用无外键版本的SQL脚本
mysql -u root -p < docs/database-schema-no-fk.sql
```

---

## 📊 系统设计概览

### 核心特点

1. **单用户系统**
   - 只有一个Root用户
   - 无需登录认证
   - 拥有全部权限

2. **无外键设计**
   - 提高性能
   - 便于维护
   - 由业务代码保证数据完整性

3. **低并发优化**
   - 使用基本的 @Transactional
   - 无需复杂的锁机制
   - 依赖数据库约束

4. **核心功能**
   - 商品管理 (4个接口)
   - 库存管理 (3个接口)
   - 进出货管理 (4个接口)
   - 总计: 11个RESTful API接口

### 技术栈

- **后端**: Spring Boot 4.0.1 + MyBatis 4.0.0
- **前端**: Thymeleaf + Bootstrap
- **数据库**: MySQL 8.0+
- **Java**: JDK 17

### 数据库表结构

```
product (商品表)
├── id
├── product_code (唯一)
├── product_name
├── category
├── unit
├── price
└── description

inventory (库存表)
├── id
├── product_id (关联product.id，无外键)
├── quantity (当前库存)
├── min_quantity (预警值)
└── warehouse_location

stock_record (进出货记录表)
├── id
├── product_id (关联product.id，无外键)
├── type (IN/OUT)
├── quantity
├── before_quantity (操作前库存)
├── after_quantity (操作后库存)
└── remark
```

---

## ✅ 数据一致性保证

### 核心公式
```
当前库存量 = Σ(入库量) - Σ(出库量)
```

### 三层保证机制

1. **数据库约束层**
   - `CHECK (quantity >= 0)` - 防止负库存
   - `UNIQUE (product_id)` - 一个商品一条库存记录
   - InnoDB事务 - ACID特性

2. **业务代码层**
   ```java
   // 验证商品ID存在
   Product product = productMapper.selectById(productId);
   if (product == null) {
       throw new BusinessException("商品不存在");
   }
   ```

3. **定期验证层**
   ```sql
   -- 检查孤立的库存记录
   SELECT * FROM inventory i
   WHERE NOT EXISTS (SELECT 1 FROM product p WHERE p.id = i.product_id);
   ```

---

## 🔧 无外键设计说明

### 为什么不使用外键？

**优点**:
- ✓ 提高性能（无外键检查开销）
- ✓ 便于维护（删除/修改更灵活）
- ✓ 避免死锁（减少锁竞争）
- ✓ 便于数据迁移和分库分表
- ✓ 降低数据库耦合度

**需要注意**:
- ⚠️ 在Service层严格验证product_id存在性
- ⚠️ 删除商品前检查关联的库存和记录
- ⚠️ 定期运行数据完整性验证SQL

### 业务代码验证示例

```java
@Service
public class ProductService {

    @Transactional
    public void deleteProduct(Long productId) {
        // 1. 检查库存
        Inventory inv = inventoryMapper.selectByProductId(productId);
        if (inv != null && inv.getQuantity() > 0) {
            throw new BusinessException("该商品有库存，无法删除");
        }

        // 2. 检查进出货记录
        int count = stockRecordMapper.countByProductId(productId);
        if (count > 0) {
            throw new BusinessException("该商品有进出货记录，无法删除");
        }

        // 3. 删除库存记录
        if (inv != null) {
            inventoryMapper.deleteById(inv.getId());
        }

        // 4. 删除商品
        productMapper.deleteById(productId);
    }
}
```

---

## 📅 开发计划

### 开发周期：约7天

| 阶段 | 任务 | 时间 |
|------|------|------|
| 阶段1 | 环境准备、数据库创建 | 0.5天 |
| 阶段2 | 实体类、DTO | 0.5天 |
| 阶段3 | Mapper + XML | 1天 |
| 阶段4 | Service（含验证逻辑） | 2天 |
| 阶段5 | Controller + 异常处理 | 1天 |
| 阶段6 | 前端页面 | 2天 |
| **总计** | | **7天** |

---

## 🎨 UML图表说明

### 查看图形化UML

最终版文档 (`design-document-final.html`) 中的UML图表使用 **PlantUML在线服务** 自动渲染，可以看到：

1. **用例图** - 展示Root用户与11个用例的关系
2. **实体关系图** - 展示三张表的关系（虚线表示无外键）
3. **时序图** - 展示出库操作的完整流程

### 自定义UML图

如果需要修改UML图：
1. 编辑对应的 `.md` 文件中的PlantUML代码
2. 访问 http://www.plantuml.com/plantuml/uml/
3. 复制PlantUML代码，生成图片
4. 更新HTML中的图片URL

---

## 🛠️ 维护建议

### 日常维护

1. **每周运行验证SQL**
   ```sql
   -- 检查孤立数据
   SELECT * FROM inventory i
   WHERE NOT EXISTS (SELECT 1 FROM product p WHERE p.id = i.product_id);

   -- 检查数据一致性
   SELECT p.product_code,
          i.quantity AS current,
          (SUM(入库) - SUM(出库)) AS calculated
   FROM product p
   JOIN inventory i ON p.id = i.product_id
   LEFT JOIN stock_record sr ON p.id = sr.product_id
   GROUP BY p.id;
   ```

2. **监控业务异常**
   - 记录所有"商品不存在"的异常
   - 及时发现数据完整性问题

3. **定期备份数据库**
   ```bash
   mysqldump -u root -p wms_db > backup_$(date +%Y%m%d).sql
   ```

### 扩展建议

如果未来有需求，可以逐步添加：
- 多用户支持
- 权限管理
- 导出Excel报表
- 数据统计分析
- 定时任务（自动预警）

---

## 📞 技术支持

如有问题，请参考：
1. `design-document-final.html` - 完整设计文档
2. `data-consistency-design.md` - 数据一致性详细说明
3. `README-UML-GUIDE.md` - UML图表渲染指南

---

## 📝 版本历史

- **v3.3-final** (2025-12-19) - API接口文档版
  - ✅ 创建完整的API接口文档（11个接口）
  - ✅ 提供HTML版和Markdown版
  - ✅ 所有接口使用POST方法
  - ✅ 统一响应格式（code/message/data）
  - ✅ 完整的错误码体系

- **v3.2-final** (2025-12-19) - 数据一致性验证增强版
  - ✅ 数据验证细化到单个商品（按ID和商品编号）
  - ✅ 包含详细的进出货记录明细
  - ✅ 每条记录的计算验证

- **v3.1-final** (2025-12-19) - HTML显示修复版
  - ✅ 修复HTML中SQL换行显示问题
  - ✅ 使用`<pre>`标签包裹SQL代码块

- **v3.0-final** (2025-12-19) - 最终优化版
  - ✅ SQL格式化优化（对齐、分组、注释）
  - ✅ 去除外键约束
  - ✅ 提供PlantUML源码
  - ✅ 添加数据验证SQL

- **v2.0** (2025-12-19) - 简化版
  - ✅ 简化为单用户系统
  - ✅ 去除高级功能
  - ✅ 降低并发控制复杂度

- **v1.0** (2025-12-19) - 初始版
  - ✅ 初始设计
  - ✅ 多用户 + 权限管理
  - ✅ 完整的并发控制

---

**最后更新**: 2025-12-19
**项目**: wenhao-wms
**版本**: v3.3-final
