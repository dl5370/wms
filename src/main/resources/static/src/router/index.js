import { createRouter, createWebHistory } from 'vue-router'
import Layout from '@/views/Layout.vue'
import Product from '@/views/Product.vue'
import Inventory from '@/views/Inventory.vue'
import Stock from '@/views/Stock.vue'

const routes = [
  {
    path: '/',
    component: Layout,
    redirect: '/product',
    children: [
      {
        path: 'product',
        name: 'Product',
        component: Product,
        meta: { title: '商品管理', icon: 'Goods' }
      },
      {
        path: 'inventory',
        name: 'Inventory',
        component: Inventory,
        meta: { title: '库存管理', icon: 'Box' }
      },
      {
        path: 'stock',
        name: 'Stock',
        component: Stock,
        meta: { title: '进出货记录', icon: 'List' }
      }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
