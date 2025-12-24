<template>
  <div class="inventory-management">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>库存管理</span>
        </div>
      </template>

      <!-- 搜索区域 -->
      <el-form :inline="true" :model="searchForm" class="search-form">
        <el-form-item label="商品编号">
          <el-input v-model="searchForm.productCode" placeholder="请输入商品编号" clearable />
        </el-form-item>
        <el-form-item label="商品名称">
          <el-input v-model="searchForm.productName" placeholder="请输入商品名称" clearable />
        </el-form-item>
        <el-form-item label="库存状态">
          <el-select v-model="searchForm.lowStock" placeholder="请选择" clearable>
            <el-option label="全部" :value="null" />
            <el-option label="低于预警值" :value="true" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="handleSearch">查询</el-button>
          <el-button @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>

      <!-- 表格 -->
      <el-table :data="tableData" border stripe v-loading="loading">
        <el-table-column prop="productCode" label="商品编号" width="120" />
        <el-table-column prop="productName" label="商品名称" width="180" />
        <el-table-column prop="unit" label="单位" width="80" />
        <el-table-column prop="quantity" label="当前库存" width="120">
          <template #default="{ row }">
            <el-tag :type="row.quantity < row.minQuantity ? 'danger' : 'success'">
              {{ row.quantity }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="minQuantity" label="预警值" width="120" />
        <el-table-column prop="alertStatus" label="库存状态" width="120">
          <template #default="{ row }">
            <el-tag :type="row.alertStatus === '低于预警值' ? 'danger' : 'success'">
              {{ row.alertStatus }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="updateTime" label="更新时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.updateTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" size="small" @click="handleSetMinQuantity(row)">设置预警</el-button>
            <el-button type="success" size="small" @click="handleViewDetail(row)">详情</el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <el-pagination
        class="pagination"
        v-model:current-page="pagination.pageNum"
        v-model:page-size="pagination.pageSize"
        :total="pagination.total"
        :page-sizes="[10, 20, 50, 100]"
        layout="total, sizes, prev, pager, next, jumper"
        @size-change="handleSearch"
        @current-change="handleSearch"
      />
    </el-card>

    <!-- 设置预警值对话框 -->
    <el-dialog v-model="alertDialogVisible" title="设置库存预警值" width="400px">
      <el-form :model="alertForm" label-width="100px">
        <el-form-item label="商品名称">
          <el-input v-model="alertForm.productName" disabled />
        </el-form-item>
        <el-form-item label="当前库存">
          <el-input v-model="alertForm.quantity" disabled />
        </el-form-item>
        <el-form-item label="预警值">
          <el-input-number v-model="alertForm.minQuantity" :min="0" :step="1" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="alertDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmitAlert" :loading="submitLoading">确定</el-button>
      </template>
    </el-dialog>

    <!-- 库存详情对话框 -->
    <el-dialog v-model="detailDialogVisible" title="库存详情" width="600px">
      <el-descriptions :column="2" border v-if="detailData">
        <el-descriptions-item label="商品编号">{{ detailData.productCode }}</el-descriptions-item>
        <el-descriptions-item label="商品名称">{{ detailData.productName }}</el-descriptions-item>
        <el-descriptions-item label="单位">{{ detailData.unit }}</el-descriptions-item>
        <el-descriptions-item label="单价">¥{{ detailData.price?.toFixed(2) }}</el-descriptions-item>
        <el-descriptions-item label="当前库存">
          <el-tag :type="detailData.quantity < detailData.minQuantity ? 'danger' : 'success'">
            {{ detailData.quantity }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="预警值">{{ detailData.minQuantity }}</el-descriptions-item>
        <el-descriptions-item label="仓库位置">{{ detailData.warehouseLocation }}</el-descriptions-item>
        <el-descriptions-item label="库存状态">
          <el-tag :type="detailData.alertStatus === '低于预警值' ? 'danger' : 'success'">
            {{ detailData.alertStatus }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="总入库">{{ detailData.totalIn }}</el-descriptions-item>
        <el-descriptions-item label="总出库">{{ detailData.totalOut }}</el-descriptions-item>
        <el-descriptions-item label="计算库存">{{ detailData.calculatedQuantity }}</el-descriptions-item>
        <el-descriptions-item label="一致性状态">
          <el-tag :type="detailData.consistencyStatus === '一致' ? 'success' : 'warning'">
            {{ detailData.consistencyStatus }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="更新时间" :span="2">
          {{ formatDate(detailData.updateTime) }}
        </el-descriptions-item>
      </el-descriptions>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { inventoryApi } from '@/api'

const loading = ref(false)
const tableData = ref([])
const alertDialogVisible = ref(false)
const detailDialogVisible = ref(false)
const submitLoading = ref(false)
const detailData = ref(null)

const searchForm = reactive({
  productCode: '',
  productName: '',
  lowStock: null
})

const pagination = reactive({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

const alertForm = reactive({
  productId: null,
  productName: '',
  quantity: 0,
  minQuantity: 0
})

// 格式化日期
const formatDate = (dateString) => {
  if (!dateString) return '-'
  const date = new Date(dateString)
  return date.toLocaleString('zh-CN', { hour12: false })
}

// 获取库存列表
const getInventoryList = async () => {
  loading.value = true
  try {
    const params = {
      pageNum: pagination.pageNum,
      pageSize: pagination.pageSize,
      ...searchForm
    }
    const res = await inventoryApi.list(params)
    tableData.value = res.data.list
    pagination.total = res.data.total
  } catch (error) {
    console.error('获取库存列表失败:', error)
  } finally {
    loading.value = false
  }
}

// 搜索
const handleSearch = () => {
  pagination.pageNum = 1
  getInventoryList()
}

// 重置
const handleReset = () => {
  searchForm.productCode = ''
  searchForm.productName = ''
  searchForm.lowStock = null
  handleSearch()
}

// 设置预警值
const handleSetMinQuantity = (row) => {
  alertForm.productId = row.productId
  alertForm.productName = row.productName
  alertForm.quantity = row.quantity
  alertForm.minQuantity = row.minQuantity
  alertDialogVisible.value = true
}

// 提交预警值
const handleSubmitAlert = async () => {
  submitLoading.value = true
  try {
    await inventoryApi.setMinQuantity({
      productId: alertForm.productId,
      minQuantity: alertForm.minQuantity
    })
    ElMessage.success('设置成功')
    alertDialogVisible.value = false
    getInventoryList()
  } catch (error) {
    console.error('设置失败:', error)
  } finally {
    submitLoading.value = false
  }
}

// 查看详情
const handleViewDetail = async (row) => {
  try {
    const res = await inventoryApi.detail({ productId: row.productId })
    detailData.value = res.data
    detailDialogVisible.value = true
  } catch (error) {
    console.error('获取详情失败:', error)
  }
}

onMounted(() => {
  getInventoryList()
})
</script>

<style scoped>
.inventory-management {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.search-form {
  margin-bottom: 20px;
}

.pagination {
  margin-top: 20px;
  justify-content: flex-end;
}
</style>
