<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { api, clearSession, errorText, newKey, roleLabel, scopeLabel, type User } from '../../common/session'

interface Account extends User {
  status: string
  version: number
  created_at?: string
  updated_at?: string
}
interface RoleInfo {
  role_code: string
  role_name: string
  allowed_actions: string[]
}
const props = defineProps<{ user: User }>()
const canWrite = computed(() => props.user.role_code === 'SYSTEM_ADMIN')
const rows = ref<Account[]>([])
const roles = ref<RoleInfo[]>([])
const total = ref(0)
const page = ref(1)
const pageSize = 20
const loading = ref(false)
const error = ref('')
const message = ref('')
const filters = reactive({ q: '', role_code: '', status: '' })
const dialog = ref<HTMLDialogElement>()
const pwDialog = ref<HTMLDialogElement>()
const mode = ref<'create' | 'edit'>('create')
const formError = ref('')
const busy = ref(false)
const form = reactive({
  user_id: '', username: '', employee_id: '', role_code: 'TEAM_ASSISTANT', scope_type: 'TEAM', scope_id: '',
  status: 'ACTIVE', expected_version: 1, initial_password: '',
})
const pw = reactive({ user_id: '', username: '', new_password: '', confirm: '', expected_version: 1 })
let lastPayload = ''
let idem = ''
let pwLast = ''
let pwIdem = ''

const scopeTypes: Record<string, string> = { ALL: '全公司', TEAM: '本队', SELF: '本人' }
const statusNames: Record<string, string> = { ACTIVE: '启用', INACTIVE: '停用' }

async function load(n = 1) {
  loading.value = true
  error.value = ''
  try {
    const q = new URLSearchParams({ page: String(n), page_size: String(pageSize) })
    for (const [k, v] of Object.entries(filters)) if (v) q.set(k, v)
    const result = await api<{ items: Account[]; total: number }>('/users?' + q)
    rows.value = result.items
    total.value = result.total
    page.value = n
  } catch (e) {
    error.value = errorText(e)
  } finally {
    loading.value = false
  }
}
async function loadRoles() {
  try {
    roles.value = (await api<{ items: RoleInfo[] }>('/roles?page_size=100')).items
  } catch (e) {
    error.value = errorText(e)
  }
}
function search() {
  message.value = ''
  load(1)
}
function resetFilters() {
  Object.assign(filters, { q: '', role_code: '', status: '' })
  load(1)
}
function scopeFor(role: string) {
  if (['SYSTEM_ADMIN', 'DEPT_REVIEWER', 'AUDITOR'].includes(role)) return 'ALL'
  if (['TEAM_LEADER', 'TEAM_ASSISTANT'].includes(role)) return 'TEAM'
  return 'SELF'
}
function roleChanged() {
  form.scope_type = scopeFor(form.role_code)
  if (form.scope_type === 'ALL') form.scope_id = 'CO-SIM'
  else if (form.scope_type === 'SELF') form.scope_id = form.employee_id
  else form.scope_id = ''
}
function employeeChanged() {
  if (form.scope_type === 'SELF') form.scope_id = form.employee_id.trim()
}
function openCreate() {
  mode.value = 'create'
  Object.assign(form, {
    user_id: '', username: '', employee_id: '', role_code: 'TEAM_ASSISTANT', scope_type: 'TEAM', scope_id: '',
    status: 'ACTIVE', expected_version: 1, initial_password: '',
  })
  formError.value = ''
  lastPayload = ''
  dialog.value?.showModal()
}
function openEdit(row: Account) {
  mode.value = 'edit'
  Object.assign(form, {
    user_id: row.user_id, username: row.username, employee_id: row.employee_id || '', role_code: row.role_code,
    scope_type: row.scope_type, scope_id: row.scope_id, status: row.status, expected_version: row.version,
    initial_password: '',
  })
  formError.value = ''
  lastPayload = ''
  dialog.value?.showModal()
}
function closeDialog() {
  if (!busy.value) dialog.value?.close()
}
async function submit() {
  if (busy.value || !canWrite.value) return
  formError.value = ''
  const body: Record<string, unknown> = {
    username: form.username.trim(), employee_id: form.employee_id.trim() || null, role_code: form.role_code,
    scope_type: form.scope_type, scope_id: form.scope_id.trim(), status: form.status,
  }
  if (mode.value === 'create') {
    body.user_id = form.user_id.trim()
    body.initial_password = form.initial_password
  } else {
    body.expected_version = form.expected_version
  }
  const payload = JSON.stringify([mode.value, form.user_id, body])
  if (payload !== lastPayload) {
    lastPayload = payload
    idem = newKey()
  }
  busy.value = true
  try {
    if (mode.value === 'create') {
      const created = await api<Account>('/users', { method: 'POST', body, idem })
      message.value = `已创建账号 ${created.username}（${roleLabel(created.role_code)}）`
    } else {
      const updated = await api<Account>('/users/' + encodeURIComponent(form.user_id), { method: 'PUT', body, idem })
      message.value = `已更新账号 ${updated.username}，角色与范围变更后旧会话已失效`
      if (updated.user_id === props.user.user_id) {
        clearSession()
        location.hash = '#/login'
        return
      }
    }
    dialog.value?.close()
    lastPayload = ''
    await load(mode.value === 'create' ? 1 : page.value)
  } catch (e) {
    formError.value = errorText(e)
  } finally {
    busy.value = false
  }
}
function openPassword(row: Account) {
  Object.assign(pw, { user_id: row.user_id, username: row.username, new_password: '', confirm: '', expected_version: row.version })
  formError.value = ''
  pwLast = ''
  pwDialog.value?.showModal()
}
async function submitPassword() {
  if (busy.value) return
  formError.value = ''
  if (pw.new_password.length < 8) {
    formError.value = '新密码至少 8 个字符'
    return
  }
  if (pw.new_password !== pw.confirm) {
    formError.value = '两次输入的新密码不一致'
    return
  }
  const body = { new_password: pw.new_password, expected_version: pw.expected_version }
  const payload = JSON.stringify([pw.user_id, body])
  if (payload !== pwLast) {
    pwLast = payload
    pwIdem = newKey()
  }
  busy.value = true
  try {
    const updated = await api<Account>('/users/' + encodeURIComponent(pw.user_id) + '/reset-password', {
      method: 'POST', body, idem: pwIdem,
    })
    pwDialog.value?.close()
    pwLast = ''
    if (updated.user_id === props.user.user_id) {
      clearSession()
      location.hash = '#/login'
      return
    }
    message.value = `已重置 ${updated.username} 的密码并撤销其现有会话`
    await load(page.value)
  } catch (e) {
    formError.value = errorText(e)
  } finally {
    busy.value = false
  }
}
function closePw() {
  if (!busy.value) pwDialog.value?.close()
}
onMounted(() => {
  load(1)
  loadRoles()
})
</script>

