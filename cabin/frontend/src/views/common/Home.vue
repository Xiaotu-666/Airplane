<script setup lang="ts">
import { computed, onMounted, reactive } from 'vue'
import { api, errorText, roleLabel, scopeLabel, type User } from '../../common/session'
import { listPublications, listReviews } from '../../api/workflow'

const props = defineProps<{ user: User }>()
const emit = defineEmits<{ navigate: [name: string] }>()
const role = computed(() => props.user.role_code)
const canApprove = computed(() => ['TEAM_LEADER', 'DEPT_REVIEWER', 'TEAM_ASSISTANT', 'AUDITOR'].includes(role.value))
const state = reactive({ loading: true, error: '', todo: 0, publications: 0, accounts: 0, showAccounts: false })
// Keep the approval card as-is; these three entry cards only show their icon and title.
const showQuickDetail = (name: string) => !['publications', 'accounts', 'personnel'].includes(name)

const quick = computed(() => {
  const items: { name: string; title: string; desc: string; glyph: string; tone: string }[] = []
  if (canApprove.value) items.push({ name: 'approvals', title: '审批待办', desc: '查看队级预审与部门终审任务，按当前轮次处理退回和通过。', glyph: '✓', tone: 'blue' })
  items.push({ name: 'publications', title: role.value === 'EMPLOYEE' ? '我的公示' : '公示管理', desc: role.value === 'DEPT_REVIEWER' ? '发布已终审结果，跟踪连续 48 小时窗口并归档。' : '查看授权范围内的正式公示版本与公示窗口。', glyph: '◎', tone: 'teal' })
  if (['SYSTEM_ADMIN', 'AUDITOR'].includes(role.value)) items.push({ name: 'accounts', title: '账号管理', desc: '维护账号、角色与数据范围；停用和重置密码会立即撤销会话。', glyph: '◈', tone: 'amber' })
  if (role.value !== 'EMPLOYEE') items.push({ name: 'personnel', title: '人员与考勤', desc: '成员 B 的组织员工、派驻、考勤与导入模块已接入统一框架。', glyph: '✈', tone: 'slate' })
  return items
})

onMounted(async () => {
  try {
    const tasks: Promise<void>[] = []
    if (canApprove.value) {
      tasks.push(listReviews({ page_size: 100 }).then((r) => {
        state.todo = r.items.filter((x) => x.available_actions.some((a) => ['PRE_REVIEW', 'FINAL_REVIEW', 'PUBLISH'].includes(a))).length
      }))
    }
    tasks.push(listPublications({ page_size: 1 }).then((r) => { state.publications = r.total }))
    if (['SYSTEM_ADMIN', 'AUDITOR'].includes(role.value)) {
      state.showAccounts = true
      tasks.push(api<{ total: number }>('/users?page_size=1').then((r) => { state.accounts = r.total }))
    }
    await Promise.all(tasks)
  } catch (e) {
    state.error = errorText(e)
  } finally {
    state.loading = false
  }
})
</script>

<template>
  <div class="home">
    <section class="welcome aw-card">
      <div class="welcome-text">
        <small>WORKSPACE · {{ roleLabel(user.role_code) }}</small>
        <h1>你好，{{ user.username }}</h1>
        <p>你当前的身份是 <b>{{ roleLabel(user.role_code) }}</b>，可访问的数据范围是 <b>{{ scopeLabel(user.scope_type, user.scope_id) }}</b>。所有权限均由网关与后端逐次校验。</p>
        <div class="welcome-chips">
          <span class="aw-chip aw-chip-info">{{ user.role_code }}</span>
          <span class="aw-chip">{{ user.scope_type }} · {{ user.scope_id }}</span>
          <span v-if="user.employee_id" class="aw-chip">员工 {{ user.employee_id }}</span>
        </div>
      </div>
      <div class="welcome-art" aria-hidden="true">
        <svg viewBox="0 0 220 150"><defs><linearGradient id="wg" x1="0" x2="1"><stop stop-color="#66b8fa"/><stop offset="1" stop-color="#1362ad"/></linearGradient></defs><circle cx="150" cy="66" r="57" fill="#e8f4ff"/><circle cx="150" cy="66" r="42" fill="none" stroke="#b9daf8" stroke-dasharray="3 6"/><path d="M21 121 166 33c8-5 16-2 12 7l-15 35-62 41-29-8-25-3c-5-1-5-4 1-7l24-11 1-36c0-5 4-6 6-2l12 28 39-3" fill="none" stroke="url(#wg)" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"/><path d="M46 94h26" stroke="#f2a93b" stroke-width="4" stroke-linecap="round"/></svg>
      </div>
    </section>

    <div v-if="state.error" class="aw-alert aw-alert-error" role="alert">{{ state.error }}</div>

    <section class="stats">
      <div v-if="canApprove" class="stat aw-card">
        <span class="stat-icon blue">✓</span><div><small>待我处理</small><strong>{{ state.loading ? '…' : state.todo }}</strong><em>审批与待发布任务</em></div>
      </div>
      <div class="stat aw-card">
        <span class="stat-icon teal">◎</span><div><small>可见公示</small><strong>{{ state.loading ? '…' : state.publications }}</strong></div>
      </div>
      <div v-if="state.showAccounts" class="stat aw-card">
        <span class="stat-icon amber">◈</span><div><small>系统账号</small><strong>{{ state.loading ? '…' : state.accounts }}</strong></div>
      </div>
      <div class="stat aw-card">
        <span class="stat-icon slate">⌘</span><div><small>统一入口</small><strong>8080</strong></div>
      </div>
    </section>

    <section class="quick">
      <h2>开始工作</h2>
      <div class="quick-grid">
        <button v-for="item in quick" :key="item.name" class="quick-card aw-card" @click="emit('navigate', item.name)">
          <span class="quick-glyph" :class="item.tone">{{ item.glyph }}</span>
          <span class="quick-text"><b>{{ item.title }}</b><small v-if="showQuickDetail(item.name)">{{ item.desc }}</small></span>
          <span v-if="showQuickDetail(item.name)" class="quick-arrow">→</span>
        </button>
      </div>
    </section>

    <section class="aw-card tip">
      <span class="tip-mark">i</span>
      <div><b>演示提示</b><p>系统业务时区为 Asia/Shanghai。公示窗口为 <code>[start_at, end_at)</code>，自 start_at 起连续 48 小时；开始时刻可以申诉，结束时刻不可申诉。全链路联调时可在部署环境注入固定业务时钟，验证历史窗口。</p></div>
    </section>
  </div>
