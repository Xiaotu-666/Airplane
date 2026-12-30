<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { ApiError, errorText, newKey, roleLabel, scopeLabel, type User } from '../../common/session'
import ListPage from '../../common/ListPage.vue'
import {
  PUBLICATION_STATUS, REVIEW_STATUS, allPublications, allReviews, finalizePublication, publish,
  type Publication, type ReviewState,
} from '../../api/workflow'

const props = defineProps<{ user: User }>()
const emit = defineEmits<{ appeal: [publicationId: string] }>()
const canPublish = computed(() => props.user.role_code === 'DEPT_REVIEWER')
const pubs = ref<Publication[]>([])
const approved = ref<ReviewState[]>([])
const page = ref(1)
const pendingPage = ref(1)
const loading = ref(false)
const error = ref('')
const message = ref('')
const view = ref<'list' | 'pending'>('list')
const filters = reactive({ status: '', period_id: '' })
const publishDialog = ref<HTMLDialogElement>()
const finalizeDialog = ref<HTMLDialogElement>()
const busy = ref(false)
const formError = ref('')
const publishForm = reactive({
  period_id: '', scope_type: '', scope_id: '', version_id: '', start_at: '', expected_version: 1, business_version: 1,
})
const finalizeTarget = ref<Publication | null>(null)
const finalizeComment = ref('')
let listRequest = 0
const overview = computed(() => {
  const active = pubs.value.filter((p) => p.status === 'PUBLICIZED').length
  const archived = pubs.value.filter((p) => p.status === 'FINALIZED').length
  const superseded = pubs.value.filter((p) => p.status === 'SUPERSEDED').length
  return { active, archived, superseded }
})
const statusClass = (status: string) => ({
  'aw-chip-info': status === 'PUBLICIZED', 'aw-chip-ok': status === 'FINALIZED', 'aw-chip-muted': status === 'SUPERSEDED',
})
const fmt = (iso: string | null | undefined) => iso ? new Date(iso).toLocaleString('zh-CN', { hour12: false, timeZone: 'Asia/Shanghai' }) : '—'
const scopeText = (scopeType: string, scopeId: string) => scopeType === 'ALL' ? '全公司 · CO-SIM' : `${scopeType === 'BASE' ? '基地' : scopeType} · ${scopeId}`
function phase(pub: Publication): { label: string; cls: string } {
  if (pub.status !== 'PUBLICIZED') return { label: PUBLICATION_STATUS[pub.status] || pub.status, cls: 'muted' }
  if (pub.appeal_open) return { label: '申诉开放中', cls: 'open' }
  if (Date.now() < new Date(pub.start_at).getTime()) return { label: '已发布 · 尚未开始', cls: 'pending' }
  return { label: '48h 已结束 · 待归档', cls: 'ended' }
}
function shanghaiInput(date = new Date()): string {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Shanghai', year: 'numeric', month: '2-digit', day: '2-digit',
    hour: '2-digit', minute: '2-digit', hour12: false,
  }).formatToParts(date)
  const get = (t: string) => parts.find((p) => p.type === t)?.value || '00'
  return `${get('year')}-${get('month')}-${get('day')}T${get('hour') === '24' ? '00' : get('hour')}:${get('minute')}`
}
const endPreview = computed(() => {
  if (!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}/.test(publishForm.start_at)) return '请先填写开始时间'
  const d = new Date(publishForm.start_at.slice(0, 16) + ':00+08:00')
  if (Number.isNaN(d.getTime())) return '开始时间格式无效'
  return fmt(new Date(d.getTime() + 48 * 3600 * 1000).toISOString())
})
async function load() {
  const request = ++listRequest
  loading.value = true
  error.value = ''
  try {
    const params: Record<string, string> = {}
    if (filters.status) params.status = filters.status
    if (filters.period_id.trim()) params.period_id = filters.period_id.trim()
    const rows = await allPublications(params)
    if (request === listRequest) pubs.value = rows
  } catch (e) {
    if (request === listRequest) error.value = errorText(e)
  } finally {
    if (request === listRequest) loading.value = false
  }
}
function queryPublications() {
  page.value = 1
  return load()
}
async function loadPending() {
  if (!canPublish.value) return
  try {
    approved.value = await allReviews({ status: 'APPROVED' })
  } catch (e) {
    error.value = errorText(e)
  }
}
async function refresh() {
  message.value = ''
  await load()
  await loadPending()
}
function switchView(next: 'list' | 'pending') {
  view.value = next
  message.value = ''
  if (next === 'pending') {
    pendingPage.value = 1
    loadPending()
  }
}
function openPublish(row: ReviewState) {
  Object.assign(publishForm, {
    period_id: row.period_id, scope_type: row.scope_type, scope_id: row.scope_id, version_id: row.version_id,
    start_at: shanghaiInput(), expected_version: row.version, business_version: row.business_version,
  })
  formError.value = ''
  publishDialog.value?.showModal()
}
function closePublish() {
  if (!busy.value) publishDialog.value?.close()
}
function startAtIso(value: string): string {
  if (/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/.test(value)) return value + ':00+08:00'
  if (/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$/.test(value)) return value + '+08:00'
  return value
}
async function submitPublish() {
  if (busy.value) return
  formError.value = ''
  if (!publishForm.start_at) {
    formError.value = '请填写公示开始时间'
    return
  }
  busy.value = true
  try {
    const result = await publish({
      period_id: publishForm.period_id, scope_type: publishForm.scope_type, scope_id: publishForm.scope_id,
      version_id: publishForm.version_id, start_at: startAtIso(publishForm.start_at),
      expected_version: publishForm.expected_version,
    }, newKey())
    publishDialog.value?.close()
    message.value = `公示 ${result.publication_id} 已生效（${result.status}），窗口 ${fmt(result.start_at)} 至 ${fmt(result.end_at)}，连续 48 小时。`
    view.value = 'list'
    filters.status = ''
    await queryPublications()
    await loadPending()
  } catch (e) {
    formError.value = errorText(e)
    if (e instanceof ApiError && (e.status === 409 || e.status === 422)) {
      await loadPending()
    }
  } finally {
    busy.value = false
  }
}
function openFinalize(pub: Publication) {
  finalizeTarget.value = pub
  finalizeComment.value = ''
  formError.value = ''
  finalizeDialog.value?.showModal()
}
function closeFinalize() {
  if (!busy.value) finalizeDialog.value?.close()
}
async function submitFinalize() {
  if (busy.value || !finalizeTarget.value) return
  formError.value = ''
  busy.value = true
  try {
    const result = await finalizePublication(finalizeTarget.value.publication_id, finalizeTarget.value.version, newKey(), finalizeComment.value.trim())
    finalizeDialog.value?.close()
    message.value = `公示 ${result.resource_id} 已归档（FINALIZED，状态版本 v${result.version}）。`
    await load()
    await loadPending()
  } catch (e) {
    formError.value = errorText(e)
    if (e instanceof ApiError && e.status === 409) await load()
  } finally {
    busy.value = false
  }
}
onMounted(async () => {
  await load()
  await loadPending()
})
</script>

