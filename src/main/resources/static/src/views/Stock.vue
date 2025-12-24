<template>
  <div class="stock-management">
    <el-row :gutter="20">
      <!-- 入库/出库操作卡片 -->
      <el-col :span="8">
        <el-card>
          <template #header>
            <span>库存操作</span>
          </template>
          <el-tabs v-model="activeTab">
            <!-- 入库 -->
            <el-tab-pane label="商品入库" name="in">
              <el-form :model="stockInForm" :rules="stockRules" ref="stockInFormRef" label-width="80px">
                <el-form-item label="选择商品" prop="productId">
                  <el-select
                    v-model="stockInForm.productId"
                    filterable
                    remote
                    reserve-keyword
                    placeholder="搜索商品编号或名称"
                    :remote-method="searchProducts"
                    :loading="productSearchLoading"
                    style="width: 100%"
                    @change="handleProductSelect"
                  >
                    <el-option
                      v-for="item in productOptions"
                      :key="item.id"
                      :label="`${item.productCode} - ${item.productName}`"
                      :value="item.id"
                    >
                      <span style="float: left">{{ item.productCode }}</span>
                      <span style="float: right; color: #8492a6; font-size: 13px">{{ item.productName }}</span>
                    </el-option>
                  </el-select>
                </el-form-item>
                <el-form-item label="入库数量" prop="quantity">
                  <el-input-number v-model="stockInForm.quantity" :min="1" :step="1" style="width: 100%" />
                </el-form-item>
                <el-form-item label="备注">
                  <el-input v-model="stockInForm.remark" type="textarea" :rows="3" placeholder="请输入备注" />
                </el-form-item>
                <el-form-item>
                  <el-button type="primary" @click="handleStockIn" :loading="stockInLoading">确认入库</el-button>
                </el-form-item>
              </el-form>
            </el-tab-pane>

            <!-- 出库 -->
            <el-tab-pane label="商品出库" name="out">
              <el-form :model="stockOutForm" :rules="stockRules" ref="stockOutFormRef" label-width="80px">
                <el-form-item label="选择商品" prop="productId">
                  <el-select
                    v-model="stockOutForm.productId"
                    filterable
                    remote
                    reserve-keyword
                    placeholder="搜索商品编号或名称"
                    :remote-method="searchProducts"
                    :loading="productSearchLoading"
                    style="width: 100%"
                    @change="handleProductSelect"
                  >
                    <el-option
                      v-for="item in productOptions"
                      :key="item.id"
                      :label="`${item.productCode} - ${item.productName}`"
                      :value="item.id"
                    >
                      <span style="float: left">{{ item.productCode }}</span>
                      <span style="float: right; color: #8492a6; font-size: 13px">{{ item.productName }}</span>
                    </el-option>
                  </el-select>
                </el-form-item>
                <el-form-item label="出库数量" prop="quantity">
                  <el-input-number v-model="stockOutForm.quantity" :min="1" :step="1" style="width: 100%" />
                </el-form-item>
                <el-form-item label="备注">
                  <el-input v-model="stockOutForm.remark" type="textarea" :rows="3" placeholder="请输入备注" />
                </el-form-item>
                <el-form-item>
                  <el-button type="danger" @click="handleStockOut" :loading="stockOutLoading">确认出库</el-button>
                </el-form-item>
              </el-form>
            </el-tab-pane>
          </el-tabs>
        </el-card>
      </el-col>

      <!-- 记录列表 -->
      <el-col :span="16">
        <el-card>
          <template #header>
            <span>进出货记录</span>
          </template>

          <!-- 搜索区域 -->
          <el-form :inline="true" :model="searchForm" class="search-form">
            <el-form-item label="商品编号">
              <el-input v-model="searchForm.productCode" placeholder="请输入商品编号" clearable style="width: 150px" />
            </el-form-item>
            <el-form-item label="操作类型">
              <el-select v-model="searchForm.type" placeholder="请选择" clearable style="width: 120px">
                <el-option label="全部" value="" />
                <el-option label="入库" value="IN" />
                <el-option label="出库" value="OUT" />
              </el-select>
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="handleSearch">查询</el-button>
              <el-button @click="handleReset">重置</el-button>
            </el-form-item>
          </el-form>

          <!-- 表格 -->
          <el-table :data="tableData" border stripe v-loading="loading" max-height="600">
            <el-table-column prop="id" label="ID" width="70" />
            <el-table-column prop="productCode" label="商品编号" width="110" />
            <el-table-column prop="productName" label="商品名称" width="140" />
            <el-table-column prop="type" label="类型" width="80">
              <template #default="{ row }">
                <el-tag :type="row.type === 'IN' ? 'success' : 'warning'">
                  {{ row.type === 'IN' ? '入库' : '出库' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="quantity" label="数量" width="80" />
            <el-table-column prop="beforeQuantity" label="操作前" width="90" />
            <el-table-column prop="afterQuantity" label="操作后" width="90" />
            <el-table-column prop="remark" label="备注" min-width="150" show-overflow-tooltip />
            <el-table-column prop="createTime" label="操作时间" width="180">
              <template #default="{ row }">
                {{ formatDate(row.createTime) }}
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
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { stockApi, productApi } from '@/api'

const activeTab = ref('in')
const loading = ref(false)
const stockInLoading = ref(false)
const stockOutLoading = ref(false)
const productSearchLoading = ref(false)
const tableData = ref([])
const stockInFormRef = ref(null)
const stockOutFormRef = ref(null)
const productOptions = ref([])

const searchForm = reactive({
  productCode: '',
  type: ''
})

const pagination = reactive({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

const stockInForm = reactive({
  productId: null,
  quantity: null,
  remark: ''
})

const stockOutForm = reactive({
  productId: null,
  quantity: null,
  remark: ''
})

const stockRules = {
  productId: [{ required: true, message: '请选择商品', trigger: 'change' }],
  quantity: [{ required: true, message: '请输入数量', trigger: 'blur' }]
}

// 搜索商品
const searchProducts = async (query) => {
  if (query) {
    productSearchLoading.value = true
    try {
      const res = await productApi.list({
        keyword: query,
        pageNum: 1,
        pageSize: 20
      })
      productOptions.value = res.data.list || []
    } catch (error) {
      console.error('搜索商品失败:', error)
      productOptions.value = []
    } finally {
      productSearchLoading.value = false
    }
  } else {
    productOptions.value = []
  }
}

// 选择商品
const handleProductSelect = (value) => {
  // 可以在这里添加额外的逻辑，比如显示当前库存等
  console.log('选择的商品ID:', value)
}

// 格式化日期
const formatDate = (dateString) => {
  if (!dateString) return '-'
  const date = new Date(dateString)
  return date.toLocaleString('zh-CN', { hour12: false })
}

// 获取记录列表
const getRecordList = async () => {
  loading.value = true
  try {
    const params = {
      pageNum: pagination.pageNum,
      pageSize: pagination.pageSize
    }

    // 如果有筛选条件，使用filter接口
    if (searchForm.productCode || searchForm.type) {
      Object.assign(params, searchForm)
      const res = await stockApi.filterRecords(params)
      tableData.value = res.data.list
      pagination.total = res.data.total
    } else {
      const res = await stockApi.records(params)
      tableData.value = res.data.list
      pagination.total = res.data.total
    }
  } catch (error) {
    console.error('获取记录列表失败:', error)
  } finally {
    loading.value = false
  }
}

// 搜索
const handleSearch = () => {
  pagination.pageNum = 1
  getRecordList()
}

// 重置
const handleReset = () => {
  searchForm.productCode = ''
  searchForm.type = ''
  handleSearch()
}

// 入库
const handleStockIn = async () => {
  await stockInFormRef.value.validate()
  stockInLoading.value = true
  try {
    await stockApi.stockIn(stockInForm)
    ElMessage.success('入库成功')

    // 重置表单
    stockInFormRef.value.resetFields()
    stockInForm.productId = null
    stockInForm.quantity = null
    stockInForm.remark = ''

    // 刷新列表
    getRecordList()
  } catch (error) {
    console.error('入库失败:', error)
  } finally {
    stockInLoading.value = false
  }
}

// 出库
const handleStockOut = async () => {
  await stockOutFormRef.value.validate()
  stockOutLoading.value = true
  try {
    const res = await stockApi.stockOut(stockOutForm)

    // 检查是否有预警
    if (res.data.alertStatus === '低于预警值') {
      ElMessage.warning(`出库成功！当前库存 ${res.data.afterQuantity}，低于预警值 ${res.data.minQuantity}`)
    } else {
      ElMessage.success('出库成功')
    }

    // 重置表单
    stockOutFormRef.value.resetFields()
    stockOutForm.productId = null
    stockOutForm.quantity = null
    stockOutForm.remark = ''

    // 刷新列表
    getRecordList()
  } catch (error) {
    console.error('出库失败:', error)
  } finally {
    stockOutLoading.value = false
  }
}

onMounted(() => {
  getRecordList()
})
</script>

<style scoped>
.stock-management {
  padding: 20px;
}

.search-form {
  margin-bottom: 15px;
}

.pagination {
  margin-top: 15px;
  justify-content: flex-end;
}
</style>
