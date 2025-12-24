# 库存管理系统 - 简化版数据流图

## 简化说明

- **单用户**: 只有一个Root用户，无需权限验证
- **低并发**: 无需复杂的并发控制（悲观锁、乐观锁）
- **简化事务**: 使用基本的 @Transactional 即可
- **核心功能**: 专注于商品、库存、进出货三大模块

## 1. 系统整体数据流图 (Level 0)

```plantuml
@startuml
skinparam rectangle {
    BackgroundColor<<process>> LightBlue
    BackgroundColor<<datastore>> LightYellow
}

actor "Root用户" as User

rectangle "库存管理系统\nWMS (简化版)" as System <<process>>

database "MySQL数据库" as DB <<datastore>>

User --> System : 商品信息\n进出货操作\n查询请求
System --> User : 库存状态\n操作结果\n查询结果
System <--> DB : 读写数据

note right of System
  核心功能:
  1. 商品管理 (CRUD)
  2. 库存管理 (查询、预警)
  3. 进出货管理 (入库、出库、记录)

  单用户、低并发
  简化实现
end note

@enduml
```

## 2. 系统详细数据流图 (Level 1)

```plantuml
@startuml
!theme plain

skinparam rectangle {
    BackgroundColor<<process>> LightBlue
    BackgroundColor<<datastore>> LightYellow
}

actor "Root用户" as User

rectangle "1.0\n商品管理" as P1 <<process>>
rectangle "2.0\n库存管理" as P2 <<process>>
rectangle "3.0\n进出货管理" as P3 <<process>>

database "D1: product\n商品表" as D1 <<datastore>>
database "D2: inventory\n库存表" as D2 <<datastore>>
database "D3: stock_record\n进出货记录表" as D3 <<datastore>>

' 商品管理数据流
User --> P1 : 商品信息\n(增删改查)
P1 --> D1 : 写入/更新/删除
D1 --> P1 : 商品数据
P1 --> User : 商品列表/操作结果

' 库存管理数据流
User --> P2 : 查询请求\n预警值设置
D1 --> P2 : 商品信息
D2 --> P2 : 库存数据
P2 --> D2 : 更新预警值
P2 --> User : 库存信息\n预警提示

' 进出货管理数据流
User --> P3 : 入库/出库请求
D1 --> P3 : 商品信息
P3 --> D2 : 更新库存数量
P3 --> D3 : 写入记录
D2 --> P3 : 当前库存
D3 --> P3 : 历史记录
P3 --> User : 操作结果\n记录列表

' 模块间数据流
P1 --> P2 : 新增商品时\n初始化库存

note bottom of P3
  **核心逻辑**：
  当前库存 = Σ入库 - Σ出库

  简化实现：
  - 使用 @Transactional
  - 无需悲观锁
  - 依赖数据库约束
end note

@enduml
```

## 3. 进出货业务简化数据流 (Level 2)

```plantuml
@startuml
!theme plain

skinparam activity {
    BackgroundColor<<process>> LightBlue
    BackgroundColor<<datastore>> LightYellow
}

actor "Root用户" as User

' 入库流程
rectangle "3.1 入库处理" {
    rectangle "验证商品" as P31 <<process>>
    rectangle "计算新库存" as P32 <<process>>
    rectangle "更新库存" as P33 <<process>>
    rectangle "记录入库" as P34 <<process>>
}

' 出库流程
rectangle "3.2 出库处理" {
    rectangle "验证商品" as P41 <<process>>
    rectangle "检查库存" as P42 <<process>>
    rectangle "计算新库存" as P43 <<process>>
    rectangle "更新库存" as P44 <<process>>
    rectangle "记录出库" as P45 <<process>>
}

database "商品表" as D1 <<datastore>>
database "库存表" as D2 <<datastore>>
database "记录表" as D3 <<datastore>>

' 入库数据流
User --> P31 : 入库请求\n(商品ID, 数量)
D1 --> P31 : 商品信息
P31 --> P32 : 验证通过
D2 --> P32 : 当前库存
P32 --> P33 : 新库存 = 旧库存 + 入库量
P33 --> D2 : UPDATE inventory
P33 --> P34 : 更新成功
P34 --> D3 : INSERT record
P34 --> User : 入库成功

' 出库数据流
User --> P41 : 出库请求\n(商品ID, 数量)
D1 --> P41 : 商品信息
P41 --> P42 : 验证通过
D2 --> P42 : 当前库存
P42 --> P43 : 库存充足
P43 --> P44 : 新库存 = 旧库存 - 出库量
P44 --> D2 : UPDATE inventory
P44 --> P45 : 更新成功
P45 --> D3 : INSERT record
P45 --> User : 出库成功\n(含预警提示)

note bottom of P32
  简化计算：
  直接在应用层计算
  无需锁定记录
end note

note bottom of P42
  简化检查：
  IF 库存 < 出库量
  THEN 返回错误
  ELSE 继续
end note

@enduml
```

