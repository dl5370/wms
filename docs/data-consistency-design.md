# 数据一致性保证方案

## 核心原则

**库存一致性公式**:
```
当前库存量 = 初始库存 + Σ(所有入库量) - Σ(所有出库量)
```

## 一、数据库设计保证

### 1.1 表结构设计

#### 库存表 (inventory)
```sql
CREATE TABLE inventory (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    quantity INT NOT NULL DEFAULT 0,           -- 当前库存数量
    min_quantity INT NOT NULL DEFAULT 0,       -- 最低库存预警值
    warehouse_location VARCHAR(100),           -- 仓库位置
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    version INT NOT NULL DEFAULT 0,            -- 乐观锁版本号
    FOREIGN KEY (product_id) REFERENCES product(id),
    UNIQUE KEY uk_product_id (product_id),
    CHECK (quantity >= 0),                     -- 库存不能为负
    CHECK (min_quantity >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_quantity ON inventory(quantity);
```

#### 进出货记录表 (stock_record)
```sql
CREATE TABLE stock_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    type ENUM('IN', 'OUT') NOT NULL,          -- 入库/出库
    quantity INT NOT NULL,                     -- 数量（恒为正数）
    before_quantity INT NOT NULL,              -- 操作前库存
    after_quantity INT NOT NULL,               -- 操作后库存
    operator VARCHAR(50) NOT NULL,             -- 操作人
    remark VARCHAR(500),                       -- 备注
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES product(id),
    CHECK (quantity > 0),                      -- 数量必须大于0
    CHECK (before_quantity >= 0),
    CHECK (after_quantity >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_product_id ON stock_record(product_id);
CREATE INDEX idx_type ON stock_record(type);
CREATE INDEX idx_create_time ON stock_record(create_time);
```

### 1.2 约束说明

| 约束类型 | 说明 | 作用 |
|---------|------|------|
| PRIMARY KEY | 主键约束 | 保证记录唯一性 |
| FOREIGN KEY | 外键约束 | 保证数据引用完整性 |
| UNIQUE KEY | 唯一约束 | 一个商品只有一条库存记录 |
| CHECK | 检查约束 | 库存数量不能为负数 |
| NOT NULL | 非空约束 | 关键字段不能为空 |
| version | 乐观锁 | 防止并发更新冲突 |

## 二、应用层保证机制

### 2.1 Service 层核心代码设计

