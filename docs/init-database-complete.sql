-- ============================================
-- WMS 数据库初始化脚本（完整版）
-- 包含：创建数据库 + 创建表 + 插入测试数据
-- ============================================

-- 1. 创建数据库
DROP DATABASE IF EXISTS wms;
CREATE DATABASE wms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE wms;

-- 2. 创建商品表
CREATE TABLE product (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_code    VARCHAR(50)  NOT NULL UNIQUE COMMENT '商品编号（唯一）',
    product_name    VARCHAR(200) NOT NULL        COMMENT '商品名称',
    category        VARCHAR(100)                 COMMENT '商品分类',
    unit            VARCHAR(20)  NOT NULL        COMMENT '计量单位（个/箱/kg等）',
    price           DECIMAL(10,2)                COMMENT '单价',
    description     VARCHAR(500)                 COMMENT '商品描述',
    create_time     TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_product_code (product_code),
    INDEX idx_product_name (product_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品表';

-- 3. 创建库存表
CREATE TABLE inventory (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_id          BIGINT NOT NULL UNIQUE COMMENT '商品ID (无外键约束)',
    quantity            INT NOT NULL DEFAULT 0 COMMENT '当前库存数量',
    min_quantity        INT NOT NULL DEFAULT 0 COMMENT '最低库存预警值',
    warehouse_location  VARCHAR(100)           COMMENT '仓库位置',
    update_time         TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    CHECK (quantity >= 0),
    CHECK (min_quantity >= 0),
    INDEX idx_product_id (product_id),
    INDEX idx_quantity (quantity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库存表-无外键';

-- 4. 创建进出货记录表
CREATE TABLE stock_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_id          BIGINT NOT NULL COMMENT '商品ID (无外键约束)',
    type                ENUM('IN', 'OUT') NOT NULL COMMENT '操作类型: IN=入库 OUT=出库',
    quantity            INT NOT NULL               COMMENT '操作数量',
    before_quantity     INT NOT NULL COMMENT '操作前库存数量',
    after_quantity      INT NOT NULL COMMENT '操作后库存数量',
    remark              VARCHAR(500)     COMMENT '备注信息',
    create_time         TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    CHECK (quantity > 0),
    CHECK (before_quantity >= 0),
    CHECK (after_quantity >= 0),
    INDEX idx_product_id (product_id),
    INDEX idx_type (type),
    INDEX idx_create_time (create_time),
    INDEX idx_product_type (product_id, type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='进出货记录表-无外键';

-- ============================================
-- 插入测试数据（可选）
-- ============================================

-- 插入测试商品
INSERT INTO product (product_code, product_name, category, unit, price, description) VALUES
('P001', '笔记本电脑', '电子产品', '台', 5999.00, 'ThinkPad X1 Carbon'),
('P002', '无线鼠标', '电子产品', '个', 99.00, '罗技M590'),
('P003', '机械键盘', '电子产品', '个', 399.00, 'Cherry MX轴'),
('P004', 'USB数据线', '配件', '根', 29.00, 'Type-C 1米'),
('P005', '显示器', '电子产品', '台', 1899.00, '27寸2K显示器');

-- 初始化库存（全部为0，需要通过入库操作增加）
INSERT INTO inventory (product_id, quantity, min_quantity, warehouse_location) VALUES
(1, 0, 10, 'A区货架'),
(2, 0, 20, 'A区货架'),
(3, 0, 15, 'B区货架'),
(4, 0, 50, 'C区货架'),
(5, 0, 5, 'A区货架');

-- ============================================
-- 验证数据
-- ============================================

SELECT '========== 数据库创建成功 ==========' AS '';
SELECT DATABASE() AS '当前数据库';

SELECT '========== 商品表数据 ==========' AS '';
SELECT * FROM product;

SELECT '========== 库存表数据 ==========' AS '';
SELECT
    i.id,
    p.product_code,
    p.product_name,
    i.quantity AS '当前库存',
    i.min_quantity AS '预警值',
    i.warehouse_location AS '仓库位置'
FROM inventory i
INNER JOIN product p ON i.product_id = p.id;

SELECT '========== 进出货记录 ==========' AS '';
SELECT COUNT(*) AS '记录总数' FROM stock_record;

SELECT '========== 初始化完成 ==========' AS '';
