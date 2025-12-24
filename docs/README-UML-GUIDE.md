# PlantUML 图表在线渲染指南

由于系统缺少 Java 和 Graphviz 环境，无法直接生成 PNG/PDF 格式的 UML 图。
但你可以通过以下方式查看和导出图表：

## 方法1: 使用 HTML 文档 (推荐)

已为你生成完整的设计文档 HTML 版本：

**文件位置**: `docs/design-document.html`

**使用方法**:
1. 在浏览器中打开 `design-document.html`
2. 点击页面顶部的 "打印/导出PDF" 按钮
3. 在打印对话框中选择 "另存为 PDF"
4. 即可生成完整的 PDF 设计文档

**内容包含**:
- ✓ 系统概述
- ✓ 用例图说明（文字和图形结构）
- ✓ 数据流设计
- ✓ 数据库详细设计
- ✓ 数据一致性保证方案
- ✓ 系统架构图
- ✓ 实现步骤和测试要点

## 方法2: 在线 PlantUML 编辑器

### 用例图

1. 访问: http://www.plantuml.com/plantuml/uml/
2. 将下面的代码复制到编辑器：

```plantuml
@startuml
left to right direction
skinparam packageStyle rectangle

actor "仓库管理员" as Manager
actor "系统管理员" as Admin

rectangle "库存管理系统 WMS" {

  package "商品管理" {
    usecase "添加商品" as UC1
    usecase "查询商品" as UC2
    usecase "修改商品信息" as UC3
    usecase "删除商品" as UC4
    usecase "商品分类管理" as UC5
  }

  package "库存管理" {
    usecase "查看库存列表" as UC6
    usecase "查看库存详情" as UC7
    usecase "设置库存预警" as UC8
    usecase "库存预警提醒" as UC9
    usecase "库存盘点" as UC10
  }

  package "进出货管理" {
    usecase "商品入库" as UC11
    usecase "商品出库" as UC12
    usecase "查询进出货记录" as UC13
    usecase "按商品查询记录" as UC14
    usecase "按时间查询记录" as UC15
    usecase "导出进出货报表" as UC16
  }

  package "系统管理" {
    usecase "用户管理" as UC17
    usecase "权限管理" as UC18
    usecase "系统日志查看" as UC19
  }
}

Manager --> UC1
Manager --> UC2
Manager --> UC3
Manager --> UC4
Manager --> UC6
Manager --> UC7
Manager --> UC8
Manager --> UC11
Manager --> UC12
Manager --> UC13
Manager --> UC14
Manager --> UC15
Manager --> UC16

Admin --> UC1
Admin --> UC2
Admin --> UC3
Admin --> UC4
Admin --> UC5
Admin --> UC6
Admin --> UC7
Admin --> UC8
Admin --> UC10
Admin --> UC11
Admin --> UC12
Admin --> UC13
Admin --> UC14
Admin --> UC15
Admin --> UC16
Admin --> UC17
Admin --> UC18
Admin --> UC19

UC11 ..> UC7 : <<include>>
UC12 ..> UC7 : <<include>>
UC8 ..> UC9 : <<extend>>

note right of UC11
  入库操作会自动：
  1. 增加库存数量
  2. 生成入库记录
  3. 更新库存时间
end note

note right of UC12
  出库操作会自动：
  1. 检查库存充足性
  2. 减少库存数量
  3. 生成出库记录
  4. 检查库存预警
end note

@enduml
```

3. 点击 "Submit" 按钮即可看到渲染后的图表
4. 右键保存图片或点击下载按钮

### 数据流图 - Level 1

