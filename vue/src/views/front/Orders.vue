<script setup>
import {ref, onMounted, reactive, watch, computed} from 'vue'
import { Shop, Document, Search, Money } from '@element-plus/icons-vue';
import request from "@/utils/request.js";
import {ElMessage} from "element-plus";

const activeTab = ref('全部')
const selectedSidebar = ref('我卖出的')
const tabs = [
  { label: '全部', value: '全部' },
  { label: '待支付', value: '待支付' },
  { label: '待发货', value: '待发货' },
  { label: '待收货', value: '待收货' },
]

const sidebarItems = [
  { label: '我卖出的', value: '我卖出的' },
  { label: '我买到的', value: '我买到的' }
]

// 表单数据
const form = ref({})
const dialogFormVisible = ref(false)
const paymentDialogVisible = ref(false)
const selectedPaymentMethod = ref('wechat')
const currentPaymentOrder = ref(null)
const orders = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)

// 搜索条件
const searchForm = reactive({
  keyword: '',
})

const load = () => {
  // 前台订单页统一走 /orders/front/page，根据身份标识、状态 tab、关键字做组合筛选
  request.get("/orders/front/page", {
    params: {
      pageNum: pageNum.value,
      pageSize: pageSize.value,
      keyword: searchForm.keyword,
      status: activeTab.value,
      flag: selectedSidebar.value
    }
  }).then(res => {
    if (res.data) {
      orders.value = res.data.records
      total.value = res.data.total
    }
  })
}

const getStatusClass = (status) => {
  const classes = {
    '交易关闭': 'status-closed',
    '交易完成': 'status-success',
    '待支付': 'status-payment',
    '待发货': 'status-shipment',
    '待收货': 'status-receipt',
  }
  return classes[status] || ''
}

const handleSearch = () => {
  pageNum.value = 1
  load()
}

const handlePageChange = (val) => {
  pageNum.value = val
  load()
}

const users = ref([]);
const loadUser = () => {
  request.get('/user').then(res => {
    users.value = res.data;
  });
};

watch([activeTab, selectedSidebar], () => {
  // 切换“我卖出的/我买到的”或订单状态时，重置到第一页重新查询
  pageNum.value = 1
  load()
})

const paymentOptions = [
  {
    value: 'wechat',
    label: '微信支付',
    desc: '推荐使用微信完成付款',
    mark: '微'
  },
  {
    value: 'alipay',
    label: '支付宝支付',
    desc: '支持使用支付宝完成付款',
    mark: '支'
  }
]

const currentPaymentLabel = computed(() => {
  return paymentOptions.find(item => item.value === selectedPaymentMethod.value)?.label || '微信支付'
})

const openPaymentDialog = (order) => {
  // 支付弹窗只负责选择支付方式和确认，真正改订单状态由 /orders/pay/{id} 完成
  currentPaymentOrder.value = order
  selectedPaymentMethod.value = 'wechat'
  paymentDialogVisible.value = true
}

const pay = () => {
  if (!currentPaymentOrder.value) return

  request.get('/orders/pay/' + currentPaymentOrder.value.id).then(res => {
    if (res.code === '200') {
      ElMessage.success('支付成功')
      paymentDialogVisible.value = false
      currentPaymentOrder.value = null
    } else {
      ElMessage.error(res.msg)
    }
    load()
  })
}

const cancel = (id) => {
  // 买家取消订单后，后端会同步把订单状态改成“交易关闭”
  request.get('/orders/cancel/' + id).then(res => {
    if (res.code === '200') {
      ElMessage.success("已取消")
    } else {
      ElMessage.error(res.msg)
    }
    load()
  })
}

const shipment = (id) => {
  // 卖家发货：把订单从“待发货”推进到“待收货”
  request.get('/orders/shipment/' + id).then(res => {
    if (res.code === '200') {
      ElMessage.success("发货成功")
    } else {
      ElMessage.error(res.msg)
    }
    load()
  })
}

const receipt = (id) => {
  // 买家确认收货：把订单流转到“交易完成”
  request.get('/orders/receipt/' + id).then(res => {
    if (res.code === '200') {
      ElMessage.success("收货成功")
    } else {
      ElMessage.error(res.msg)
    }
    load()
  })
}

const handleEdit = (order) => {
  form.value = JSON.parse(JSON.stringify(order))
  dialogFormVisible.value = true
}

const save = () => {
  request.post("/orders", form.value).then(res => {
    if (res.code === '200') {
      ElMessage.success("保存成功")
      dialogFormVisible.value = false
      load()
    } else {
      ElMessage.error("保存失败")
    }
  })
}

onMounted(() => {
  load()
  loadUser()
})
</script>

