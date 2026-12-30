<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { ApiError, errorText, newKey, roleLabel, type User } from '../../common/session'
import ListPage from '../../common/ListPage.vue'
import {
  ACTION_LABELS, REVIEW_STATUS, allReviews, finalReview, getReview, preReview, type ReviewState,
} from '../../api/workflow'

const props = defineProps<{ user: User }>()
const emit = defineEmits<{ navigate: [name: string] }>()
const rows = ref<ReviewState[]>([])
const loading = ref(false)
const error = ref('')
const message = ref('')
const tab = ref<'todo' | 'all'>('todo')
const statusFilter = ref('')
const page = ref(1)
const dialog = ref<HTMLDialogElement>()
const detailDialog = ref<HTMLDialogElement>()
const detail = ref<ReviewState | null>(null)
const detailLoading = ref(false)
const busy = ref(false)
const formError = ref('')
const decision = reactive({
  versionId: '', action: 'PRE_REVIEW' as 'PRE_REVIEW' | 'FINAL_REVIEW', state: 'APPROVE' as 'APPROVE' | 'REJECT',
  comment: '', expected: 1, period: '', scope: '', round: 1,
})

const canAct = computed(() => ['TEAM_LEADER', 'DEPT_REVIEWER'].includes(props.user.role_code))
const statusOptions = computed(() => Object.entries(REVIEW_STATUS))
const todo = computed(() => rows.value.filter((r) => r.available_actions.some((a) => ['PRE_REVIEW', 'FINAL_REVIEW', 'PUBLISH'].includes(a))))
const filtered = computed(() => {
  let list = tab.value === 'todo' ? todo.value : rows.value.slice()
  if (statusFilter.value) list = list.filter((r) => r.status === statusFilter.value)
  const rank: Record<string, number> = { PRE_REVIEWED: 0, CALCULATED: 1, APPROVED: 2, PUBLICIZED: 3, FINALIZED: 4, SUPERSEDED: 5, STALE: 6 }
  return list.slice().sort((a, b) => (rank[a.status] ?? 9) - (rank[b.status] ?? 9) || (a.period_id + a.scope_id + a.version_id).localeCompare(b.period_id + b.scope_id + b.version_id))
})
const progressText = (r: ReviewState) => {
  const total = r.teams.length
  const done = r.approved_teams.length
  return total ? `${done} / ${total} 队通过` : '无相关乘务队'
}
const statusClass = (status: string) => ({
  'aw-chip-ok': ['APPROVED', 'FINALIZED'].includes(status),
  'aw-chip-info': ['PRE_REVIEWED', 'PUBLICIZED'].includes(status),
  'aw-chip-warn': ['CALCULATED'].includes(status),
  'aw-chip-danger': ['STALE'].includes(status),
  'aw-chip-muted': ['SUPERSEDED'].includes(status),
})
const scopeText = (r: ReviewState) => r.scope_type === 'ALL' ? '全公司' : `${r.scope_type} · ${r.scope_id}`
const fmt = (iso: string | null | undefined) => iso ? new Date(iso).toLocaleString('zh-CN', { hour12: false, timeZone: 'Asia/Shanghai' }) : '—'