```java
@Service
@Transactional
public class StockService {

    @Autowired
    private InventoryMapper inventoryMapper;

    @Autowired
    private StockRecordMapper stockRecordMapper;

    /**
     * 入库操作
     * @param productId 商品ID
     * @param quantity 入库数量
     * @param operator 操作人
     * @return 操作结果
     */
    @Transactional(rollbackFor = Exception.class, isolation = Isolation.READ_COMMITTED)
    public StockOperationResult stockIn(Long productId, Integer quantity, String operator) {
        // 1. 参数校验
        if (quantity <= 0) {
            throw new IllegalArgumentException("入库数量必须大于0");
        }

        // 2. 悲观锁：锁定库存记录（防止并发修改）
        Inventory inventory = inventoryMapper.selectByProductIdForUpdate(productId);
        if (inventory == null) {
            throw new BusinessException("库存记录不存在");
        }

        Integer beforeQuantity = inventory.getQuantity();

        // 3. 计算新库存
        Integer afterQuantity = beforeQuantity + quantity;

        // 4. 更新库存
        inventory.setQuantity(afterQuantity);
        inventory.setUpdateTime(new Date());
        int updateCount = inventoryMapper.updateById(inventory);

        if (updateCount != 1) {
            throw new BusinessException("库存更新失败");
        }

        // 5. 记录入库操作
        StockRecord record = new StockRecord();
        record.setProductId(productId);
        record.setType(StockType.IN);
        record.setQuantity(quantity);
        record.setBeforeQuantity(beforeQuantity);
        record.setAfterQuantity(afterQuantity);
        record.setOperator(operator);
        record.setCreateTime(new Date());

        stockRecordMapper.insert(record);

        // 6. 返回结果
        return StockOperationResult.success(beforeQuantity, afterQuantity);
    }

    /**
     * 出库操作
     * @param productId 商品ID
     * @param quantity 出库数量
     * @param operator 操作人
     * @return 操作结果
     */
    @Transactional(rollbackFor = Exception.class, isolation = Isolation.READ_COMMITTED)
    public StockOperationResult stockOut(Long productId, Integer quantity, String operator) {
        // 1. 参数校验
        if (quantity <= 0) {
            throw new IllegalArgumentException("出库数量必须大于0");
        }

        // 2. 悲观锁：锁定库存记录
        Inventory inventory = inventoryMapper.selectByProductIdForUpdate(productId);
        if (inventory == null) {
            throw new BusinessException("库存记录不存在");
        }

        Integer beforeQuantity = inventory.getQuantity();

        // 3. 检查库存是否充足
        if (beforeQuantity < quantity) {
            throw new InsufficientStockException(
                String.format("库存不足，当前库存：%d，需要出库：%d", beforeQuantity, quantity)
            );
        }

        // 4. 计算新库存
        Integer afterQuantity = beforeQuantity - quantity;

        // 5. 更新库存
        inventory.setQuantity(afterQuantity);
        inventory.setUpdateTime(new Date());
        int updateCount = inventoryMapper.updateById(inventory);

        if (updateCount != 1) {
            throw new BusinessException("库存更新失败");
        }

        // 6. 记录出库操作
        StockRecord record = new StockRecord();
        record.setProductId(productId);
        record.setType(StockType.OUT);
        record.setQuantity(quantity);
        record.setBeforeQuantity(beforeQuantity);
        record.setAfterQuantity(afterQuantity);
        record.setOperator(operator);
        record.setCreateTime(new Date());

        stockRecordMapper.insert(record);

        // 7. 检查库存预警
        boolean isLowStock = afterQuantity < inventory.getMinQuantity();

        // 8. 返回结果
        return StockOperationResult.success(beforeQuantity, afterQuantity, isLowStock);
    }

    /**
     * 验证库存数据一致性
     * @param productId 商品ID
     * @return 一致性检查结果
     */
    @Transactional(readOnly = true)
    public ConsistencyCheckResult checkConsistency(Long productId) {
        // 1. 获取当前库存
        Inventory inventory = inventoryMapper.selectByProductId(productId);
        Integer currentQuantity = inventory.getQuantity();

        // 2. 计算理论库存 = Σ入库 - Σ出库
        Integer totalIn = stockRecordMapper.sumQuantityByProductIdAndType(productId, StockType.IN);
        Integer totalOut = stockRecordMapper.sumQuantityByProductIdAndType(productId, StockType.OUT);

        totalIn = (totalIn == null) ? 0 : totalIn;
        totalOut = (totalOut == null) ? 0 : totalOut;

        Integer calculatedQuantity = totalIn - totalOut;

        // 3. 对比验证
        boolean isConsistent = currentQuantity.equals(calculatedQuantity);

        return new ConsistencyCheckResult(
            productId,
            currentQuantity,
            totalIn,
            totalOut,
            calculatedQuantity,
            isConsistent
        );
    }
}
```

### 2.2 Mapper 层关键SQL

```java
@Mapper
public interface InventoryMapper {

    /**
     * 悲观锁查询库存（FOR UPDATE）
     */
    @Select("SELECT * FROM inventory WHERE product_id = #{productId} FOR UPDATE")
    Inventory selectByProductIdForUpdate(@Param("productId") Long productId);

    /**
     * 更新库存
     */
    @Update("UPDATE inventory SET quantity = #{quantity}, update_time = #{updateTime} " +
            "WHERE id = #{id} AND quantity = #{oldQuantity}")
    int updateByIdWithVersion(@Param("id") Long id,
                               @Param("quantity") Integer quantity,
                               @Param("oldQuantity") Integer oldQuantity,
                               @Param("updateTime") Date updateTime);
}

@Mapper
public interface StockRecordMapper {

    /**
     * 插入进出货记录
     */
    @Insert("INSERT INTO stock_record(product_id, type, quantity, before_quantity, " +
            "after_quantity, operator, remark, create_time) " +
            "VALUES(#{productId}, #{type}, #{quantity}, #{beforeQuantity}, " +
            "#{afterQuantity}, #{operator}, #{remark}, #{createTime})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(StockRecord record);

    /**
     * 按类型统计数量
     */
    @Select("SELECT COALESCE(SUM(quantity), 0) FROM stock_record " +
            "WHERE product_id = #{productId} AND type = #{type}")
    Integer sumQuantityByProductIdAndType(@Param("productId") Long productId,
                                           @Param("type") StockType type);

    /**
     * 查询某商品的所有进出货记录
     */
    @Select("SELECT * FROM stock_record WHERE product_id = #{productId} " +
            "ORDER BY create_time DESC")
    List<StockRecord> selectByProductId(@Param("productId") Long productId);
}
```