<template>
  <div class="orders-container">
    <div class="orders-page">
      <div class="sidebar">
        <div class="sidebar-header">
          <el-icon style="font-size:30px">
            <Shop/>
          </el-icon>
          <span>我的交易</span>
        </div>

        <div class="category-nav">
          <button
              v-for="item in sidebarItems"
              :key="item.value"
              :class="['category-item', { active: selectedSidebar === item.value }]"
              @click="selectedSidebar = item.value"
          >
            {{ item.label }}
          </button>
        </div>
      </div>

      <div class="main-content">
        <div class="search-bar">
          <el-input
              v-model="searchForm.keyword"
              placeholder="请输入订单号搜索"
              class="search-input"
              clearable
              @keyup.enter="handleSearch"
          >
            <template #prefix>
              <el-icon>
                <Search/>
              </el-icon>
            </template>
          </el-input>
          <el-button type="primary" @click="handleSearch">搜索</el-button>
        </div>

        <div class="tabs">
          <button
              v-for="tab in tabs"
              :key="tab.value"
              :class="['tab-item', { active: activeTab === tab.value }]"
              @click="activeTab = tab.value"
          >
            {{ tab.label }}
          </button>
        </div>

        <div class="orders-list">
          <div v-for="order in orders" :key="order.id" class="order-card">
            <div class="order-header">
              <div class="order-no">订单号: {{ order.no }}</div>
              <div class="seller-info">
                <h3>{{ selectedSidebar === '我卖出的' ? '买家：' : '卖家：' }}</h3>
                <img
                    :src="selectedSidebar === '我卖出的'
                      ? users.find(item => item.id === order.toId)?.avatarUrl
                      : users.find(item => item.id === order.fromId)?.avatarUrl"
                    class="seller-avatar"
                    alt="头像"
                />

                <span class="seller-name">
                  {{ selectedSidebar === '我卖出的'
                    ? users.find(item => item.id === order.toId)?.nickname
                    : users.find(item => item.id === order.fromId)?.nickname }}
                </span>
              </div>
            </div>

            <div class="order-body">
              <img
                  :src="order.itemImg"
                  class="product-image"
                  alt="商品图片"
              />
              <div class="product-info">
                <div class="product-title">{{ order.itemName }}</div>

                <div class="product-meta">
                  <span>下单时间: {{ order.time }}</span>
                </div>
                <div class="product-price">¥{{ order.price?.toFixed(2) }}</div>
              </div>
            </div>

            <div class="order-footer">
              <div class="btn-more"><span :class="['order-status', getStatusClass(order.status)]">{{ order.status }}</span></div>
              <div class="action-buttons">
                <el-button type="primary"  v-if="order.status === '待支付' && selectedSidebar === '我买到的'"  @click="openPaymentDialog(order)">立即支付</el-button>
                <el-button type="danger"   v-if="order.status ==='待支付'" @click="cancel(order.id)">取消订单</el-button>
                <el-button type="success"  v-if="order.status==='待发货' && selectedSidebar==='我卖出的'" @click="shipment(order.id)">立即发货</el-button>
                <el-button type="success"  v-if="order.status==='待收货' && selectedSidebar==='我买到的'" @click="receipt(order.id)">确认收货</el-button>
                <el-button type="warning"  v-if="order.status === '交易完成' && selectedSidebar === '我买到的' && !order.toReview" @click="handleEdit(order)">去评价</el-button>
              </div>
            </div>
          </div>

          <div v-if="orders.length === 0" class="empty-state">
            <el-icon class="empty-icon">
              <Document/>
            </el-icon>
            <p>暂无订单</p>
          </div>
        </div>

        <div v-if="total > 0" class="pagination-container">
          <el-pagination
              v-model:current-page="pageNum"
              :page-size="pageSize"
              :total="total"
              layout="total, prev, pager, next, jumper"
              @current-change="handlePageChange"
          />
        </div>
      </div>
    </div>

    <el-dialog v-model="dialogFormVisible" :title="form.id ? '编辑' : '新增'" width="30%" center>
      <el-form :model="form" label-width="100px">
        <el-form-item label="评分">
          <el-rate v-model="form.toRate"/>
        </el-form-item>
        <el-form-item label="评价">
          <el-input v-model="form.toReview" type="textarea" placeholder="请输入买家评价"/>
        </el-form-item>
      </el-form>

      <template #footer>
        <div class="dialog-footer">
          <el-button @click="dialogFormVisible = false">取消</el-button>
          <el-button type="primary" @click="save">确定</el-button>
        </div>
      </template>

    </el-dialog>

    <el-dialog v-model="paymentDialogVisible" title="订单支付" width="420px" center align-center>
      <div class="payment-dialog-content" v-if="currentPaymentOrder">
        <p class="payment-summary-intro">请确认订单信息后完成付款</p>
        <div class="payment-summary">
          <div class="payment-summary-row">
            <span class="summary-label">订单号</span>
            <span class="summary-value mono">{{ currentPaymentOrder.no }}</span>
          </div>
          <div v-if="currentPaymentOrder.itemName" class="payment-summary-row">
            <span class="summary-label">商品</span>
            <span class="summary-value payment-goods-name">{{ currentPaymentOrder.itemName }}</span>
          </div>
          <div class="payment-summary-row payment-summary-amount">
            <span class="summary-label">支付金额</span>
            <span class="summary-price">¥{{ currentPaymentOrder.price?.toFixed(2) }}</span>
          </div>
        </div>

        <div class="payment-selected-bar">
          <span class="payment-selected-label">支付方式</span>
          <span class="payment-selected-value">{{ currentPaymentLabel }}</span>
        </div>

        <p class="payment-hint">请选择支付方式完成支付</p>
        <div class="payment-method-grid">
          <button
              v-for="item in paymentOptions"
              :key="item.value"
              type="button"
              class="payment-method-card"
              :class="[item.value, { active: selectedPaymentMethod === item.value }]"
              :aria-pressed="selectedPaymentMethod === item.value"
              @click="selectedPaymentMethod = item.value"
          >
            <div class="payment-method-icon" :class="item.value">
              <span class="payment-brand-letter">{{ item.mark }}</span>
            </div>
            <div class="payment-method-body">
              <div class="payment-method-title">{{ item.label }}</div>
              <div class="payment-method-desc">{{ item.desc }}</div>
            </div>
            <div class="payment-method-check" aria-hidden="true">已选择</div>
          </button>
        </div>

        <p class="payment-foot-note">请在确认后完成付款</p>
      </div>

      <template #footer>
        <div class="dialog-footer payment-footer">
          <el-button @click="paymentDialogVisible = false">取消</el-button>
          <el-button type="primary" :icon="Money" @click="pay">确认付款</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<style scoped>