<template>
  <div class="accounts">
    <div class="head-row">
      <div>
        <h2>账号管理</h2>
        <p>维护登录账号、角色与数据范围。角色决定可执行动作，范围决定可见业务数据。</p>
      </div>
      <button v-if="canWrite" class="aw-btn aw-btn-primary" @click="openCreate">＋ 新建账号</button>
    </div>
    <div v-if="!canWrite" class="aw-alert aw-alert-info">审计员为只读访问，不能创建、修改账号或重置密码。</div>
    <div v-if="error" class="aw-alert aw-alert-error" role="alert">{{ error }}</div>
    <div v-if="message" class="aw-alert aw-alert-ok" role="status">{{ message }}</div>

    <section class="aw-card main-card">
      <form class="filters" @submit.prevent="search">
        <div class="search-field">
          <svg viewBox="0 0 24 24" width="17" height="17"><path fill="none" stroke="currentColor" stroke-width="1.8" d="M17 10a7 7 0 1 1-14 0 7 7 0 0 1 14 0m-2 5 6 6"/></svg>
          <input v-model.trim="filters.q" class="aw-input" placeholder="搜索登录名、账号编号或员工编号" aria-label="搜索账号" />
        </div>
        <select v-model="filters.role_code" class="aw-select" aria-label="角色" @change="search">
          <option value="">全部角色</option>
          <option v-for="r in roles" :key="r.role_code" :value="r.role_code">{{ r.role_name }}</option>
        </select>
        <select v-model="filters.status" class="aw-select" aria-label="状态" @change="search">
          <option value="">全部状态</option><option value="ACTIVE">启用</option><option value="INACTIVE">停用</option>
        </select>
        <button class="aw-btn aw-btn-primary">查询</button>
        <button type="button" class="aw-btn" @click="resetFilters">重置</button>
      </form>

      <div class="aw-table-wrap">
        <table class="aw-table">
          <thead><tr><th>账号 / 登录名</th><th>角色</th><th>数据范围</th><th>关联员工</th><th>状态</th><th>版本</th><th v-if="canWrite">操作</th></tr></thead>
          <tbody>
            <tr v-for="row in rows" :key="row.user_id">
              <td><b class="name">{{ row.username }}</b><small class="aw-mono">{{ row.user_id }}</small></td>
              <td><span class="aw-chip aw-chip-info">{{ roleLabel(row.role_code) }}</span><small class="code-name">{{ row.role_code }}</small></td>
              <td>{{ scopeLabel(row.scope_type, row.scope_id) }}</td>
              <td>{{ row.employee_id || '—' }}</td>
              <td><span class="aw-chip" :class="row.status === 'ACTIVE' ? 'aw-chip-ok' : 'aw-chip-muted'">{{ statusNames[row.status] || row.status }}</span></td>
              <td class="aw-mono">v{{ row.version }}</td>
              <td v-if="canWrite"><div class="actions"><button class="aw-btn small" @click="openEdit(row)">编辑</button><button class="aw-btn small" @click="openPassword(row)">重置密码</button></div></td>
            </tr>
          </tbody>
        </table>
        <div v-if="!loading && !rows.length" class="aw-empty"><strong>没有匹配的账号</strong>调整筛选条件或新建账号。</div>
        <div v-if="loading" class="aw-empty">正在读取账号…</div>
      </div>
      <div class="pager">
        <span>共 {{ total }} 个账号 · 第 {{ page }} / {{ Math.max(1, Math.ceil(total / pageSize)) }} 页</span>
        <div><button class="aw-btn small" :disabled="loading || page <= 1" @click="load(page - 1)">上一页</button><button class="aw-btn small" :disabled="loading || page * pageSize >= total" @click="load(page + 1)">下一页</button></div>
      </div>
    </section>

    <section class="aw-card role-cards">
      <div class="section-title"><h3>角色与职责</h3><small>系统管理员不直接取得业务审核权；业务角色不能维护账号。</small></div>
      <div class="role-grid">
        <div v-for="r in roles" :key="r.role_code" class="role-card">
          <b>{{ r.role_name }}</b><small class="aw-mono">{{ r.role_code }}</small>
          <p>{{ r.allowed_actions.slice(0, 4).join(' · ') }}</p>
        </div>
      </div>
    </section>

    <dialog ref="dialog" class="aw-dialog" @cancel="busy && $event.preventDefault()">
      <form @submit.prevent="submit">
        <div class="aw-dialog-head"><h3>{{ mode === 'create' ? '新建账号' : '编辑账号' }}</h3><button type="button" class="aw-icon-btn" aria-label="关闭" :disabled="busy" @click="closeDialog">×</button></div>
        <div class="aw-dialog-body">
          <div class="aw-form-grid">
            <label class="aw-field"><span>账号编号</span><input v-model.trim="form.user_id" class="aw-input aw-mono" :disabled="mode === 'edit'" required maxlength="100" placeholder="如 U-E0100" /><small>编号创建后不可修改</small></label>
            <label class="aw-field"><span>登录名</span><input v-model.trim="form.username" class="aw-input" required maxlength="100" autocomplete="off" /></label>
            <label class="aw-field"><span>角色</span><select v-model="form.role_code" class="aw-select" :disabled="mode === 'edit' && form.user_id === user.user_id" @change="roleChanged"><option v-for="r in roles" :key="r.role_code" :value="r.role_code">{{ r.role_name }}（{{ r.role_code }}）</option></select></label>
            <label class="aw-field"><span>数据范围</span><input class="aw-input" :value="scopeTypes[form.scope_type]" disabled /><small>由角色决定：{{ form.scope_type }}</small></label>
            <label class="aw-field full"><span>范围编号 scope_id</span><input v-model.trim="form.scope_id" class="aw-input aw-mono" required maxlength="100" :placeholder="form.scope_type === 'ALL' ? 'CO-SIM' : form.scope_type === 'TEAM' ? 'TEAM-01-01' : '本人员工编号'" @input="form.scope_type === 'TEAM' ? form.scope_id = form.scope_id.toUpperCase() : null" /><small>{{ form.scope_type === 'ALL' ? '全公司固定为 CO-SIM' : form.scope_type === 'TEAM' ? '乘务队编码，必须与角色匹配' : '员工账号的 scope_id 必须等于 employee_id，将在保存时由后端校验' }}</small></label>
            <label class="aw-field"><span>关联员工编号</span><input v-model.trim="form.employee_id" class="aw-input aw-mono" maxlength="100" placeholder="管理账号可留空" @input="employeeChanged" /></label>
            <label class="aw-field"><span>账号状态</span><select v-model="form.status" class="aw-select"><option value="ACTIVE">启用</option><option value="INACTIVE">停用</option></select></label>
            <label v-if="mode === 'create'" class="aw-field full"><span>初始密码</span><input v-model="form.initial_password" class="aw-input" type="password" required minlength="8" maxlength="72" autocomplete="new-password" placeholder="至少 8 个字符，仅用于本次创建" /><small>服务端只保存 BCrypt 哈希；页面不会回显密码。</small></label>
            <div v-else class="aw-alert aw-alert-info full">当前版本 {{ form.expected_version }}。角色、范围、状态或登录名变化会立即撤销该账号已有会话。密码请使用列表中的“重置密码”。</div>
          </div>
          <p v-if="formError" class="aw-alert aw-alert-error" role="alert">{{ formError }}</p>
        </div>
        <div class="aw-dialog-foot"><button type="button" class="aw-btn" :disabled="busy" @click="closeDialog">取消</button><button class="aw-btn aw-btn-primary" :disabled="busy">{{ busy ? '保存中…' : mode === 'create' ? '创建账号' : '保存修改' }}</button></div>
      </form>
    </dialog>

    <dialog ref="pwDialog" class="aw-dialog" @cancel="busy && $event.preventDefault()">
      <form @submit.prevent="submitPassword">
        <div class="aw-dialog-head"><h3>重置密码</h3><button type="button" class="aw-icon-btn" aria-label="关闭" :disabled="busy" @click="closePw">×</button></div>
        <div class="aw-dialog-body">
          <p class="pw-target">账号 <b>{{ pw.username }}</b> <span class="aw-mono">{{ pw.user_id }}</span></p>
          <label class="aw-field"><span>新密码</span><input v-model="pw.new_password" class="aw-input" type="password" required minlength="8" maxlength="72" autocomplete="new-password" /></label>
          <label class="aw-field"><span>确认新密码</span><input v-model="pw.confirm" class="aw-input" type="password" required maxlength="72" autocomplete="new-password" /></label>
          <div class="aw-alert aw-alert-info">重置后该账号所有现有令牌立即失效。{{ pw.user_id === user.user_id ? '这是当前登录账号，成功后将返回登录页。' : '' }}</div>
          <p v-if="formError" class="aw-alert aw-alert-error" role="alert">{{ formError }}</p>
        </div>
        <div class="aw-dialog-foot"><button type="button" class="aw-btn" :disabled="busy" @click="closePw">取消</button><button class="aw-btn aw-btn-primary" :disabled="busy">{{ busy ? '重置中…' : '确认重置' }}</button></div>
      </form>
    </dialog>
  </div>
