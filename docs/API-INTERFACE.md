# 库存管理系统 (WMS) - API接口文档

**版本**: v1.0
**日期**: 2025-12-19
**说明**: 所有接口均使用POST方法，基于RESTful风格设计

---

## 目录

- [1. 商品管理接口](#1-商品管理接口)
  - [1.1 添加商品](#11-添加商品)
  - [1.2 查询商品列表](#12-查询商品列表)
  - [1.3 修改商品信息](#13-修改商品信息)
  - [1.4 删除商品](#14-删除商品)
- [2. 库存管理接口](#2-库存管理接口)
  - [2.1 查看库存列表](#21-查看库存列表)
  - [2.2 查看库存详情](#22-查看库存详情)
  - [2.3 设置库存预警值](#23-设置库存预警值)
- [3. 进出货管理接口](#3-进出货管理接口)
  - [3.1 商品入库](#31-商品入库)
  - [3.2 商品出库](#32-商品出库)
  - [3.3 查询进出货记录](#33-查询进出货记录)
  - [3.4 按条件筛选记录](#34-按条件筛选记录)
- [4. 通用响应格式](#4-通用响应格式)
- [5. 错误码说明](#5-错误码说明)

---

## 1. 商品管理接口

### 1.1 添加商品

**接口地址**: `/api/product/add`
**请求方法**: `POST`
**接口描述**: 添加新的商品信息

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| productCode | String | 是 | 商品编号（唯一） | "P001" |
| productName | String | 是 | 商品名称 | "笔记本电脑" |
| category | String | 否 | 商品分类 | "电子产品" |
| unit | String | 是 | 计量单位 | "台" |
| price | BigDecimal | 否 | 单价 | 5999.00 |
| description | String | 否 | 商品描述 | "ThinkPad X1 Carbon" |

#### 请求示例

```json
{
  "productCode": "P001",
  "productName": "笔记本电脑",
  "category": "电子产品",
  "unit": "台",
  "price": 5999.00,
  "description": "ThinkPad X1 Carbon"
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "添加成功",
  "data": {
    "id": 1,
    "productCode": "P001",
    "productName": "笔记本电脑",
    "category": "电子产品",
    "unit": "台",
    "price": 5999.00,
    "description": "ThinkPad X1 Carbon",
    "createTime": "2025-12-19 10:00:00",
    "updateTime": "2025-12-19 10:00:00"
  }
}
```

---

### 1.2 查询商品列表

**接口地址**: `/api/product/list`
**请求方法**: `POST`
**接口描述**: 分页查询商品列表，支持按商品编号、名称、分类筛选

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| pageNum | Integer | 否 | 页码（默认1） | 1 |
| pageSize | Integer | 否 | 每页数量（默认10） | 10 |
| productCode | String | 否 | 商品编号（模糊查询） | "P001" |
| productName | String | 否 | 商品名称（模糊查询） | "笔记本" |
| category | String | 否 | 商品分类 | "电子产品" |

#### 请求示例

```json
{
  "pageNum": 1,
  "pageSize": 10,
  "productName": "笔记本"
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "total": 1,
    "pageNum": 1,
    "pageSize": 10,
    "pages": 1,
    "list": [
      {
        "id": 1,
        "productCode": "P001",
        "productName": "笔记本电脑",
        "category": "电子产品",
        "unit": "台",
        "price": 5999.00,
        "description": "ThinkPad X1 Carbon",
        "createTime": "2025-12-19 10:00:00",
        "updateTime": "2025-12-19 10:00:00"
      }
    ]
  }
}
```

---

### 1.3 修改商品信息

**接口地址**: `/api/product/update`
**请求方法**: `POST`
**接口描述**: 修改商品信息（商品编号不可修改）

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| id | Long | 是 | 商品ID | 1 |
| productName | String | 否 | 商品名称 | "联想笔记本电脑" |
| category | String | 否 | 商品分类 | "电子产品" |
| unit | String | 否 | 计量单位 | "台" |
| price | BigDecimal | 否 | 单价 | 6299.00 |
| description | String | 否 | 商品描述 | "ThinkPad X1 Carbon Gen 11" |

#### 请求示例

```json
{
  "id": 1,
  "productName": "联想笔记本电脑",
  "price": 6299.00,
  "description": "ThinkPad X1 Carbon Gen 11"
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "修改成功",
  "data": {
    "id": 1,
    "productCode": "P001",
    "productName": "联想笔记本电脑",
    "category": "电子产品",
    "unit": "台",
    "price": 6299.00,
    "description": "ThinkPad X1 Carbon Gen 11",
    "createTime": "2025-12-19 10:00:00",
    "updateTime": "2025-12-19 11:30:00"
  }
}
```

---

### 1.4 删除商品

**接口地址**: `/api/product/delete`
**请求方法**: `POST`
**接口描述**: 删除商品（需检查是否有库存和进出货记录）

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| id | Long | 是 | 商品ID | 1 |

#### 请求示例

```json
{
  "id": 1
}
```

#### 响应示例（成功）

```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

#### 响应示例（失败 - 有库存）

```json
{
  "code": 400,
  "message": "该商品有库存，无法删除",
  "data": {
    "productId": 1,
    "currentQuantity": 50
  }
}
```

#### 响应示例（失败 - 有记录）

```json
{
  "code": 400,
  "message": "该商品有进出货记录，无法删除",
  "data": {
    "productId": 1,
    "recordCount": 10
  }
}
```

---

## 2. 库存管理接口

### 2.1 查看库存列表

**接口地址**: `/api/inventory/list`
**请求方法**: `POST`
**接口描述**: 分页查询库存列表，支持按商品编号、名称筛选，支持按库存预警筛选

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| pageNum | Integer | 否 | 页码（默认1） | 1 |
| pageSize | Integer | 否 | 每页数量（默认10） | 10 |
| productCode | String | 否 | 商品编号（模糊查询） | "P001" |
| productName | String | 否 | 商品名称（模糊查询） | "笔记本" |
| lowStock | Boolean | 否 | 是否只显示低库存（低于预警值） | true |

#### 请求示例

```json
{
  "pageNum": 1,
  "pageSize": 10,
  "lowStock": true
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "total": 2,
    "pageNum": 1,
    "pageSize": 10,
    "pages": 1,
    "list": [
      {
        "id": 1,
        "productId": 1,
        "productCode": "P001",
        "productName": "笔记本电脑",
        "unit": "台",
        "quantity": 8,
        "minQuantity": 10,
        "warehouseLocation": "A区货架",
        "alertStatus": "低于预警值",
        "updateTime": "2025-12-19 14:30:00"
      },
      {
        "id": 2,
        "productId": 2,
        "productCode": "P002",
        "productName": "无线鼠标",
        "unit": "个",
        "quantity": 5,
        "minQuantity": 10,
        "warehouseLocation": "A区货架",
        "alertStatus": "低于预警值",
        "updateTime": "2025-12-19 15:00:00"
      }
    ]
  }
}
```

---

### 2.2 查看库存详情

**接口地址**: `/api/inventory/detail`
**请求方法**: `POST`
**接口描述**: 查看指定商品的库存详情，包含数据一致性验证

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| productId | Long | 是 | 商品ID | 1 |

#### 请求示例

```json
{
  "productId": 1
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "productId": 1,
    "productCode": "P001",
    "productName": "笔记本电脑",
    "unit": "台",
    "price": 5999.00,
    "quantity": 50,
    "minQuantity": 10,
    "warehouseLocation": "A区货架",
    "totalIn": 100,
    "totalOut": 50,
    "calculatedQuantity": 50,
    "consistencyStatus": "一致",
    "alertStatus": "正常",
    "updateTime": "2025-12-19 14:30:00"
  }
}
```

---

### 2.3 设置库存预警值

**接口地址**: `/api/inventory/setMinQuantity`
**请求方法**: `POST`
**接口描述**: 设置商品的最低库存预警值

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| productId | Long | 是 | 商品ID | 1 |
| minQuantity | Integer | 是 | 最低库存预警值 | 20 |

#### 请求示例

```json
{
  "productId": 1,
  "minQuantity": 20
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "设置成功",
  "data": {
    "productId": 1,
    "productCode": "P001",
    "productName": "笔记本电脑",
    "quantity": 50,
    "minQuantity": 20,
    "alertStatus": "正常",
    "updateTime": "2025-12-19 15:30:00"
  }
}
```

---

## 3. 进出货管理接口

### 3.1 商品入库

**接口地址**: `/api/stock/in`
**请求方法**: `POST`
**接口描述**: 商品入库操作，自动增加库存并生成入库记录

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| productId | Long | 是 | 商品ID | 1 |
| quantity | Integer | 是 | 入库数量（必须>0） | 50 |
| remark | String | 否 | 备注信息 | "首次进货" |

#### 请求示例

```json
{
  "productId": 1,
  "quantity": 50,
  "remark": "首次进货"
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "入库成功",
  "data": {
    "recordId": 1,
    "productId": 1,
    "productCode": "P001",
    "productName": "笔记本电脑",
    "type": "IN",
    "quantity": 50,
    "beforeQuantity": 0,
    "afterQuantity": 50,
    "remark": "首次进货",
    "createTime": "2025-12-19 10:30:00"
  }
}
```

---

### 3.2 商品出库

**接口地址**: `/api/stock/out`
**请求方法**: `POST`
**接口描述**: 商品出库操作，自动减少库存并生成出库记录，检查库存充足性和预警状态

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| productId | Long | 是 | 商品ID | 1 |
| quantity | Integer | 是 | 出库数量（必须>0） | 30 |
| remark | String | 否 | 备注信息 | "销售出库" |

#### 请求示例

```json
{
  "productId": 1,
  "quantity": 30,
  "remark": "销售出库"
}
```

#### 响应示例（成功 - 无预警）

```json
{
  "code": 200,
  "message": "出库成功",
  "data": {
    "recordId": 2,
    "productId": 1,
    "productCode": "P001",
    "productName": "笔记本电脑",
    "type": "OUT",
    "quantity": 30,
    "beforeQuantity": 50,
    "afterQuantity": 20,
    "remark": "销售出库",
    "createTime": "2025-12-19 11:00:00",
    "alertStatus": "正常"
  }
}
```

#### 响应示例（成功 - 有预警）

```json
{
  "code": 200,
  "message": "出库成功，库存低于预警值",
  "data": {
    "recordId": 3,
    "productId": 1,
    "productCode": "P001",
    "productName": "笔记本电脑",
    "type": "OUT",
    "quantity": 15,
    "beforeQuantity": 20,
    "afterQuantity": 5,
    "remark": "销售出库",
    "createTime": "2025-12-19 14:00:00",
    "alertStatus": "低于预警值",
    "minQuantity": 10
  }
}
```

#### 响应示例（失败 - 库存不足）

```json
{
  "code": 400,
  "message": "库存不足，当前库存: 5，需要出库: 30",
  "data": {
    "productId": 1,
    "currentQuantity": 5,
    "requestQuantity": 30
  }
}
```

---

### 3.3 查询进出货记录

**接口地址**: `/api/stock/records`
**请求方法**: `POST`
**接口描述**: 分页查询进出货记录

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| pageNum | Integer | 否 | 页码（默认1） | 1 |
| pageSize | Integer | 否 | 每页数量（默认10） | 10 |

#### 请求示例

```json
{
  "pageNum": 1,
  "pageSize": 10
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "total": 3,
    "pageNum": 1,
    "pageSize": 10,
    "pages": 1,
    "list": [
      {
        "id": 3,
        "productId": 1,
        "productCode": "P001",
        "productName": "笔记本电脑",
        "type": "OUT",
        "quantity": 15,
        "beforeQuantity": 20,
        "afterQuantity": 5,
        "remark": "销售出库",
        "createTime": "2025-12-19 14:00:00"
      },
      {
        "id": 2,
        "productId": 1,
        "productCode": "P001",
        "productName": "笔记本电脑",
        "type": "OUT",
        "quantity": 30,
        "beforeQuantity": 50,
        "afterQuantity": 20,
        "remark": "销售出库",
        "createTime": "2025-12-19 11:00:00"
      },
      {
        "id": 1,
        "productId": 1,
        "productCode": "P001",
        "productName": "笔记本电脑",
        "type": "IN",
        "quantity": 50,
        "beforeQuantity": 0,
        "afterQuantity": 50,
        "remark": "首次进货",
        "createTime": "2025-12-19 10:30:00"
      }
    ]
  }
}
```

---

### 3.4 按条件筛选记录

**接口地址**: `/api/stock/records/filter`
**请求方法**: `POST`
**接口描述**: 按条件筛选进出货记录，支持按商品、操作类型、时间范围筛选

#### 请求参数

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|--------|------|------|------|------|
| pageNum | Integer | 否 | 页码（默认1） | 1 |
| pageSize | Integer | 否 | 每页数量（默认10） | 10 |
| productId | Long | 否 | 商品ID | 1 |
| productCode | String | 否 | 商品编号 | "P001" |
| type | String | 否 | 操作类型（IN/OUT） | "OUT" |
| startTime | String | 否 | 开始时间（yyyy-MM-dd HH:mm:ss） | "2025-12-19 00:00:00" |
| endTime | String | 否 | 结束时间（yyyy-MM-dd HH:mm:ss） | "2025-12-19 23:59:59" |

#### 请求示例

```json
{
  "pageNum": 1,
  "pageSize": 10,
  "productCode": "P001",
  "type": "OUT",
  "startTime": "2025-12-19 00:00:00",
  "endTime": "2025-12-19 23:59:59"
}
```

#### 响应示例

```json
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "total": 2,
    "pageNum": 1,
    "pageSize": 10,
    "pages": 1,
    "list": [
      {
        "id": 3,
        "productId": 1,
        "productCode": "P001",
        "productName": "笔记本电脑",
        "type": "OUT",
        "quantity": 15,
        "beforeQuantity": 20,
        "afterQuantity": 5,
        "remark": "销售出库",
        "createTime": "2025-12-19 14:00:00"
      },
      {
        "id": 2,
        "productId": 1,
        "productCode": "P001",
        "productName": "笔记本电脑",
        "type": "OUT",
        "quantity": 30,
        "beforeQuantity": 50,
        "afterQuantity": 20,
        "remark": "销售出库",
        "createTime": "2025-12-19 11:00:00"
      }
    ]
  }
}
```

---

## 4. 通用响应格式

所有接口统一使用以下响应格式：

```json
{
  "code": 200,
  "message": "操作成功",
  "data": {}
}
```

### 响应字段说明

| 字段名 | 类型 | 说明 |
|--------|------|------|
| code | Integer | 响应状态码（200=成功，其他为错误码） |
| message | String | 响应消息 |
| data | Object/Array/null | 响应数据，可能为对象、数组或null |

---

## 5. 错误码说明

| 错误码 | 说明 | 示例场景 |
|--------|------|----------|
| 200 | 成功 | 操作成功 |
| 400 | 请求参数错误 | 必填参数缺失、参数格式错误 |
| 404 | 资源不存在 | 商品ID不存在 |
| 409 | 资源冲突 | 商品编号重复 |
| 422 | 业务逻辑错误 | 库存不足、有库存无法删除等 |
| 500 | 服务器内部错误 | 数据库异常、未知错误 |

### 常见错误响应示例

#### 参数错误

```json
{
  "code": 400,
  "message": "参数错误: productCode不能为空",
  "data": null
}
```

#### 资源不存在

```json
{
  "code": 404,
  "message": "商品不存在，ID: 999",
  "data": null
}
```

#### 商品编号重复

```json
{
  "code": 409,
  "message": "商品编号已存在: P001",
  "data": {
    "existingProductId": 1
  }
}
```

#### 业务逻辑错误

```json
{
  "code": 422,
  "message": "库存不足，当前库存: 5，需要出库: 30",
  "data": {
    "productId": 1,
    "currentQuantity": 5,
    "requestQuantity": 30
  }
}
```

---

## 附录

### A. 数据类型说明

- **String**: 字符串类型
- **Integer**: 整数类型
- **Long**: 长整型（用于ID）
- **BigDecimal**: 高精度数值类型（用于价格、金额）
- **Boolean**: 布尔类型（true/false）

### B. 时间格式

所有时间字段统一使用格式：`yyyy-MM-dd HH:mm:ss`

示例：`2025-12-19 10:30:00`

### C. 分页参数说明

- **pageNum**: 页码，从1开始
- **pageSize**: 每页数量
- **total**: 总记录数
- **pages**: 总页数

### D. 接口调用示例（cURL）

```bash
# 添加商品
curl -X POST http://localhost:8080/api/product/add \
  -H "Content-Type: application/json" \
  -d '{
    "productCode": "P001",
    "productName": "笔记本电脑",
    "category": "电子产品",
    "unit": "台",
    "price": 5999.00,
    "description": "ThinkPad X1 Carbon"
  }'

# 商品入库
curl -X POST http://localhost:8080/api/stock/in \
  -H "Content-Type: application/json" \
  -d '{
    "productId": 1,
    "quantity": 50,
    "remark": "首次进货"
  }'

# 商品出库
curl -X POST http://localhost:8080/api/stock/out \
  -H "Content-Type: application/json" \
  -d '{
    "productId": 1,
    "quantity": 30,
    "remark": "销售出库"
  }'
```

---

**文档版本**: v1.0
**最后更新**: 2025-12-19
**维护者**: WMS开发团队