.orders-container {
  background-color: #f5f5f5;
  min-height: 100vh;
}

.orders-page {
  max-width: 80%;
  margin: 0 auto;
  display: flex;
  gap: 24px;
}

.sidebar {
  width: 250px;
  margin-top: 25px;
  border-radius: 10px;
  background-color: white;
  padding: 24px 0;
  height: fit-content;
  min-height: 240px;
}

.sidebar-header {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 0 24px;
  margin-bottom: 16px;
  font-size: 16px;
  font-weight: 500;
}

.category-nav {
  display: flex;
  flex-direction: column;
}

.category-item {
  padding: 12px 24px;
  margin: 10px;
  text-align: left;
  background: none;
  border: none;
  cursor: pointer;
  color: #333;
  border-radius: 10px;
  transition: background-color 0.3s ease;
}

.category-item:hover {
  background-color: #f5f5f5;
}

.category-item.active {
  background-color: #f5f5f5;
  font-weight: 500;
  border-radius: 10px;
}

.main-content {
  flex: 1;
  padding: 24px;
}

.search-bar {
  display: flex;
  gap: 12px;
  background-color: white;
  padding: 16px 24px;
  border-radius: 8px;
  margin-bottom: 16px;
}

.search-input {
  flex: 1;
  max-width: 400px;
}

.tabs {
  display: flex;
  gap: 32px;
  background-color: white;
  padding: 16px 24px;
  border-radius: 8px;
  margin-bottom: 16px;
}

.tab-item {
  background: none;
  border: none;
  padding: 8px 0;
  cursor: pointer;
  color: #666;
  font-size: 15px;
  position: relative;
  transition: color 0.2s;
}

.tab-item:hover {
  color: #333;
}

.tab-item.active {
  color: #333;
  font-weight: 500;
}

.tab-item.active::after {
  content: '';
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 2px;
  background-color: #ff6b00;
}

.orders-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.order-card {
  background-color: white;
  border-radius: 8px;
  padding: 20px;
}

.order-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid #f0f0f0;
}

.order-no {
  font-size: 13px;
  color: #666;
  margin-right: auto;
}

.seller-info {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 0 16px;
}

.seller-avatar {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  object-fit: cover;
}

.seller-name {
  font-size: 14px;
  color: #333;
}

.order-status {
  font-size: 14px;
  font-weight: 500;
}

.order-status.status-closed {
  color: #8c8c8c;
}

.order-status.status-success {
  color: #52c41a;
}

.order-status.status-payment {
  color: #f5222d;
}

.order-status.status-shipment {
  color: #1890ff;
}

.order-status.status-receipt {
  color: #faad14;
}

.order-status.status-review {
  color: #ff6b00;
}

.order-body {
  display: flex;
  gap: 16px;
  margin-bottom: 16px;
}

.product-image {
  width: 120px;
  height: 120px;
  border-radius: 8px;
  object-fit: cover;
  flex-shrink: 0;
}