<template>
  <div class="publications">
    <div class="head-row">
      <div>
        <h2>{{ user.role_code === 'EMPLOYEE' ? '结果公示' : '公示管理' }}</h2>
        <p>{{ user.role_code === 'EMPLOYEE' ? '这里只显示与你本人相关的正式公示。公示窗口为连续 48 小时，窗口内可依法提出申诉。' : '公示绑定不可变绩效结果版本。同范围同版本重复发布返回原公示，不重复计时；新版本发布后旧公示标记为已替代。' }}</p>
      </div>
      <button class="aw-btn" :disabled="loading" @click="refresh">↻ 刷新</button>
    </div>
    <div v-if="error" class="aw-alert aw-alert-error" role="alert">{{ error }}</div>
    <div v-if="message" class="aw-alert aw-alert-ok" role="status">{{ message }}</div>
    <div v-if="canPublish && !approved.length && view === 'list'" class="aw-alert aw-alert-info">当前没有待发布的已终审结果。完成 <b>队级预审 → 部门终审</b> 后，可在这里发布 48 小时公示。</div>

    <div v-if="canPublish" class="tabs-row">
      <div class="tabs" role="tablist">
        <button :class="{ active: view === 'list' }" role="tab" :aria-selected="view === 'list'" @click="switchView('list')">公示台账 <b>{{ pubs.length }}</b></button>
        <button :class="{ active: view === 'pending' }" role="tab" :aria-selected="view === 'pending'" @click="switchView('pending')">待发布结果 <b>{{ approved.length }}</b></button>
      </div>
    </div>

    <template v-if="view === 'list'">
      <section class="overview">
        <div class="mini-stat aw-card"><span class="dot blue"></span><div><small>当前筛选范围内</small><b>{{ pubs.length }}</b><em>条公示记录</em></div></div>
        <div class="mini-stat aw-card"><span class="dot teal"></span><div><small>公示中</small><b>{{ overview.active }}</b><em>连续 48 小时窗口</em></div></div>
        <div class="mini-stat aw-card"><span class="dot green"></span><div><small>已归档</small><b>{{ overview.archived }}</b><em>窗口结束且无未结申诉</em></div></div>
        <div class="mini-stat aw-card"><span class="dot gray"></span><div><small>已被新版本替代</small><b>{{ overview.superseded }}</b><em>历史版本仍可追溯</em></div></div>
      </section>
      <section class="aw-card main-card">
        <form class="filters" @submit.prevent="queryPublications">
          <select v-model="filters.status" class="aw-select" aria-label="公示状态" @change="queryPublications">
            <option value="">全部状态</option><option value="PUBLICIZED">公示中</option><option value="FINALIZED">已归档</option><option value="SUPERSEDED">已被替代</option>
          </select>
          <input v-model.trim="filters.period_id" class="aw-input period-input" placeholder="考核月，如 2025-03 或 2025-H1" aria-label="考核周期" maxlength="7" />
          <button class="aw-btn aw-btn-primary">查询公示</button>
          <button type="button" class="aw-btn" @click="filters.status = ''; filters.period_id = ''; queryPublications()">重置</button>
        </form>
        <ListPage v-model:page="page" :items="pubs" :loading="loading" v-slot="{ items }">
        <div class="aw-table-wrap">
          <table class="aw-table">
            <thead><tr><th>公示编号</th><th>考核周期 / 范围</th><th>结果版本</th><th>公示窗口（Asia/Shanghai）</th><th>状态</th><th v-if="canPublish || user.role_code === 'EMPLOYEE'">操作</th></tr></thead>
            <tbody>
              <tr v-for="pub in items" :key="pub.publication_id">
                <td><b class="aw-mono pub-id">{{ pub.publication_id }}</b><small>状态版本 v{{ pub.version }} · 审批人 {{ pub.approved_by }}</small></td>
                <td><b class="period">{{ pub.period_id }}</b><small>{{ scopeText(pub.scope_type, pub.scope_id) }}</small></td>
                <td><span class="biz-version">V{{ pub.result_version }}</span><small class="aw-mono version-ref" :title="pub.version_id">{{ pub.version_id }}</small></td>
                <td><div class="window"><span>{{ fmt(pub.start_at) }}</span><i>→</i><span>{{ fmt(pub.end_at) }}</span></div><small>固定 48 小时 · 开始包含，结束不包含</small></td>
                <td><span class="aw-chip" :class="statusClass(pub.status)">{{ PUBLICATION_STATUS[pub.status] || pub.status }}</span><small><span class="phase" :class="phase(pub).cls">{{ phase(pub).label }}</span></small></td>
                <td v-if="canPublish"><button v-if="pub.status === 'PUBLICIZED'" class="aw-btn aw-btn-teal small" @click="openFinalize(pub)">归档公示</button><span v-else class="aw-muted">—</span></td>
                <td v-else-if="user.role_code === 'EMPLOYEE'">
                  <button v-if="pub.appeal_open" class="aw-btn small" @click="emit('appeal', pub.publication_id)">提交申诉</button>
                  <span v-else class="aw-muted">—</span>
                </td>
              </tr>
            </tbody>
          </table>
          <div v-if="!loading && !pubs.length" class="aw-empty"><strong>暂无可见的公示记录</strong>{{ canPublish ? '发布已终审结果后，公示会显示在这里。' : '请确认账号数据范围或稍后刷新。' }}</div>
          <div v-if="loading" class="aw-empty">正在读取公示记录…</div>
        </div>
        </ListPage>
        <div v-if="user.role_code === 'EMPLOYEE'" class="employee-tip"><span class="tip-ico">i</span><span>只显示你本人对应结果版本的公示。请注意：历史版本被标为“已被替代”后仍保留可追溯记录，不再接受新的申诉。</span></div>
      </section>
    </template>

    <section v-else class="aw-card main-card">
      <div class="pending-head"><div><h3>已通过部门终审、等待发布</h3><p>发布前系统会再次向绩效服务核验来源有效性；来源过期（SOURCE_STALE）的版本不能发布。</p></div><button class="aw-btn small" :disabled="loading" @click="loadPending">刷新待发布</button></div>
      <ListPage v-if="approved.length" v-model:page="pendingPage" :items="approved" :loading="loading" v-slot="{ items }">
      <div class="pending-grid">
        <div v-for="row in items" :key="row.version_id" class="pending-card">
          <div class="pending-top"><span class="aw-chip aw-chip-ok">已终审 · 待公示</span><span class="aw-mono round-tag">{{ row.version_id }}</span></div>
          <h4>{{ row.period_id }} <small>· {{ scopeText(row.scope_type, row.scope_id) }} · 业务版本 V{{ row.business_version }}</small></h4>
          <div class="pending-meta"><span>终审人 <b>{{ row.final_reviewer_id || '—' }}</b></span><span>当前乐观锁 <b>v{{ row.version }}</b></span><span>预审 <b>{{ row.approved_teams.length }} / {{ row.teams.length }} 队</b></span></div>
          <p v-if="row.final_comment" class="final-comment">“{{ row.final_comment }}”</p>
          <div class="pending-foot"><span class="aw-muted">发布时长度固定 48 小时，开始时刻由你设定</span><button class="aw-btn aw-btn-primary" @click="openPublish(row)">发布公示 →</button></div>
        </div>
      </div>
      </ListPage>
      <div v-else class="aw-empty"><strong>没有待发布的终审结果</strong>先到“审批待办”完成队级预审和部门终审。</div>
    </section>

    <dialog ref="publishDialog" class="aw-dialog" @cancel="busy && $event.preventDefault()">
      <form @submit.prevent="submitPublish">
        <div class="aw-dialog-head"><h3>发布 48 小时公示</h3><button type="button" class="aw-icon-btn" aria-label="关闭" :disabled="busy" @click="closePublish">×</button></div>
        <div class="aw-dialog-body">
          <div class="publish-version">
            <div><small>绩效结果版本</small><b class="aw-mono">{{ publishForm.version_id }}</b></div>
            <div><small>考核周期</small><b>{{ publishForm.period_id }}</b></div>
            <div><small>绑定范围</small><b>{{ scopeText(publishForm.scope_type, publishForm.scope_id) }}</b></div>
            <div><small>业务版本 / 审核乐观锁</small><b>V{{ publishForm.business_version }} · expected_version = {{ publishForm.expected_version }}</b></div>
          </div>
          <label class="aw-field"><span>公示开始时间（Asia/Shanghai，UTC+8）</span><input v-model="publishForm.start_at" class="aw-input" type="datetime-local" required /><small>采集精确到分钟，提交为带 +08:00 的 ISO 8601 时间。</small></label>
          <div class="window-preview"><span>结束时间 = 开始时间 + 48 小时</span><b>{{ endPreview }}</b><small>窗口为 [start_at, end_at)：开始时刻起可申诉，结束时刻不可申诉。</small></div>
          <div class="aw-alert aw-alert-info">同一范围、同一结果版本重复发布请求会返回原公示编号和原窗口，不重复计时。新版本发布后，同周期重叠范围的旧公示会标记为已被替代。</div>
          <p v-if="formError" class="aw-alert aw-alert-error" role="alert">{{ formError }}</p>
        </div>
        <div class="aw-dialog-foot"><button type="button" class="aw-btn" :disabled="busy" @click="closePublish">取消</button><button class="aw-btn aw-btn-primary" :disabled="busy">{{ busy ? '发布中…' : '确认发布公示' }}</button></div>
      </form>
    </dialog>

    <dialog ref="finalizeDialog" class="aw-dialog" @cancel="busy && $event.preventDefault()">
      <form @submit.prevent="submitFinalize">
        <div class="aw-dialog-head"><h3>归档公示</h3><button type="button" class="aw-icon-btn" aria-label="关闭" :disabled="busy" @click="closeFinalize">×</button></div>
        <div class="aw-dialog-body" v-if="finalizeTarget">
          <p class="confirm-lead">确认归档公示 <b class="aw-mono">{{ finalizeTarget.publication_id }}</b>？</p>
          <div class="finalize-facts">
            <div><small>结果版本</small><b class="aw-mono">{{ finalizeTarget.version_id }}</b></div>
            <div><small>公示窗口</small><b>{{ fmt(finalizeTarget.start_at) }} → {{ fmt(finalizeTarget.end_at) }}</b></div>
            <div><small>归档条件</small><b>窗口已结束，且所有有效申诉均已结案</b></div>
          </div>
          <label class="aw-field"><span>归档说明（可选）</span><textarea v-model="finalizeComment" class="aw-textarea" rows="3" maxlength="500" placeholder="记录归档说明"></textarea></label>
          <div v-if="finalizeTarget.appeal_open" class="aw-alert aw-alert-error">该公示仍在申诉开放窗口内；此时归档会被服务端以 PUBLICATION_ACTIVE 拒绝。请等待窗口结束。</div>
          <div v-if="formError" class="aw-alert aw-alert-error" role="alert">{{ formError }}</div>
        </div>
        <div class="aw-dialog-foot"><button type="button" class="aw-btn" :disabled="busy" @click="closeFinalize">取消</button><button class="aw-btn aw-btn-teal" :disabled="busy">{{ busy ? '归档中…' : '确认归档' }}</button></div>
      </form>
    </dialog>
  </div>