async function load() {
  loading.value = true
  error.value = ''
  try {
    rows.value = await allReviews()
  } catch (e) {
    error.value = errorText(e)
  } finally {
    loading.value = false
  }
}
function switchTab(next: 'todo' | 'all') {
  tab.value = next
  page.value = 1
  message.value = ''
}
function openDecision(row: ReviewState, action: 'PRE_REVIEW' | 'FINAL_REVIEW') {
  Object.assign(decision, { versionId: row.version_id, action, state: 'APPROVE', comment: '', expected: row.version,
    period: row.period_id, scope: `${row.scope_type} · ${row.scope_id}`, round: row.round_no })
  formError.value = ''
  dialog.value?.showModal()
}
function closeDecision() {
  if (!busy.value) dialog.value?.close()
}
async function submitDecision() {
  if (busy.value) return
  formError.value = ''
  if (decision.state === 'REJECT' && !decision.comment.trim()) {
    formError.value = '退回或驳回时必须填写原因，审批轨迹会保留该说明。'
    return
  }
  busy.value = true
  try {
    const result = decision.action === 'PRE_REVIEW'
      ? await preReview(decision.versionId, decision.state, decision.comment.trim(), decision.expected, newKey())
      : await finalReview(decision.versionId, decision.state, decision.comment.trim(), decision.expected, newKey())
    message.value = `${decision.action === 'PRE_REVIEW' ? '队级预审' : '部门终审'}${decision.state === 'APPROVE' ? '通过' : '退回'}：${decision.versionId} → ${REVIEW_STATUS[result.status] || result.status}（版本 v${result.version}）`
    dialog.value?.close()
    await load()
  } catch (e) {
    formError.value = errorText(e)
    if (e instanceof ApiError && (e.status === 409 || e.status === 403)) await load()
  } finally {
    busy.value = false
  }
}
async function openDetail(row: ReviewState) {
  detail.value = row
  detailLoading.value = true
  detailDialog.value?.showModal()
  try {
    detail.value = await getReview(row.version_id)
  } catch (e) {
    error.value = errorText(e)
  } finally {
    detailLoading.value = false
  }
}
const actionLabel = (action: string) => ACTION_LABELS[action] || action
const historyComment = (a: { comment: string | null }) => a.comment || '—'
onMounted(load)
</script>