</template>

<style scoped>
.home { display: flex; flex-direction: column; gap: 20px; }
.welcome { display: flex; align-items: center; justify-content: space-between; gap: 20px; padding: 26px 30px; overflow: hidden; background: linear-gradient(120deg, #fff 0%, #f2f9ff 74%, #e6f3ff 100%); }
.welcome-text small { color: #3e7eb7; font-size: 11px; letter-spacing: 1.6px; font-weight: 700; }
.welcome-text h1 { margin: 8px 0 10px; font-size: 28px; letter-spacing: .5px; color: #102d4f; }
.welcome-text p { margin: 0; color: #5b7591; font-size: 13.5px; line-height: 1.9; max-width: 670px; }
.welcome-text p b { color: #255d92; }
.welcome-chips { display: flex; flex-wrap: wrap; gap: 7px; margin-top: 16px; }
.welcome-art { width: 230px; flex: 0 0 auto; }
.welcome-art svg { width: 100%; display: block; }
.stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; }
.stat { display: flex; align-items: center; gap: 14px; padding: 17px 18px; }
.stat-icon { width: 43px; height: 43px; border-radius: 12px; display: grid; place-items: center; font-size: 20px; flex: 0 0 auto; }
.stat-icon.blue { background: #e7f2ff; color: #226fbe; }.stat-icon.teal { background: #e2f7f2; color: #098b79; }.stat-icon.amber { background: #fff2db; color: #b2781a; }.stat-icon.slate { background: #edf1f6; color: #546d89; }
.stat small { display: block; font-size: 12px; color: #7389a0; }
.stat strong { display: block; font-size: 25px; line-height: 1.25; color: #163454; letter-spacing: .3px; }
.stat em { display: block; font-style: normal; font-size: 11px; color: #90a2b6; }
.quick h2 { font-size: 16px; margin: 5px 0 12px; color: #3b5673; }
.quick-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(310px, 1fr)); gap: 14px; }
.quick-card { display: flex; align-items: center; gap: 14px; padding: 18px; text-align: left; cursor: pointer; color: inherit; font: inherit; transition: transform .15s, box-shadow .15s, border-color .15s; }
.quick-card:hover { transform: translateY(-2px); box-shadow: var(--aw-shadow); border-color: #b8d6f2; }
.quick-glyph { width: 45px; height: 45px; border-radius: 13px; display: grid; place-items: center; font-size: 21px; flex: 0 0 auto; }
.quick-glyph.blue { background: #e7f2ff; color: #1f6ab8; }.quick-glyph.teal { background: #e0f7f1; color: #098b79; }.quick-glyph.amber { background: #fff1d8; color: #ad7417; }.quick-glyph.slate { background: #edf1f6; color: #526d8b; }
.quick-text { flex: 1; min-width: 0; }.quick-text b { display: block; font-size: 15px; color: #183657; margin-bottom: 3px; }.quick-text small { color: #778ca3; line-height: 1.65; font-size: 12px; }
.quick-arrow { color: #9eb6ce; font-size: 18px; }
.tip { display: flex; gap: 11px; padding: 15px 18px; background: #fbfdff; }
.tip-mark { display: grid; place-items: center; width: 22px; height: 22px; border-radius: 50%; background: #e0f0ff; color: #2271c0; font-size: 12px; font-weight: 700; flex: 0 0 auto; }
.tip b { font-size: 12.5px; color: #42617f; }.tip p { margin: 4px 0 0; font-size: 12px; color: #7d91a7; line-height: 1.8; }.tip code { background: #eef4fa; border-radius: 4px; padding: 1px 5px; font-size: 11.5px; color: #3d6488; }
@media (max-width: 720px) { .welcome-art { display: none; } .welcome { padding: 22px; } .welcome-text h1 { font-size: 23px; } }
</style>