```plantuml
@startuml
!theme plain

skinparam rectangle {
    BackgroundColor<<process>> LightBlue
    BackgroundColor<<datastore>> LightYellow
}

actor "操作员" as User

rectangle "1.0\n商品管理" as P1 <<process>>
rectangle "2.0\n库存管理" as P2 <<process>>
rectangle "3.0\n进出货管理" as P3 <<process>>

database "D1: 商品表\nproduct" as D1 <<datastore>>
database "D2: 库存表\ninventory" as D2 <<datastore>>
database "D3: 进出货记录表\nstock_record" as D3 <<datastore>>

User --> P1 : 商品信息
P1 --> D1 : 写入商品数据
D1 --> P1 : 商品数据
P1 --> User : 商品列表/操作结果

User --> P2 : 查询请求/预警设置
D1 --> P2 : 商品基本信息
D2 --> P2 : 库存数据
P2 --> D2 : 更新预警值
P2 --> User : 库存信息/预警提示

User --> P3 : 入库/出库请求
D1 --> P3 : 商品信息验证
P3 --> D2 : 更新库存数量
P3 --> D3 : 写入进出货记录
D2 --> P3 : 当前库存
D3 --> P3 : 历史记录
P3 --> User : 操作结果/记录列表

P1 --> P2 : 新增商品触发\n初始化库存
P3 --> P2 : 库存变动通知

note right of P3
  **核心逻辑**：
  进货量 - 出货量 = 库存量

  每次操作都需要：
  1. 验证数据
  2. 更新库存
  3. 记录操作
  4. 保证一致性
end note

@enduml
```

### 类图 - 核心实体关系

```plantuml
@startuml

class Product {
    - Long id
    - String productCode
    - String productName
    - String category
    - String unit
    - BigDecimal price
    - String description
    - Date createTime
    - Date updateTime
}

class Inventory {
    - Long id
    - Long productId
    - Integer quantity
    - Integer minQuantity
    - String warehouseLocation
    - Date updateTime
    + checkLowStock()
    + addStock(Integer)
    + reduceStock(Integer)
}

class StockRecord {
    - Long id
    - Long productId
    - StockType type
    - Integer quantity
    - Integer beforeQuantity
    - Integer afterQuantity
    - String operator
    - String remark
    - Date createTime
}

enum StockType {
    IN
    OUT
}

Product "1" -- "1" Inventory : 对应 >
Product "1" -- "0..*" StockRecord : 拥有 >
StockRecord --> StockType : 使用 >

note right of Inventory::quantity
  **核心约束**:
  quantity =
    初始库存 +
    SUM(入库记录.quantity) -
    SUM(出库记录.quantity)

  通过数据库事务保证
end note

@enduml
```

## 方法3: 使用 VSCode 插件 (本地预览)

如果你使用 VSCode:

1. 安装插件: "PlantUML" (by jebbs)
2. 打开 `docs/use-case-diagram.md` 或 `docs/data-flow-diagram.md`
3. 按 `Alt + D` 预览 UML 图
4. 右键 → "Export Current Diagram" → 选择格式 (PNG/SVG/PDF)

**注意**: VSCode 插件需要系统安装 Java 和 Graphviz

## 方法4: 在线图片生成服务

直接访问以下 URL (已编码 PlantUML 代码):

**用例图**:
```
http://www.plantuml.com/plantuml/png/[编码后的代码]
```

**提示**: 在 PlantUML 在线编辑器渲染后，可以直接复制浏览器地址栏的图片链接

## 推荐流程

**最快速的方法**:
1. 打开 `docs/design-document.html` (包含所有文档内容)
2. 使用浏览器的"打印"功能导出为 PDF
3. 如需查看完整 UML 图，将 PlantUML 代码复制到在线编辑器

**优点**:
- ✓ 无需安装任何软件
- ✓ 文档格式美观专业
- ✓ 支持直接打印或导出 PDF
- ✓ 包含完整的设计说明

## 文档清单

生成的文档文件:
- `docs/design-document.html` - 完整设计文档 (可导出PDF) ⭐推荐
- `docs/use-case-diagram.md` - 用例图 Markdown (含 PlantUML 源码)
- `docs/data-flow-diagram.md` - 数据流图 Markdown (含 PlantUML 源码)
- `docs/data-consistency-design.md` - 数据一致性设计文档

## 需要帮助?

如果遇到问题，可以:
1. 查看 PlantUML 官方文档: https://plantuml.com/zh/
2. 使用在线编辑器测试代码
3. 确保 PlantUML 代码格式正确（检查 @startuml 和 @enduml 标签）