<template>
  <div class="approvals">
    <div class="head-row">
      <div>
        <h2>审批待办</h2>
        <p>结果版本先完成相关乘务队的队级预审，再由部门审核人终审。每次操作都带乐观锁版本，历史轨迹完整保留。</p>
      </div>
      <button class="aw-btn" :disabled="loading" @click="load">↻ 刷新</button>
    </div>
    <div class="flow-tip aw-card">
      <div class="flow-step"><b>候选结果</b><small>绩效服务实际核算</small></div><i>→</i>
      <div class="flow-step"><b>队级预审</b><small>相关乘务队逐队通过</small></div><i>→</i>
      <div class="flow-step"><b>部门终审</b><small>不得为提交 / 预审人</small></div><i>→</i>
      <div class="flow-step"><b>公示发布</b><small>绑定不可变结果版本</small></div><i>→</i>
      <div class="flow-step"><b>归档</b><small>48 小时结束且无未结申诉</small></div>
    </div>
    <div v-if="error" class="aw-alert aw-alert-error" role="alert">{{ error }}</div>
    <div v-if="message" class="aw-alert aw-alert-ok" role="status">{{ message }}</div>

    <section class="aw-card main-card">
      <div class="toolbar">
        <div class="tabs" role="tablist">
          <button :class="{ active: tab === 'todo' }" role="tab" :aria-selected="tab === 'todo'" @click="switchTab('todo')">待我处理 <b>{{ todo.length }}</b></button>
          <button :class="{ active: tab === 'all' }" role="tab" :aria-selected="tab === 'all'" @click="switchTab('all')">全部可见 <b>{{ rows.length }}</b></button>
        </div>
        <select v-model="statusFilter" class="aw-select status-select" aria-label="按状态筛选" @change="page = 1">
          <option value="">全部状态</option>
          <option v-for="[k, v] in statusOptions" :key="k" :value="k">{{ v }}</option>
        </select>
      </div>
      <div v-if="!canAct && tab === 'todo'" class="aw-alert aw-alert-info">{{ roleLabel(user.role_code) }}为只读视图；请切换到“全部可见”查看授权范围内的结果审核记录。</div>

      <ListPage v-model:page="page" :items="filtered" :loading="loading" v-slot="{ items }">
      <div class="aw-table-wrap">
        <table class="aw-table">
          <thead><tr><th>结果版本</th><th>考核周期 / 范围</th><th>审核状态</th><th>预审进度</th><th>轮次</th><th>乐观锁</th><th>操作</th></tr></thead>
          <tbody>
            <tr v-for="row in items" :key="row.version_id" :class="{ actionable: row.available_actions.length > 0 }">
              <td><b class="version-id">{{ row.version_id }}</b><small class="aw-mono">业务版本 V{{ row.business_version }} · <span :class="{ stale: row.stale }">{{ row.calc_status }}</span></small></td>
              <td><b class="period">{{ row.period_id }}</b><small>{{ scopeText(row) }}</small></td>
              <td><span class="aw-chip" :class="statusClass(row.status)">{{ REVIEW_STATUS[row.status] || row.status }}</span><small v-if="row.available_actions.includes('PRE_REVIEW')">轮到你所在乘务队</small><small v-else-if="row.available_actions.includes('FINAL_REVIEW')">全部预审已完成</small><small v-else-if="row.available_actions.includes('PUBLISH')">可发布公示</small></td>
              <td>
                <div class="progress"><div class="bar"><span :style="{ width: (row.teams.length ? row.approved_teams.length / row.teams.length * 100 : 0) + '%' }"></span></div><b>{{ progressText(row) }}</b></div>
                <div class="team-dots"><span v-for="t in row.teams" :key="t" class="aw-chip" :class="row.approved_teams.includes(t) ? 'aw-chip-ok' : 'aw-chip-muted'">{{ t }}</span></div>
              </td>
              <td><span class="round">第 {{ row.round_no }} 轮</span></td>
              <td class="aw-mono">v{{ row.version }}</td>
              <td>
                <div class="actions">
                  <button v-if="row.available_actions.includes('PRE_REVIEW')" class="aw-btn aw-btn-primary small" @click="openDecision(row, 'PRE_REVIEW')">开始预审</button>
                  <button v-if="row.available_actions.includes('FINAL_REVIEW')" class="aw-btn aw-btn-primary small" @click="openDecision(row, 'FINAL_REVIEW')">部门终审</button>
                  <button v-if="row.available_actions.includes('PUBLISH')" class="aw-btn aw-btn-teal small" @click="emit('navigate', 'publications')">去发布</button>
                  <button v-if="row.available_actions.includes('FINALIZE')" class="aw-btn small" @click="emit('navigate', 'publications')">去归档</button>
                  <button class="aw-btn small" @click="openDetail(row)">详情</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
        <div v-if="!loading && !filtered.length" class="aw-empty"><strong>{{ tab === 'todo' ? '当前没有需要你处理的审批' : '没有符合条件的审核记录' }}</strong>{{ tab === 'todo' ? '新的候选结果产生或轮到你所在队预审时会出现在这里。' : '可以调整状态筛选，或稍后刷新。' }}</div>
        <div v-if="loading" class="aw-empty">正在读取审核任务…</div>
      </div>
      </ListPage>
    </section>

    <dialog ref="dialog" class="aw-dialog" @cancel="busy && $event.preventDefault()">
      <form @submit.prevent="submitDecision">
        <div class="aw-dialog-head"><h3>{{ decision.action === 'PRE_REVIEW' ? '队级预审' : '部门终审' }}</h3><button type="button" class="aw-icon-btn" aria-label="关闭" :disabled="busy" @click="closeDecision">×</button></div>
        <div class="aw-dialog-body">
          <div class="decision-context">
            <div><small>结果版本</small><b class="aw-mono">{{ decision.versionId }}</b></div>
            <div><small>考核月 / 范围</small><b>{{ decision.period }} · {{ decision.scope }}</b></div>
            <div><small>当前轮次 / 乐观锁</small><b>第 {{ decision.round }} 轮 · expected_version = {{ decision.expected }}</b></div>
          </div>
          <div class="decision-options" role="radiogroup" aria-label="审批结论">
            <label :class="{ chosen: decision.state === 'APPROVE', approve: true }"><input type="radio" value="APPROVE" v-model="decision.state" /><span><b>通过</b><small>{{ decision.action === 'PRE_REVIEW' ? '本队预审通过；全部相关队通过后自动进入待终审。' : '终审通过后结果进入“待公示”，可发布 48 小时公示。' }}</small></span></label>
            <label :class="{ chosen: decision.state === 'REJECT', reject: true }"><input type="radio" value="REJECT" v-model="decision.state" /><span><b>退回 / 驳回</b><small>{{ decision.action === 'PRE_REVIEW' ? '记录原因并退回候选状态，开启新一轮全部队伍预审。' : '记录原因并退回候选状态，需要重新完成队级预审。' }}</small></span></label>
          </div>
          <label class="aw-field"><span>审批意见 <em v-if="decision.state === 'REJECT'">*</em></span><textarea v-model="decision.comment" class="aw-textarea" rows="4" maxlength="1900" :required="decision.state === 'REJECT'" placeholder="通过可填写说明；退回 / 驳回必须说明原因。"></textarea><small>{{ decision.comment.length }} / 1900</small></label>
          <div class="aw-alert aw-alert-info">提交时将校验 expected_version={{ decision.expected }}；若其他人已处理导致版本变化，本次操作返回 409，不会覆盖他人的结果。</div>
          <p v-if="formError" class="aw-alert aw-alert-error" role="alert">{{ formError }}</p>
        </div>
        <div class="aw-dialog-foot"><button type="button" class="aw-btn" :disabled="busy" @click="closeDecision">取消</button><button class="aw-btn" :class="decision.state === 'APPROVE' ? 'aw-btn-primary' : 'aw-btn-danger'" :disabled="busy">{{ busy ? '提交中…' : decision.state === 'APPROVE' ? '确认通过' : '确认退回' }}</button></div>
      </form>
    </dialog>

    <dialog ref="detailDialog" class="aw-dialog detail-dialog">
      <div class="aw-dialog-head"><h3>审核详情 <small class="aw-mono" v-if="detail">{{ detail.version_id }}</small></h3><button type="button" class="aw-icon-btn" aria-label="关闭" @click="detailDialog?.close()">×</button></div>
      <div class="aw-dialog-body" v-if="detail">
        <div class="detail-summary">
          <div><small>状态</small><span class="aw-chip" :class="statusClass(detail.status)">{{ REVIEW_STATUS[detail.status] || detail.status }}</span></div>
          <div><small>考核月 / 范围</small><b>{{ detail.period_id }} · {{ scopeText(detail) }}</b></div>
          <div><small>当前状态版本</small><b>v{{ detail.version }} · 第 {{ detail.round_no }} 轮</b></div>
          <div><small>提交人 / 终审人</small><b>{{ detail.submitted_by || '—' }} / {{ detail.final_reviewer_id || '—' }}</b></div>
        </div>
        <div v-if="detail.stale" class="aw-alert aw-alert-error">绩效来源状态为 {{ detail.calc_status }}，当前版本不可审核或发布，需要重新核算生成新的候选版本。</div>
        <h4>相关乘务队</h4>
        <div class="team-dots"><span v-for="t in detail.teams" :key="t" class="aw-chip" :class="detail.approved_teams.includes(t) ? 'aw-chip-ok' : 'aw-chip-muted'">{{ detail.approved_teams.includes(t) ? '✓ ' : '○ ' }}{{ t }}</span></div>
        <h4>本轮预审（第 {{ detail.round_no }} 轮）</h4>
        <div v-if="detail.pre_reviews.length" class="mini-list">
          <div v-for="p in detail.pre_reviews" :key="p.team_id" class="mini-row"><span class="aw-chip" :class="p.decision === 'APPROVE' ? 'aw-chip-ok' : 'aw-chip-danger'">{{ p.decision === 'APPROVE' ? '通过' : '退回' }}</span><b>{{ p.team_id }}</b><span class="aw-muted">{{ p.reviewer_id }}</span><span class="aw-muted">{{ fmt(p.decided_at) }}</span><p>{{ p.comment || '—' }}</p></div>
        </div>
        <div v-else class="aw-empty small">本轮暂无队伍提交预审意见。</div>
        <template v-if="detail.final_comment">
          <h4>部门终审意见</h4><div class="comment-bubble">{{ detail.final_comment }}<small>{{ detail.final_reviewer_id }} · {{ fmt(detail.final_decided_at) }}</small></div>
        </template>
        <h4>操作轨迹</h4>
        <div v-if="detail.history && detail.history.length" class="history">
          <div v-for="a in detail.history" :key="a.action_id" class="history-row">
            <span class="dot" :class="a.decision === 'REJECT' ? 'red' : 'green'"></span>
            <div><b>{{ actionLabel(a.step) }} {{ a.decision === 'APPROVE' ? '通过' : a.decision === 'REJECT' ? '退回' : '' }}</b><small>{{ a.actor_id }}（{{ roleLabel(a.actor_role) }}）· {{ fmt(a.occurred_at) }} · {{ a.before_status }} → {{ a.after_status }} · v{{ a.before_version }}→v{{ a.after_version }}</small><p v-if="a.comment">{{ historyComment(a) }}</p></div>
            <span class="aw-mono trace" :title="a.trace_id">{{ a.trace_id.slice(0, 8) }}…</span>
          </div>
        </div>
        <div v-else class="aw-empty small">尚无审核操作记录。</div>
        <div v-if="detail.publication" class="pub-link"><b>关联公示</b> <span class="aw-mono">{{ detail.publication.publication_id }}</span> · {{ detail.publication.status }} · v{{ detail.publication.version }} <button class="aw-btn small" @click="detailDialog?.close(); emit('navigate', 'publications')">查看公示</button></div>
        <div v-if="detailLoading" class="aw-muted">正在刷新最新详情…</div>
      </div>
      <div v-else class="aw-empty">正在读取详情…</div>
    </dialog>
  </div>