</template>

<style scoped>
.publications { display: flex; flex-direction: column; gap: 16px; }
.head-row { display: flex; justify-content: space-between; align-items: flex-end; gap: 16px; flex-wrap: wrap; }
.head-row h2 { margin: 0 0 4px; font-size: 22px; letter-spacing: .5px; color: #153251; }
.head-row p { margin: 0; color: #72879d; font-size: 13px; line-height: 1.75; max-width: 900px; }
.tabs-row { display: flex; justify-content: flex-start; }
.tabs { display: inline-flex; background: #e9f1fa; border-radius: 10px; padding: 4px; gap: 3px; }
.tabs button { border: none; background: transparent; padding: 8px 18px; border-radius: 8px; font-size: 13px; font-weight: 600; color: #617b97; cursor: pointer; }
.tabs button b { display: inline-grid; place-items: center; min-width: 20px; height: 20px; padding: 0 5px; margin-left: 4px; border-radius: 999px; background: #dbe7f4; font-size: 11px; }
.tabs button.active { background: #fff; color: #165fa9; box-shadow: 0 2px 8px rgba(23, 68, 111, .1); }
.tabs button.active b { background: #e0f0ff; color: #1564b2; }
.overview { display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 13px; }
.mini-stat { display: flex; align-items: center; gap: 12px; padding: 14px 17px; }
.mini-stat .dot { width: 10px; height: 10px; border-radius: 50%; flex: 0 0 auto; box-shadow: 0 0 0 5px rgba(47, 143, 230, .1); background: #2f8fe6; }
.mini-stat .dot.teal { background: #13a391; box-shadow: 0 0 0 5px rgba(19, 163, 145, .1); }.mini-stat .dot.green { background: #218568; box-shadow: 0 0 0 5px rgba(33, 133, 104, .1); }.mini-stat .dot.gray { background: #8c9cac; box-shadow: 0 0 0 5px rgba(140, 156, 172, .1); }
.mini-stat small { display: block; font-size: 11.5px; color: #7d92a8; }.mini-stat b { font-size: 23px; color: #163a5c; line-height: 1.25; margin-right: 4px; }.mini-stat em { font-style: normal; font-size: 11px; color: #93a5b8; }
.main-card { padding: 18px; }
.filters { display: flex; gap: 10px; flex-wrap: wrap; align-items: center; margin-bottom: 15px; }
.filters .aw-select { width: auto; min-width: 140px; }
.period-input { width: 236px; }
.pub-id { display: block; color: #14426d; font-size: 12.8px; overflow-wrap: anywhere; max-width: 220px; }
.period { display: block; color: #173958; font-size: 14px; }
td small { display: block; color: #879ab0; margin-top: 3px; font-size: 11.3px; }
.biz-version { display: inline-block; color: #0d6c5e; background: #e3f6f0; padding: 2px 8px; border-radius: 6px; font-weight: 700; font-size: 12px; }
.version-ref { max-width: 225px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.window { font-size: 12px; color: #365877; display: flex; flex-wrap: wrap; align-items: center; gap: 5px; white-space: nowrap; }.window i { font-style: normal; color: #98b0c7; }
.phase { font-size: 11px; font-weight: 600; }.phase.open { color: #078069; }.phase.ended { color: #9a6a16; }.phase.pending { color: #49769f; }.phase.muted { color: #8a9aac; }
.aw-btn.small { padding: 5px 10px; min-height: 30px; font-size: 12px; border-radius: 7px; }
.employee-tip { display: flex; gap: 8px; margin-top: 14px; padding: 11px 13px; background: #f3f9ff; border-radius: 9px; color: #5c7d9d; font-size: 12px; line-height: 1.75; }.tip-ico { display: inline-grid; place-items: center; width: 18px; height: 18px; border-radius: 50%; background: #dbeefe; color: #2173bf; flex: 0 0 auto; font-size: 10px; font-weight: 700; margin-top: 1px; }
.pending-head { display: flex; justify-content: space-between; gap: 15px; align-items: flex-start; margin-bottom: 15px; flex-wrap: wrap; }.pending-head h3 { margin: 0 0 4px; font-size: 16px; color: #214565; }.pending-head p { margin: 0; font-size: 12px; color: #8196ac; line-height: 1.75; }
.pending-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(400px, 1fr)); gap: 14px; }
.pending-card { border: 1px solid #d9e8f5; border-radius: 12px; padding: 16px 17px; background: linear-gradient(140deg, #fff, #f8fcff); }
.pending-top { display: flex; justify-content: space-between; gap: 10px; align-items: center; }.round-tag { color: #6a85a0; font-size: 11px; overflow-wrap: anywhere; }
.pending-card h4 { margin: 12px 0 8px; font-size: 17px; color: #153a5f; }.pending-card h4 small { font-size: 12px; font-weight: 400; color: #7890a8; }
.pending-meta { display: flex; flex-wrap: wrap; gap: 6px 16px; font-size: 11.5px; color: #8298ae; }.pending-meta b { color: #476989; font-weight: 600; }
.final-comment { margin: 12px 0 0; padding: 9px 11px; border-radius: 8px; background: #f0f8f5; color: #527461; font-size: 12px; line-height: 1.75; }
.pending-foot { display: flex; align-items: center; justify-content: space-between; gap: 10px; margin-top: 14px; flex-wrap: wrap; }.pending-foot .aw-muted { font-size: 11px; }
.publish-version { display: grid; grid-template-columns: 1fr 1fr; gap: 10px 14px; padding: 13px 15px; border: 1px solid #dfeaf5; border-radius: 10px; background: #f5f9fd; margin-bottom: 16px; }
.publish-version small { display: block; font-size: 11px; color: #849ab0; }.publish-version b { display: block; font-size: 12.5px; color: #275174; overflow-wrap: anywhere; margin-top: 2px; }
.window-preview { margin: 4px 0 14px; padding: 11px 13px; border-radius: 9px; background: #effaf6; border: 1px solid #c6e9dd; }.window-preview span { display: block; font-size: 11px; color: #5d8978; }.window-preview b { display: block; font-size: 15px; color: #0c6e59; margin: 2px 0; }.window-preview small { color: #7c9b8d; font-size: 11px; }
.confirm-lead { font-size: 15px; color: #234766; margin: 0 0 12px; }.confirm-lead b { color: #125889; overflow-wrap: anywhere; }
.finalize-facts { display: grid; gap: 7px; padding: 12px 14px; border-radius: 10px; background: #f4f9fd; border: 1px solid #deebf6; margin-bottom: 14px; }.finalize-facts small { display: block; color: #8299af; font-size: 11px; }.finalize-facts b { display: block; color: #315677; font-size: 12.5px; line-height: 1.65; overflow-wrap: anywhere; }
.aw-dialog-body .aw-alert { margin-top: 10px; }
@media (max-width: 760px) { .publish-version { grid-template-columns: 1fr; } .pending-grid { grid-template-columns: 1fr; } }
</style>