## 三、并发控制策略

### 3.1 悲观锁 (Pessimistic Locking)

**使用场景**: 进出货操作（高并发写入）

```sql
-- 锁定库存记录，其他事务必须等待
SELECT * FROM inventory WHERE product_id = ? FOR UPDATE;
```

**优点**:
- 完全避免并发冲突
- 数据强一致性
- 适合写多读少场景

**缺点**:
- 性能开销较大
- 可能造成锁等待

### 3.2 乐观锁 (Optimistic Locking)

**使用场景**: 库存预警值设置（低并发场景）

```java
@Update("UPDATE inventory SET min_quantity = #{minQuantity}, version = version + 1 " +
        "WHERE product_id = #{productId} AND version = #{version}")
int updateMinQuantity(@Param("productId") Long productId,
                      @Param("minQuantity") Integer minQuantity,
                      @Param("version") Integer version);
```

**优点**:
- 无锁等待
- 性能较好
- 适合读多写少场景

**缺点**:
- 更新可能失败，需要重试
- 不适合高并发写入

### 3.3 并发策略选择

| 操作类型 | 并发级别 | 推荐策略 | 理由 |
|---------|---------|---------|------|
| 商品入库 | 高 | 悲观锁 | 必须保证数据一致性 |
| 商品出库 | 高 | 悲观锁 | 需要检查库存充足性 |
| 查询库存 | 高 | 无锁 | 读操作不需要锁 |
| 设置预警值 | 低 | 乐观锁 | 冲突概率低 |

## 四、事务管理

### 4.1 事务隔离级别

**推荐使用**: `READ COMMITTED` 或 `REPEATABLE READ`

```java
@Transactional(
    isolation = Isolation.READ_COMMITTED,  // 隔离级别
    propagation = Propagation.REQUIRED,    // 传播行为
    rollbackFor = Exception.class,         // 回滚异常
    timeout = 30                           // 超时时间(秒)
)
public void stockOperation() {
    // 业务逻辑
}
```

### 4.2 事务边界

**原则**: 一次完整的进出货操作包含：
1. 验证商品存在
2. 锁定库存记录
3. 检查业务约束（出库时检查库存充足）
4. 更新库存数量
5. 插入进出货记录
6. 提交事务

**任何步骤失败都会触发回滚，保证原子性**

## 五、数据一致性验证

### 5.1 定时任务验证

```java
@Component
public class ConsistencyCheckTask {

    @Autowired
    private StockService stockService;

    /**
     * 每天凌晨2点执行一致性检查
     */
    @Scheduled(cron = "0 0 2 * * ?")
    public void dailyConsistencyCheck() {
        List<Long> allProductIds = productService.getAllProductIds();

        List<ConsistencyCheckResult> inconsistentProducts = new ArrayList<>();

        for (Long productId : allProductIds) {
            ConsistencyCheckResult result = stockService.checkConsistency(productId);

            if (!result.isConsistent()) {
                inconsistentProducts.add(result);
                log.error("发现数据不一致：商品ID={}, 当前库存={}, 计算库存={}",
                    productId, result.getCurrentQuantity(), result.getCalculatedQuantity());
            }
        }

        if (!inconsistentProducts.isEmpty()) {
            // 发送告警通知
            alertService.sendConsistencyAlert(inconsistentProducts);
        }
    }
}
```

### 5.2 实时验证SQL

```sql
-- 查找库存数据不一致的商品
SELECT
    p.id,
    p.product_code,
    p.product_name,
    i.quantity AS current_quantity,
    (COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) -
     COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0)) AS calculated_quantity,
    (i.quantity - (COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) -
                   COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0))) AS difference
FROM product p
INNER JOIN inventory i ON p.id = i.product_id
LEFT JOIN stock_record sr ON p.id = sr.product_id
GROUP BY p.id, p.product_code, p.product_name, i.quantity
HAVING current_quantity != calculated_quantity;
```