</template>

<style scoped>
.approvals { display: flex; flex-direction: column; gap: 16px; }
.head-row { display: flex; justify-content: space-between; align-items: flex-end; gap: 16px; flex-wrap: wrap; }
.head-row h2 { margin: 0 0 4px; font-size: 22px; letter-spacing: .5px; color: #153251; }
.head-row p { margin: 0; color: #72879d; font-size: 13px; line-height: 1.75; max-width: 850px; }
.flow-tip { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; padding: 14px 20px; background: linear-gradient(110deg, #fbfdff, #f0f8ff); }
.flow-step { min-width: 110px; }.flow-step b { display: block; color: #1e4c7c; font-size: 13px; }.flow-step small { display: block; color: #7d95ae; font-size: 11px; margin-top: 2px; }
.flow-tip i { color: #a2bdd8; font-style: normal; font-size: 17px; }
.main-card { padding: 18px; }
.toolbar { display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap; margin-bottom: 15px; }
.tabs { display: inline-flex; background: #f0f5fb; border-radius: 10px; padding: 4px; gap: 3px; }
.tabs button { border: none; background: transparent; padding: 8px 16px; border-radius: 8px; font-size: 13px; font-weight: 600; color: #617b97; cursor: pointer; }
.tabs button b { display: inline-grid; place-items: center; min-width: 20px; height: 20px; padding: 0 5px; margin-left: 4px; border-radius: 999px; background: #dfe9f4; font-size: 11px; }
.tabs button.active { background: #fff; color: #165fa9; box-shadow: 0 2px 8px rgba(23, 68, 111, .1); }
.tabs button.active b { background: #e0f0ff; color: #1564b2; }
.status-select { width: auto; min-width: 182px; }
.version-id { display: block; color: #163e68; font-family: Consolas, monospace; font-size: 12.8px; overflow-wrap: anywhere; max-width: 230px; }
.period { display: block; font-size: 14px; color: #173958; }
td small { display: block; color: #879ab0; margin-top: 2px; font-size: 11.3px; }
td small.stale { color: #b33b31; }
.progress { display: flex; align-items: center; gap: 8px; min-width: 160px; }.bar { width: 72px; height: 6px; background: #e5edf6; border-radius: 5px; overflow: hidden; flex: 0 0 auto; }.bar span { display: block; height: 100%; background: linear-gradient(90deg, #31b9a3, #1c99d0); border-radius: 5px; }.progress b { font-size: 11.5px; font-weight: 600; color: #4c6a87; white-space: nowrap; }
.team-dots { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 6px; max-width: 260px; }.team-dots .aw-chip { font-size: 10px; padding: 1px 6px; }
.round { font-size: 12px; color: #6b849d; white-space: nowrap; }
.actions { display: flex; gap: 6px; flex-wrap: wrap; min-width: 100px; }
.aw-btn.small { padding: 5px 10px; min-height: 30px; font-size: 12px; border-radius: 7px; }
.decision-context { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-bottom: 16px; padding: 12px 14px; background: #f4f8fd; border-radius: 10px; border: 1px solid #e0ebf5; }
.decision-context div { min-width: 0; }.decision-context small { display: block; font-size: 11px; color: #859ab0; }.decision-context b { display: block; font-size: 12.5px; color: #214a73; overflow-wrap: anywhere; margin-top: 2px; }
.decision-options { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-bottom: 16px; }
.decision-options label { display: flex; gap: 9px; align-items: flex-start; border: 1.5px solid #dce7f1; border-radius: 11px; padding: 12px; cursor: pointer; background: #fff; transition: all .15s; }
.decision-options label input { margin-top: 4px; accent-color: #1b77c8; }
.decision-options label span b { display: block; color: #385671; font-size: 13px; }.decision-options label span small { display: block; margin-top: 3px; font-size: 11px; line-height: 1.65; color: #8095aa; }
.decision-options label.approve.chosen { border-color: #66c5b3; background: #effbf7; box-shadow: 0 0 0 3px rgba(26, 157, 136, .09); }.decision-options label.approve.chosen b { color: #08745f; }
.decision-options label.reject.chosen { border-color: #eba8a0; background: #fff6f4; box-shadow: 0 0 0 3px rgba(197, 59, 50, .07); }.decision-options label.reject.chosen b { color: #a5332a; }
.aw-dialog-body .aw-field { margin-bottom: 14px; }.aw-dialog-body .aw-field em { color: #b7342b; font-style: normal; }.aw-dialog-body .aw-alert { margin-bottom: 10px; }
.detail-dialog { width: min(850px, 95vw); }
.detail-dialog h3 small { font-weight: 500; color: #8299b1; font-size: 11px; margin-left: 8px; }
.detail-summary { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 10px; margin-bottom: 14px; padding: 13px 15px; background: #f5f9fd; border-radius: 10px; border: 1px solid #e1ebf4; }
.detail-summary small { display: block; color: #8499ae; font-size: 11px; margin-bottom: 3px; }.detail-summary b { font-size: 12.5px; color: #284d73; overflow-wrap: anywhere; }
.detail-dialog h4 { font-size: 13px; color: #365876; margin: 18px 0 8px; padding-left: 9px; border-left: 3px solid #62a8e8; }
.mini-list { display: flex; flex-direction: column; gap: 6px; }
.mini-row { display: flex; flex-wrap: wrap; gap: 8px 10px; align-items: center; padding: 9px 11px; border: 1px solid #e2ecf5; border-radius: 8px; background: #fcfdff; font-size: 12px; }
.mini-row p { flex: 1 0 100%; margin: 0; color: #6d8399; font-size: 12px; line-height: 1.7; }
.comment-bubble { padding: 11px 13px; background: #f0f8ff; border: 1px solid #d5e8fa; border-radius: 9px; color: #31577a; font-size: 12.5px; line-height: 1.75; }.comment-bubble small { display: block; color: #819bb5; margin-top: 5px; font-size: 11px; }
.history { display: flex; flex-direction: column; }.history-row { position: relative; display: flex; gap: 10px; padding: 0 0 14px 4px; font-size: 12px; }.history-row .dot { width: 8px; height: 8px; border-radius: 50%; background: #2ca38e; flex: 0 0 auto; margin-top: 5px; box-shadow: 0 0 0 3px #e3f6f1; }.history-row .dot.red { background: #cf5a50; box-shadow: 0 0 0 3px #fdeae8; }
.history-row > div { flex: 1; min-width: 0; }.history-row b { display: block; color: #345570; font-size: 12.5px; }.history-row small { display: block; color: #8197ad; font-size: 11px; line-height: 1.7; }.history-row p { margin: 4px 0 0; color: #5a748f; font-size: 12px; line-height: 1.75; }
.history-row .trace { color: #9aaec0; font-size: 10.5px; white-space: nowrap; }
.pub-link { margin-top: 16px; padding: 11px 13px; border-radius: 9px; background: #eff9f5; border: 1px solid #c6e9dd; color: #316653; font-size: 12px; display: flex; align-items: center; gap: 7px; flex-wrap: wrap; }.pub-link .aw-btn { margin-left: auto; }
.aw-empty.small { padding: 18px 8px; font-size: 12px; }
@media (max-width: 720px) { .decision-context, .decision-options { grid-template-columns: 1fr; } .flow-tip i { display: none; } .flow-step { flex: 1 1 120px; } }
</style>