## 4. 简化的业务流程图

### 4.1 入库操作流程

```plantuml
@startuml
!theme plain

start

:Root用户打开入库页面;

:选择商品;
:输入入库数量;
:输入备注(可选);

:点击"确认入库";

partition "后端处理(@Transactional)" {
    if (商品存在?) then (否)
        :返回错误;
        stop
    else (是)
    endif

    if (数量 > 0?) then (否)
        :返回错误;
        stop
    else (是)
    endif

    :查询当前库存;

    :计算新库存\n新库存 = 当前库存 + 入库量;

    :更新库存表\nUPDATE inventory\nSET quantity = 新库存;

    :插入记录表\nINSERT INTO stock_record\n(type=IN, quantity, ...);

    :提交事务;
}

:返回成功，显示当前库存;

stop

note right
  **简化实现**:
  1. 单用户，无并发问题
  2. @Transactional 保证原子性
  3. 数据库约束保证数据完整性
  4. 无需悲观锁
end note

@enduml
```

### 4.2 出库操作流程

```plantuml
@startuml
!theme plain

start

:Root用户打开出库页面;

:选择商品;
note right: 显示当前库存

:输入出库数量;
:输入备注(可选);

:点击"确认出库";

partition "后端处理(@Transactional)" {
    if (商品存在?) then (否)
        :返回错误;
        stop
    else (是)
    endif

    if (数量 > 0?) then (否)
        :返回错误;
        stop
    else (是)
    endif

    :查询当前库存和预警值;

    if (当前库存 >= 出库量?) then (否)
        :返回错误: 库存不足;
        stop
    else (是)
    endif

    :计算新库存\n新库存 = 当前库存 - 出库量;

    :更新库存表\nUPDATE inventory\nSET quantity = 新库存;

    :插入记录表\nINSERT INTO stock_record\n(type=OUT, quantity, ...);

    :提交事务;

    if (新库存 < 预警值?) then (是)
        :生成预警提示;
    endif
}

:返回成功\n(含库存和预警信息);

stop

note right
  **数据一致性**:
  依靠事务保证:
  - 更新库存成功 + 插入记录成功
  - 或全部回滚

  依靠约束保证:
  - quantity >= 0 (防止负库存)
end note

@enduml
```

## 5. 简化的类图 - 核心实体

```plantuml
@startuml

class Product {
    - Long id
    - String productCode
    - String productName
    - String category
    - String unit
    - BigDecimal price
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
}

class StockRecord {
    - Long id
    - Long productId
    - StockType type
    - Integer quantity
    - Integer beforeQuantity
    - Integer afterQuantity
    - Date createTime
}

enum StockType {
    IN
    OUT
}

Product "1" -- "1" Inventory
Product "1" -- "0..*" StockRecord
StockRecord --> StockType

note right of Inventory
  **约束**:
  quantity >= 0

  **一致性**:
  quantity = Σ(IN) - Σ(OUT)
end note

note left of StockRecord
  **操作员字段简化**:
  单用户系统，可以省略
  operator 字段，或固定为 "root"
end note

@enduml
```

## 6. 简化的时序图 - 出库操作

```plantuml
@startuml
actor "Root用户" as User
participant "Controller" as C
participant "StockService" as S
participant "InventoryMapper" as I
participant "StockRecordMapper" as R
database "Database" as DB

User -> C: POST /stock/out\n{productId, quantity}
activate C

C -> S: stockOut(productId, quantity)
activate S

note over S
  @Transactional
  开始事务
end note

S -> I: getInventoryByProductId(productId)
activate I
I -> DB: SELECT * FROM inventory
DB --> I: inventory
I --> S: Inventory
deactivate I

alt 库存不足
    S --> C: 错误: 库存不足
    C --> User: 400 Bad Request
    note over S: 事务自动回滚
else 库存充足

    S -> S: 计算新库存\nnewQty = currentQty - quantity

    S -> I: updateInventory(productId, newQty)
    activate I
    I -> DB: UPDATE inventory\nSET quantity = ?
    DB --> I: success
    I --> S: success
    deactivate I

    S -> R: insertStockRecord(record)
    activate R
    R -> DB: INSERT INTO stock_record
    DB --> R: success
    R --> S: success
    deactivate R

    note over S
      事务提交
    end note

    S -> S: 检查预警\nif (newQty < minQty)

    S --> C: 出库成功 + 预警信息
    C --> User: 200 OK
end

deactivate S
deactivate C

note over DB
  **简化实现**:
  - 无需 FOR UPDATE
  - 单用户无并发
  - 依赖事务 ACID
end note

@enduml
```

## 7. 简化的数据库设计

### 核心三张表（与原版相同）

#### product (商品表)
```sql
CREATE TABLE product (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_code VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(200) NOT NULL,
    category VARCHAR(100),
    unit VARCHAR(20) NOT NULL,
    price DECIMAL(10,2),
    description VARCHAR(500),
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;
```

