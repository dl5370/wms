import request from '@/utils/request'

// 商品管理API
export const productApi = {
  // 添加商品
  add(data) {
    return request.post('/product/add', data)
  },

  // 查询商品列表
  list(data) {
    return request.post('/product/list', data)
  },

  // 修改商品
  update(data) {
    return request.post('/product/update', data)
  },

  // 删除商品
  delete(data) {
    return request.post('/product/delete', data)
  }
}

// 库存管理API
export const inventoryApi = {
  // 查看库存列表
  list(data) {
    return request.post('/inventory/list', data)
  },

  // 查看库存详情
  detail(data) {
    return request.post('/inventory/detail', data)
  },

  // 设置库存预警值
  setMinQuantity(data) {
    return request.post('/inventory/setMinQuantity', data)
  }
}

// 进出货管理API
export const stockApi = {
  // 商品入库
  stockIn(data) {
    return request.post('/stock/in', data)
  },

  // 商品出库
  stockOut(data) {
    return request.post('/stock/out', data)
  },

  // 查询进出货记录
  records(data) {
    return request.post('/stock/records', data)
  },

  // 按条件筛选记录
  filterRecords(data) {
    return request.post('/stock/records/filter', data)
  }
}
