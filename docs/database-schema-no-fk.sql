-- 库存管理系统数据库设计 (无外键版本)
-- 说明: 为了便于维护，不使用外键约束，数据完整性由业务代码保证

-- 创建数据库
CREATE DATABASE IF NOT EXISTS wms_db DEFAULT CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE wms_db;

-- ============================================
-- 1. 商品表 (product)
-- 说明: 存储商品基本信息
-- ============================================
CREATE TABLE product (
    -- 主键
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',

    -- 商品基本信息
    product_code    VARCHAR(50)  NOT NULL UNIQUE COMMENT '商品编号（唯一）',
    product_name    VARCHAR(200) NOT NULL        COMMENT '商品名称',
    category        VARCHAR(100)                 COMMENT '商品分类',
    unit            VARCHAR(20)  NOT NULL        COMMENT '计量单位（个/箱/kg等）',
    price           DECIMAL(10,2)                COMMENT '单价',
    description     VARCHAR(500)                 COMMENT '商品描述',

    -- 时间戳
    create_time     TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                              ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',

    -- 索引
    INDEX idx_product_code (product_code),
    INDEX idx_product_name (product_name)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品表';

-- ============================================
-- 2. 库存表 (inventory)
-- 说明: 存储商品库存信息，通过product_id关联商品
-- 重要: 无外键约束，由业务代码保证数据完整性
-- ============================================
CREATE TABLE inventory (
    -- 主键
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',

    -- 关联字段（无外键）
    product_id          BIGINT NOT NULL UNIQUE COMMENT '商品ID (无外键约束)',

    -- 库存信息
    quantity            INT NOT NULL DEFAULT 0 COMMENT '当前库存数量',
    min_quantity        INT NOT NULL DEFAULT 0 COMMENT '最低库存预警值',
    warehouse_location  VARCHAR(100)           COMMENT '仓库位置',

    -- 时间戳
    update_time         TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                                  ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',

    -- 约束: 防止负库存
    CHECK (quantity >= 0),
    CHECK (min_quantity >= 0),

    -- 索引（非外键）
    INDEX idx_product_id (product_id),
    INDEX idx_quantity (quantity)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库存表-无外键';

-- ============================================
-- 3. 进出货记录表 (stock_record)
-- 说明: 记录所有进出货操作，用于数据审计和追溯
-- 重要:
--   1. 无外键约束，由业务代码保证数据完整性
--   2. 只允许INSERT，禁止UPDATE/DELETE
--   3. 记录操作前后库存，便于数据验证
-- ============================================
CREATE TABLE stock_record (
    -- 主键
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',

    -- 关联字段（无外键）
    product_id          BIGINT NOT NULL COMMENT '商品ID (无外键约束)',

    -- 操作信息
    type                ENUM('IN', 'OUT') NOT NULL COMMENT '操作类型: IN=入库 OUT=出库',
    quantity            INT NOT NULL               COMMENT '操作数量',

    -- 审计字段（用于数据验证）
    before_quantity     INT NOT NULL COMMENT '操作前库存数量',
    after_quantity      INT NOT NULL COMMENT '操作后库存数量',

    -- 备注和时间
    remark              VARCHAR(500)     COMMENT '备注信息',
    create_time         TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',

    -- 约束: 保证数据合法性
    CHECK (quantity > 0),            -- 操作数量必须大于0
    CHECK (before_quantity >= 0),    -- 操作前库存不能为负
    CHECK (after_quantity >= 0),     -- 操作后库存不能为负

    -- 索引（非外键）
    INDEX idx_product_id (product_id),
    INDEX idx_type (type),
    INDEX idx_create_time (create_time),
    INDEX idx_product_type (product_id, type)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='进出货记录表-无外键';

-- ============================================
-- 说明：为什么不使用外键？
-- ============================================
-- 优点:
-- 1. 提高性能：避免外键检查开销
-- 2. 便于维护：删除/修改数据更灵活
-- 3. 避免死锁：减少锁竞争
-- 4. 便于数据迁移和分库分表
-- 5. 降低数据库耦合度
--
-- 需要注意的地方:
-- 1. 在 Service 层严格检查 product_id 是否存在
-- 2. 删除商品前，必须检查是否有关联的库存和记录
-- 3. 定期运行数据一致性检查SQL
-- ============================================

-- ============================================
-- 数据完整性验证SQL
-- ============================================

-- 1. 检查是否存在无效的 product_id (库存表)
-- 应该返回空结果
SELECT i.id, i.product_id, '库存表中的商品ID不存在' AS issue
FROM inventory i
WHERE NOT EXISTS (SELECT 1 FROM product p WHERE p.id = i.product_id);

-- 2. 检查是否存在无效的 product_id (记录表)
-- 应该返回空结果
SELECT sr.id, sr.product_id, '记录表中的商品ID不存在' AS issue
FROM stock_record sr
WHERE NOT EXISTS (SELECT 1 FROM product p WHERE p.id = sr.product_id);

-- 3. 检查是否存在负库存
-- 应该返回空结果
SELECT id, product_id, quantity, '库存为负数' AS issue
FROM inventory
WHERE quantity < 0;

-- ============================================
-- 4. 数据一致性验证 - 全局检查（所有商品）
-- ============================================
-- 说明: 检查所有商品的库存一致性
-- status 列应该全部显示 '一致'
SELECT
    p.id,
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
        THEN '✓ 一致'
        ELSE '✗ 不一致'
    END AS status
FROM product p
LEFT JOIN inventory i ON p.id = i.product_id
LEFT JOIN stock_record sr ON p.id = sr.product_id
GROUP BY p.id, p.product_code, p.product_name, i.quantity;

-- ============================================
-- 5. 数据一致性验证 - 单个商品（按商品ID）
-- ============================================
-- 说明: 检查指定商品的库存一致性，包含详细的进出货明细
-- 使用方法: 将 @product_id 替换为实际的商品ID

-- 5.1 设置要检查的商品ID（示例：ID=1）
SET @product_id = 1;

-- 5.2 查询该商品的完整信息和一致性验证
SELECT
    p.id AS product_id,
    p.product_code,
    p.product_name,
    p.unit,
    i.quantity AS current_quantity,
    i.min_quantity AS min_alert_quantity,
    COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) AS total_in,
    COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0) AS total_out,
    (COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) -
     COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0)) AS calculated_quantity,
    CASE
        WHEN i.quantity = (COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) -
                          COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0))
        THEN '✓ 一致'
        ELSE '✗ 不一致'
    END AS status,
    CASE
        WHEN i.quantity < i.min_quantity THEN '⚠️ 低于预警值'
        ELSE '✓ 正常'
    END AS stock_alert