## 六、异常处理

### 6.1 异常类型

```java
// 业务异常基类
public class BusinessException extends RuntimeException {
    public BusinessException(String message) {
        super(message);
    }
}

// 库存不足异常
public class InsufficientStockException extends BusinessException {
    public InsufficientStockException(String message) {
        super(message);
    }
}

// 数据不一致异常
public class DataInconsistencyException extends BusinessException {
    public DataInconsistencyException(String message) {
        super(message);
    }
}
```

### 6.2 全局异常处理

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(InsufficientStockException.class)
    public ResponseEntity<ErrorResponse> handleInsufficientStock(InsufficientStockException e) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
            .body(new ErrorResponse("INSUFFICIENT_STOCK", e.getMessage()));
    }

    @ExceptionHandler(DataInconsistencyException.class)
    public ResponseEntity<ErrorResponse> handleDataInconsistency(DataInconsistencyException e) {
        // 记录严重错误日志
        log.error("数据一致性错误", e);
        // 发送告警
        alertService.sendAlert("数据一致性错误: " + e.getMessage());

        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
            .body(new ErrorResponse("DATA_INCONSISTENCY", "系统数据异常，请联系管理员"));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorResponse> handleGeneralException(Exception e) {
        log.error("系统异常", e);
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
            .body(new ErrorResponse("INTERNAL_ERROR", "系统错误"));
    }
}
```

## 七、性能优化

### 7.1 索引优化

```sql
-- 库存表索引
CREATE INDEX idx_product_id ON inventory(product_id);
CREATE INDEX idx_quantity ON inventory(quantity);

-- 进出货记录表索引
CREATE INDEX idx_product_id ON stock_record(product_id);
CREATE INDEX idx_type ON stock_record(type);
CREATE INDEX idx_create_time ON stock_record(create_time);
CREATE INDEX idx_product_type ON stock_record(product_id, type);
```

### 7.2 缓存策略

```java
@Service
public class InventoryService {

    @Autowired
    private RedisTemplate<String, Integer> redisTemplate;

    private static final String CACHE_KEY_PREFIX = "inventory:";

    /**
     * 查询库存（带缓存）
     */
    public Integer getInventoryQuantity(Long productId) {
        String cacheKey = CACHE_KEY_PREFIX + productId;

        // 1. 尝试从缓存获取
        Integer quantity = redisTemplate.opsForValue().get(cacheKey);

        if (quantity != null) {
            return quantity;
        }

        // 2. 缓存未命中，查询数据库
        Inventory inventory = inventoryMapper.selectByProductId(productId);
        if (inventory != null) {
            quantity = inventory.getQuantity();

            // 3. 写入缓存，设置过期时间
            redisTemplate.opsForValue().set(cacheKey, quantity, 10, TimeUnit.MINUTES);
        }

        return quantity;
    }

    /**
     * 进出货后清除缓存
     */
    public void clearCache(Long productId) {
        String cacheKey = CACHE_KEY_PREFIX + productId;
        redisTemplate.delete(cacheKey);
    }
}
```

**注意**: 缓存只用于读取，写操作必须直接操作数据库并清除缓存。

## 八、总结

### 数据一致性保证的多层防护

1. **数据库层**: 约束、外键、事务、锁
2. **应用层**: 业务校验、原子操作、异常处理
3. **监控层**: 定时验证、实时告警
4. **架构层**: 单一数据源、避免分布式事务

### 核心要点

- 使用数据库事务保证 ACID 特性
- 悲观锁防止并发冲突
- 记录操作前后的库存快照
- stock_record 表只允许插入，禁止修改和删除
- 定期运行一致性验证任务
- 发现异常立即告警

### 数学公式验证

```
∀ product_id ∈ Products:
  inventory.quantity(product_id) =
    SUM(stock_record.quantity WHERE type='IN' AND product_id=product_id) -
    SUM(stock_record.quantity WHERE type='OUT' AND product_id=product_id)
```

这个公式必须在任何时刻都成立，否则说明数据不一致。