.product-info {
  flex: 1;
  display: flex;
  flex-direction: column;
}

.product-title {
  font-size: 15px;
  color: #333;
  line-height: 1.5;
  margin-bottom: 8px;
}

.product-meta {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 13px;
  color: #999;
  margin-bottom: auto;
}

.product-price {
  font-size: 18px;
  font-weight: 600;
  color: #ff6b00;
  margin-top: 8px;
}

.order-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 16px;
  border-top: 1px solid #f0f0f0;
}

.action-buttons {
  display: flex;
  gap: 12px;
}

.payment-dialog-content {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.payment-summary-intro {
  margin: 0;
  font-size: 14px;
  color: #4b5563;
  line-height: 1.5;
}

.payment-summary {
  border-radius: 12px;
  padding: 16px 18px;
  background: #fafafa;
  border: 1px solid #ececec;
}

.payment-summary-row {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 12px;
  margin-bottom: 12px;
}

.payment-summary-row:last-child {
  margin-bottom: 0;
}

.payment-summary-amount {
  padding-top: 8px;
  margin-top: 4px;
  border-top: 1px dashed #e5e5e5;
  align-items: baseline;
}

.summary-label {
  color: #6b7280;
  font-size: 14px;
  flex-shrink: 0;
}

.summary-value {
  color: #111827;
  font-size: 14px;
  font-weight: 500;
  text-align: right;
  word-break: break-all;
}

.summary-value.mono {
  font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
  font-size: 13px;
}

.payment-goods-name {
  max-width: 62%;
  font-weight: 400;
  color: #374151;
}

.summary-price {
  color: #ea580c;
  font-size: 26px;
  font-weight: 700;
  letter-spacing: -0.02em;
}

.payment-selected-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 14px;
  border-radius: 10px;
  background: #f3f4f6;
  font-size: 14px;
}

.payment-selected-label {
  color: #6b7280;
}

.payment-selected-value {
  color: #111827;
  font-weight: 600;
}

.payment-hint {
  margin: 0;
  font-size: 13px;
  color: #6b7280;
}

.payment-foot-note {
  margin: 0;
  font-size: 12px;
  color: #9ca3af;
  text-align: center;
}

.payment-method-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
}

.payment-method-card {
  position: relative;
  display: flex;
  flex-direction: column;
  text-align: left;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  padding: 14px;
  background: #fff;
  cursor: pointer;
  transition: border-color 0.2s ease, box-shadow 0.2s ease, background 0.2s ease;
}

.payment-method-card:hover {
  box-shadow: 0 8px 20px rgba(15, 23, 42, 0.07);
}

.payment-method-card.active {
  box-shadow: 0 10px 24px rgba(15, 23, 42, 0.1);
}

.payment-method-card.wechat.active {
  border-color: #07c160;
  background: linear-gradient(180deg, #f0fdf4 0%, #ffffff 55%);
}

.payment-method-card.alipay.active {
  border-color: #1677ff;
  background: linear-gradient(180deg, #eff6ff 0%, #ffffff 55%);
}

.payment-method-icon {
  width: 48px;
  height: 48px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 10px;
  margin-bottom: 12px;
  flex-shrink: 0;
}

.payment-method-icon.wechat {
  background: #07c160;
  color: #fff;
}

.payment-method-icon.alipay {
  background: #1677ff;
  color: #fff;
}

.payment-brand-letter {
  font-size: 20px;
  font-weight: 700;
  line-height: 1;
  font-family: system-ui, -apple-system, 'Segoe UI', sans-serif;
}

.payment-method-body {
  flex: 1;
  min-width: 0;
}

.payment-method-title {
  font-size: 16px;
  font-weight: 700;
  color: #111827;
  margin-bottom: 6px;
}

.payment-method-desc {
  font-size: 12px;
  line-height: 1.5;
  color: #6b7280;
}

.payment-method-check {
  margin-top: 10px;
  font-size: 12px;
  font-weight: 600;
  opacity: 0;
}

.payment-method-card.wechat.active .payment-method-check {
  opacity: 1;
  color: #059669;
}

.payment-method-card.alipay.active .payment-method-check {
  opacity: 1;
  color: #1d4ed8;
}

.payment-footer {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
}

.empty-state {
  background-color: white;
  border-radius: 8px;
  padding: 48px 24px;
  text-align: center;
}

.empty-icon {
  font-size: 60px;
  margin: 0 auto 16px;
  color: #d9d9d9;
}

.empty-state p {
  color: #8c8c8c;
  font-size: 14px;
}

.pagination-container {
  display: flex;
  justify-content: center;
  margin-top: 24px;
  padding: 16px;
  background-color: white;
  border-radius: 8px;
}
</style>