FROM product p
LEFT JOIN inventory i ON p.id = i.product_id
LEFT JOIN stock_record sr ON p.id = sr.product_id
WHERE p.id = @product_id
GROUP BY p.id, p.product_code, p.product_name, p.unit, i.quantity, i.min_quantity;

-- 5.3 查询该商品的所有进出货记录明细（按时间倒序）
SELECT
    sr.id AS record_id,
    sr.type AS operation_type,
    sr.quantity AS operation_quantity,
    sr.before_quantity,
    sr.after_quantity,
    sr.remark,
    sr.create_time,
    CASE
        WHEN sr.after_quantity - sr.before_quantity = sr.quantity AND sr.type = 'IN'
        THEN '✓ 计算正确'
        WHEN sr.before_quantity - sr.after_quantity = sr.quantity AND sr.type = 'OUT'
        THEN '✓ 计算正确'
        ELSE '✗ 计算异常'
    END AS record_validation
FROM stock_record sr
WHERE sr.product_id = @product_id
ORDER BY sr.create_time DESC;

-- ============================================
-- 6. 数据一致性验证 - 单个商品（按商品编号）
-- ============================================
-- 说明: 通过商品编号查询，更便于业务使用
-- 使用方法: 将 @product_code 替换为实际的商品编号

-- 6.1 设置要检查的商品编号（示例：P001）
SET @product_code = 'P001';

