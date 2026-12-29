<script setup lang="ts">
import { ref } from 'vue'
import { api, errorText } from '../../common/session'

interface AuditRow {
  service: string
  audit_id: string
  actor_id: string
  actor_role: string | null
  object_type: string
  object_id: string
  action: string
  before_version: string | number | null
  after_version: string | number | null
  occurred_at: string
}

const services: Record<string,string> = { identity: '身份', personnel: '人员', event: '事件', performance: '绩效', workflow: '流程' }
const input = ref('')
const trace = ref('')
const records = ref<AuditRow[]>([])
const unavailable = ref<string[]>([])
const page = ref(1)
const total = ref(0)
const size = 20
const busy = ref(false)
const error = ref('')

async function load(target: number) {
  busy.value = true
  error.value = ''
  try {
    const query = new URLSearchParams({ traceId: trace.value, page: String(target), page_size: String(size) })
    const result = await api<{ items: AuditRow[]; total: number; unavailable_services?: string[] }>('/audits?' + query)
    records.value = result.items
    unavailable.value = result.unavailable_services || []
    total.value = result.total
    page.value = target
  } catch (failure) {
    error.value = errorText(failure)
  } finally {
    busy.value = false
  }
}

function search() {
  trace.value = input.value.trim()
  if (!trace.value) return
  records.value = []
  unavailable.value = []
  total.value = 0
  void load(1)
}
</script>

<template>
  <section class="audit-trail">
    <form class="audit-query" @submit.prevent="search">
      <label for="trace-query">追踪 ID</label>
      <input id="trace-query" v-model="input" class="aw-input" required maxlength="100" pattern="[A-Za-z0-9._:\-]+">
      <button class="aw-btn aw-btn-primary" :disabled="busy">查询</button>
    </form>
    <p v-if="error" class="aw-alert aw-alert-error" role="alert">{{ error }}</p>
    <p v-if="unavailable.length" class="aw-alert aw-alert-error" role="status">暂时无法读取 {{ unavailable.map(service => services[service]).join('、') }}审计。</p>
    <div class="aw-table-wrap" v-if="trace && !error">
      <table class="aw-table">
        <thead><tr><th>服务</th><th>时间</th><th>操作者</th><th>对象</th><th>操作</th><th>变更前</th><th>变更后</th></tr></thead>
        <tbody>
          <tr v-for="record in records" :key="record.service + record.audit_id">
            <td>{{ services[record.service] }}</td><td>{{ record.occurred_at }}</td><td>{{ record.actor_id }}<small>{{ record.actor_role }}</small></td>
            <td>{{ record.object_type }}<small>{{ record.object_id }}</small></td><td>{{ record.action }}</td>
            <td>{{ record.before_version ?? '—' }}</td><td>{{ record.after_version ?? '—' }}</td>
          </tr>
        </tbody>
      </table>
      <p v-if="busy" role="status">正在读取审计记录</p>
      <p v-else-if="!records.length" role="status">未查到该追踪 ID 的记录</p>
    </div>
    <div class="audit-query" v-if="total > size">
      <button class="aw-btn" :disabled="busy || page === 1" @click="load(page - 1)">上一页</button>
      <span>第 {{ page }} 页 · {{ total }} 条</span>
      <button class="aw-btn" :disabled="busy || page * size >= total" @click="load(page + 1)">下一页</button>
    </div>
  </section>
</template>

<style scoped>
.audit-trail { display: grid; gap: 1rem; }
.audit-query { display: flex; flex-wrap: wrap; align-items: center; gap: 0.6rem; }
.audit-query input { width: min(100%, 24rem); }
.aw-table small { display: block; overflow-wrap: anywhere; }
</style>