#### inventory (库存表)
```sql
CREATE TABLE inventory (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL UNIQUE,
    quantity INT NOT NULL DEFAULT 0,
    min_quantity INT NOT NULL DEFAULT 0,
    warehouse_location VARCHAR(100),
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES product(id),
    CHECK (quantity >= 0)  -- 防止负库存
) ENGINE=InnoDB;
```

#### stock_record (进出货记录表)
```sql
CREATE TABLE stock_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    type ENUM('IN', 'OUT') NOT NULL,
    quantity INT NOT NULL,
    before_quantity INT NOT NULL,  -- 操作前库存
    after_quantity INT NOT NULL,   -- 操作后库存
    remark VARCHAR(500),
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES product(id),
    CHECK (quantity > 0)
) ENGINE=InnoDB;
```

**简化说明**:
- ❌ 去掉 `operator` 字段（单用户系统）
- ✅ 保留 `before_quantity` 和 `after_quantity`（用于数据验证）
- ✅ 保留核心约束（CHECK、FOREIGN KEY）

## 8. 简化的并发控制策略

### 原版（复杂）
```java
// 悲观锁
@Select("SELECT * FROM inventory WHERE product_id = #{productId} FOR UPDATE")
Inventory selectForUpdate(Long productId);

// 乐观锁
@Update("UPDATE inventory SET quantity = #{quantity}, version = version + 1
         WHERE product_id = #{productId} AND version = #{version}")
int updateWithVersion(...);
```

### 简化版（简单）
```java
// 普通查询 + 事务
@Select("SELECT * FROM inventory WHERE product_id = #{productId}")
Inventory selectByProductId(Long productId);

@Update("UPDATE inventory SET quantity = #{quantity}
         WHERE product_id = #{productId}")
int updateQuantity(Long productId, Integer quantity);

// Service 层
@Transactional
public void stockOut(Long productId, Integer quantity) {
    Inventory inv = inventoryMapper.selectByProductId(productId);

    if (inv.getQuantity() < quantity) {
        throw new InsufficientStockException();
    }

    int newQuantity = inv.getQuantity() - quantity;
    inventoryMapper.updateQuantity(productId, newQuantity);

    // 插入记录...
}
```

**简化原因**:
- 单用户系统，几乎无并发
- 数据库的 `CHECK (quantity >= 0)` 约束防止负库存
- `@Transactional` 保证操作原子性
- 即使极少数并发情况，事务隔离级别也能保证数据安全

## 9. 数据一致性验证（保留）

虽然简化了并发控制，但数据一致性仍然重要。

### 验证SQL（可手动运行）
```sql
SELECT
    p.product_code,
    p.product_name,
    i.quantity AS current_quantity,
    COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) AS total_in,
    COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0) AS total_out,
    (COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) -
     COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0)) AS calculated_quantity,
    CASE
        WHEN i.quantity = (COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) -
                          COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0))
        THEN '一致 ✓'
        ELSE '不一致 ✗'
    END AS status
FROM product p
INNER JOIN inventory i ON p.id = i.product_id
LEFT JOIN stock_record sr ON p.id = sr.product_id
GROUP BY p.id, p.product_code, p.product_name, i.quantity;
```

**使用场景**:
- 开发阶段测试
- 上线前数据验证
- 发现异常时人工检查
- 无需自动化定时任务

## 10. 简化总结

### 去除的功能
| 功能 | 原因 |
|------|------|
| 用户管理 | 单用户系统 |
| 权限管理 | Root用户全权限 |
| 登录认证 | 无需登录 |
| 悲观锁 (FOR UPDATE) | 低并发 |
| 乐观锁 (version) | 低并发 |
| 定时任务 | 手动验证即可 |
| 缓存机制 | 数据量小 |
| 导出Excel | 暂不需要 |
| 复杂统计 | 暂不需要 |

### 保留的核心
| 功能 | 原因 |
|------|------|
| 数据库事务 | 保证数据一致性 |
| CHECK约束 | 防止负库存 |
| FOREIGN KEY | 引用完整性 |
| before/after字段 | 数据追溯 |
| 一致性公式验证 | 数据可靠性 |

### 技术实现对比

| 项目 | 原版（复杂） | 简化版（简单） |
|------|------------|--------------|
| 并发控制 | 悲观锁 + 乐观锁 | 无锁，依赖事务 |
| 用户系统 | 多用户 + 权限 | 单用户Root |
| 事务隔离 | REPEATABLE_READ | READ_COMMITTED |
| 数据验证 | 定时任务自动 | 手动SQL查询 |
| 缓存 | Redis | 无缓存 |
| 前端 | 复杂交互 | 简单表单 |

### 开发周期估算

- **数据库设计**: 0.5天
- **实体类 + Mapper**: 1天
- **Service业务逻辑**: 2天
- **Controller + 前端**: 2天
- **测试**: 1天
- **总计**: 约6-7个工作日

相比原版减少约50%开发时间。