-- 6.2 查询该商品的完整信息和一致性验证
SELECT
    p.id AS product_id,
    p.product_code,
    p.product_name,
    p.unit,
    p.price,
    i.quantity AS current_quantity,
    i.min_quantity AS min_alert_quantity,
    i.warehouse_location,
    COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) AS total_in,
    COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0) AS total_out,
    (COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) -
     COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0)) AS calculated_quantity,
    CASE
        WHEN i.quantity = (COALESCE(SUM(CASE WHEN sr.type = 'IN' THEN sr.quantity ELSE 0 END), 0) -
                          COALESCE(SUM(CASE WHEN sr.type = 'OUT' THEN sr.quantity ELSE 0 END), 0))
        THEN '✓ 一致'
        ELSE '✗ 不一致'
    END AS status,
    CASE
        WHEN i.quantity < i.min_quantity THEN '⚠️ 低于预警值'
        ELSE '✓ 正常'
    END AS stock_alert,
    COUNT(sr.id) AS total_records
FROM product p
LEFT JOIN inventory i ON p.id = i.product_id
LEFT JOIN stock_record sr ON p.id = sr.product_id
WHERE p.product_code = @product_code
GROUP BY p.id, p.product_code, p.product_name, p.unit, p.price,
         i.quantity, i.min_quantity, i.warehouse_location;

-- 6.3 查询该商品的所有进出货记录明细（按时间倒序）
SELECT
    sr.id AS record_id,
    sr.type AS operation_type,
    sr.quantity AS operation_quantity,
    sr.before_quantity,
    sr.after_quantity,
    sr.remark,
    sr.create_time,
    CASE
        WHEN sr.after_quantity - sr.before_quantity = sr.quantity AND sr.type = 'IN'
        THEN '✓ 入库计算正确'
        WHEN sr.before_quantity - sr.after_quantity = sr.quantity AND sr.type = 'OUT'
        THEN '✓ 出库计算正确'
        ELSE '✗ 计算异常'
    END AS record_validation
FROM stock_record sr
INNER JOIN product p ON sr.product_id = p.id
WHERE p.product_code = @product_code
ORDER BY sr.create_time DESC;

-- ============================================
-- 测试数据（可选）
-- ============================================

-- 插入测试商品
INSERT INTO product (product_code, product_name, category, unit, price, description)
VALUES
    ('P001', '笔记本电脑', '电子产品', '台', 5999.00, 'ThinkPad X1 Carbon'),
    ('P002', '无线鼠标', '电子配件', '个', 99.00, '罗技MX Master 3'),
    ('P003', '机械键盘', '电子配件', '个', 599.00, 'Cherry MX轴'),
    ('P004', 'USB数据线', '电子配件', '条', 19.90, 'Type-C 快充线'),
    ('P005', '显示器', '电子产品', '台', 1999.00, '27寸 4K显示器');

-- 初始化库存（库存为0）
INSERT INTO inventory (product_id, quantity, min_quantity, warehouse_location)
SELECT id, 0, 10, 'A区货架' FROM product;

-- 测试入库操作（需要通过应用程序执行，这里仅作示例）
-- 例如: 笔记本电脑入库 50 台
-- UPDATE inventory SET quantity = 50 WHERE product_id = 1;
-- INSERT INTO stock_record (product_id, type, quantity, before_quantity, after_quantity, remark)
-- VALUES (1, 'IN', 50, 0, 50, '首次进货');

-- ============================================
-- 维护建议
-- ============================================
-- 1. 定期（每周/每月）运行上述验证SQL，检查数据完整性
-- 2. 在删除商品前，务必先检查并清理关联的库存和记录
-- 3. 在 Service 层实现以下业务规则:
--    - 添加库存/记录前，验证 product_id 存在
--    - 删除商品前，验证无关联的库存和记录
--    - 更新商品ID时，同步更新关联表（或禁止更新ID）
-- 4. 考虑使用数据库触发器作为额外保护层（可选）