</template>

<style scoped>
.accounts { display: flex; flex-direction: column; gap: 16px; }
.head-row { display: flex; justify-content: space-between; align-items: flex-end; gap: 16px; flex-wrap: wrap; }
.head-row h2 { margin: 0 0 4px; font-size: 22px; letter-spacing: .5px; color: #153251; }
.head-row p { margin: 0; color: #72879d; font-size: 13px; }
.main-card { padding: 18px; }
.filters { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; margin-bottom: 16px; }
.search-field { position: relative; flex: 1 1 260px; display: flex; align-items: center; }
.search-field svg { position: absolute; left: 12px; color: #8299b1; pointer-events: none; }
.search-field .aw-input { padding-left: 36px; }
.filters .aw-select { width: auto; min-width: 132px; }
.name { display: block; color: #173958; font-size: 13.5px; }
.code-name { display: block; color: #91a3b7; font-size: 10.5px; font-family: Consolas, monospace; }
td small { display: block; color: #879ab0; margin-top: 2px; }
.actions { display: flex; gap: 6px; }
.aw-btn.small { padding: 5px 10px; min-height: 30px; font-size: 12px; border-radius: 7px; }
.pager { display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap; margin-top: 14px; color: #758ca3; font-size: 12.5px; }
.pager > div { display: flex; gap: 8px; }
.role-cards { padding: 18px 20px; }
.section-title { display: flex; align-items: baseline; gap: 12px; flex-wrap: wrap; margin-bottom: 13px; }
.section-title h3 { margin: 0; font-size: 15px; color: #274766; }.section-title small { color: #8a9db2; font-size: 11.5px; }
.role-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 10px; }
.role-card { border: 1px solid #e1ebf4; border-radius: 10px; padding: 12px 13px; background: #fbfdff; }
.role-card b { display: block; color: #23496e; font-size: 13px; }.role-card small { display: block; color: #8aa0b6; font-size: 10px; margin-top: 1px; }.role-card p { margin: 7px 0 0; font-size: 10.5px; color: #7d93a9; line-height: 1.7; overflow-wrap: anywhere; }
.pw-target { margin: 0 0 15px; font-size: 13px; color: #4d6782; }.pw-target b { color: #193b5e; }.pw-target span { color: #8ba0b5; margin-left: 5px; }
.aw-dialog-body .aw-field { margin-bottom: 13px; }
.aw-dialog-body .aw-alert { margin-top: 14px; }
.full { grid-column: 1 / -1; }
@media (max-width: 700px) { .filters .aw-select { flex: 1; } }
</style>
