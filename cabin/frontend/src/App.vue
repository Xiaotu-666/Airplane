<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import Login from './views/identity/Login.vue'
import Home from './views/common/Home.vue'
import Accounts from './views/identity/Accounts.vue'
import Approvals from './views/workflow/Approvals.vue'
import Publications from './views/workflow/Publications.vue'
import Directory from './views/personnel/Directory.vue'
import EventApp from './EventApp.vue'
import AuditTrail from './views/workflow/AuditTrail.vue'
import {
  ApiError, ROLE_HOME, clearSession, errorText, logout, refreshMe, roleLabel, scopeLabel, session, type User,
} from './common/session'

interface NavItem { name: string; label: string; icon: string; hint: string }
const route = ref('home')
const startupError = ref('')
const booting = ref(true)
const appealPublication = ref('')

const navItems = computed<NavItem[]>(() => {
  const role = session.user?.role_code
  const items: NavItem[] = [{ name: 'home', label: '工作台', icon: '⌂', hint: '总览与快捷入口' }]
  if (role && ['TEAM_LEADER', 'TEAM_ASSISTANT', 'DEPT_REVIEWER', 'AUDITOR'].includes(role)) {
    items.push({ name: 'approvals', label: role === 'AUDITOR' || role === 'TEAM_ASSISTANT' ? '审核记录' : '审批待办', icon: '✓', hint: '预审 · 终审 · 退回' })
  }
  items.push({ name: 'publications', label: role === 'EMPLOYEE' ? '结果公示' : '公示管理', icon: '◎', hint: '48 小时公示 · 归档' })
  if (role) items.push({ name: 'performance', label: '绩效查询', icon: '◇', hint: '核算 · 排名 · 得分明细' })
  if (role && ['TEAM_ASSISTANT', 'TEAM_LEADER', 'DEPT_REVIEWER', 'AUDITOR'].includes(role)) {
    items.push({ name: 'events', label: '奖惩事件', icon: '▤', hint: '登记 · 规则 · 审核' })
  }
  if (role && ['EMPLOYEE', 'TEAM_LEADER', 'DEPT_REVIEWER', 'AUDITOR'].includes(role)) {
    items.push({ name: 'appeals', label: role === 'EMPLOYEE' ? '我的申诉' : '申诉处理', icon: '↻', hint: '调查与更正进度' })
  }
  if (role && ['SYSTEM_ADMIN', 'AUDITOR'].includes(role)) items.push({ name: 'accounts', label: '账号管理', icon: '◈', hint: '账号 · 角色 · 范围' })
  if (role === 'AUDITOR') items.push({ name: 'audits', label: '跨服务审计', icon: '◉', hint: '按追踪 ID 查询' })
  if (role && role !== 'EMPLOYEE') items.push({ name: 'personnel', label: '人员与考勤', icon: '✈', hint: '组织 · 派驻 · 考勤' })
  return items
})
const activeItem = computed(() => navItems.value.find((i) => i.name === route.value))
const pageTitle = computed(() => activeItem.value?.label || (route.value === 'login' ? '登录' : '工作台'))
const pageHint = computed(() => activeItem.value?.hint || '统一身份与绩效协同')
const allowed = computed(() => navItems.value.some((i) => i.name === route.value) || route.value === 'login')

function readRoute(): string {
  const raw = location.hash.replace(/^#\/?/, '').split('?')[0]
  return raw || 'home'
}
function onHash() {
  route.value = readRoute()
  if (route.value !== 'appeals') appealPublication.value = ''
  if (!session.token) route.value = 'login'
}
function startAppeal(publicationId: string) {
  appealPublication.value = publicationId
  navigate('appeals')
}
function navigate(name: string) {
  if (location.hash !== '#/' + name) location.hash = '#/' + name
  else route.value = name
}
function onLoggedIn(user: User) {
  startupError.value = ''
  navigate(ROLE_HOME[user.role_code] || 'home')
}
async function doLogout() {
  await logout()
  route.value = 'login'
  if (location.hash !== '#/login') location.hash = '#/login'
}
onMounted(async () => {
  window.addEventListener('hashchange', onHash)
  if (session.token) {
    try {
      await refreshMe()
    } catch (e) {
      if (e instanceof ApiError && [401, 403].includes(e.status)) clearSession()
      else startupError.value = errorText(e)
    }
  }
  session.ready = true
  booting.value = false
  route.value = readRoute()
  if (!session.token) {
    route.value = 'login'
    return
  }
  if (route.value === 'login' || !navItems.value.some((i) => i.name === route.value)) {
    navigate(ROLE_HOME[session.user?.role_code || ''] || 'home')
  }
})
onBeforeUnmount(() => window.removeEventListener('hashchange', onHash))
</script>

<template>
  <div v-if="booting || !session.ready" class="boot-screen"><span class="boot-plane">✈</span><p>正在检查登录状态…</p></div>
  <Login v-else-if="!session.token || !session.user || route === 'login'" @logged-in="onLoggedIn" />
  <div v-else class="aw-shell">
    <div class="aw-side">
      <a class="aw-brand" href="#/home" aria-label="返回工作台">
        <span class="aw-logo" aria-hidden="true">
          <svg viewBox="0 0 64 64" width="30" height="30"><path fill="#fff" d="M8 33 56 8 40 56 29 37 8 33Zm24 4 10-19-21 13 11 6Z"/></svg>
        </span>
        <span><b>云岚航空</b><small>CABIN MANAGEMENT</small></span>
      </a>
      <div class="aw-side-label">工作空间</div>
      <nav class="aw-nav" aria-label="主导航">
        <a v-for="item in navItems" :key="item.name" :href="'#/' + item.name" class="aw-nav-item" :class="{ active: route === item.name }">
          <span class="aw-nav-icon">{{ item.icon }}</span><span class="aw-nav-text"><b>{{ item.label }}</b><small>{{ item.hint }}</small></span>
        </a>
      </nav>
      <div class="aw-side-bottom">
        <div class="aw-user-card">
          <span class="aw-avatar">{{ session.user.username.slice(0, 1).toUpperCase() }}</span>
          <div><b>{{ session.user.username }}</b><small>{{ roleLabel(session.user.role_code) }} · {{ scopeLabel(session.user.scope_type, session.user.scope_id) }}</small></div>
        </div>
        <button class="aw-logout" @click="doLogout"><span>⎋</span> 退出登录</button>
      </div>
      <div class="aw-side-foot">CABIN-1.1 · 云岚航空（虚构）<br />统一网关 · 五微服务协同</div>
    </div>

    <div class="aw-main">
      <div class="aw-topbar">
        <div class="aw-breadcrumb"><span>客舱管理</span><i>/</i><b>{{ pageTitle }}</b></div>
        <div class="aw-top-right">
          <span class="aw-live"><i></i> 网关已连接</span>
          <span class="aw-role-chip">{{ roleLabel(session.user.role_code) }}</span>
        </div>
      </div>
      <div class="aw-content">
        <div v-if="startupError" class="aw-alert aw-alert-error" role="alert">{{ startupError }}</div>
        <Home v-if="route === 'home'" :user="session.user" @navigate="navigate" />
        <Accounts v-else-if="route === 'accounts' && allowed" :user="session.user" />
        <Approvals v-else-if="route === 'approvals' && allowed" :user="session.user" @navigate="navigate" />
        <Publications v-else-if="route === 'publications' && allowed" :user="session.user" @appeal="startAppeal" />
        <Directory v-else-if="route === 'personnel' && allowed" :initial-token="session.token" :embedded="true" />
        <EventApp v-else-if="['events', 'appeals'].includes(route) && allowed" :key="route" embedded :initial-tab="route" :publication-id="appealPublication" />
        <AuditTrail v-else-if="route === 'audits' && allowed" />
        <iframe v-else-if="route === 'performance' && allowed" class="performance-frame" title="绩效管理" src="/performance/index.html?embedded=1" />
        <div v-else class="aw-card forbidden">
          <div class="forbidden-icon">⛔</div>
          <h3>当前账号无权访问该页面</h3>
          <p>你的角色是 {{ roleLabel(session.user.role_code) }}，数据范围 {{ scopeLabel(session.user.scope_type, session.user.scope_id) }}。页面入口被隐藏只是提示，服务端仍会逐次校验权限。</p>
          <button class="aw-btn aw-btn-primary" @click="navigate('home')">返回工作台</button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.boot-screen { min-height: 100vh; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 12px; color: #6d87a2; background: #f3f7fc; font-size: 13px; }
.boot-plane { font-size: 34px; color: #2279c8; animation: float 1.5s ease-in-out infinite alternate; }
@keyframes float { to { transform: translateY(-6px); } }
.aw-shell { display: flex; min-height: 100vh; background: radial-gradient(1100px 500px at 85% -10%, #e8f3ff 0%, transparent 58%), #f3f7fc; }
.aw-side { width: 250px; flex: 0 0 250px; min-height: 100vh; padding: 25px 15px 18px; box-sizing: border-box; display: flex; flex-direction: column; color: #dce9f6; background: radial-gradient(360px 300px at 0% 0%, #1b4c7c 0%, transparent 70%), linear-gradient(175deg, #0a1e39 0%, #0e2948 55%, #0b203b 100%); position: sticky; top: 0; align-self: flex-start; height: 100vh; overflow: auto; }
.aw-brand { display: flex; align-items: center; gap: 10px; padding: 0 9px 25px; text-decoration: none; color: inherit; }
.aw-logo { width: 42px; height: 42px; display: grid; place-items: center; border-radius: 12px; background: linear-gradient(145deg, #2e93e8, #1761ab); box-shadow: 0 7px 20px rgba(0, 10, 28, .35); flex: 0 0 auto; }
.aw-brand b { display: block; font-size: 19px; letter-spacing: 2.5px; color: #fff; }
.aw-brand small { display: block; font-size: 8.5px; letter-spacing: 1.6px; color: #7fa8cd; margin-top: 2px; }
.aw-side-label { font-size: 10px; letter-spacing: 1.7px; color: #607f9f; padding: 0 12px 8px; }
.aw-nav { display: flex; flex-direction: column; gap: 4px; }
.aw-nav-item { display: flex; align-items: center; gap: 10px; padding: 10px 11px; border-radius: 10px; color: #b7cee3; text-decoration: none; transition: background .15s, color .15s; border: 1px solid transparent; }
.aw-nav-item:hover { background: rgba(113, 180, 240, .09); color: #eef8ff; }
.aw-nav-item.active { background: linear-gradient(100deg, rgba(61, 148, 231, .28), rgba(52, 131, 208, .08)); color: #fff; border-color: rgba(128, 197, 255, .2); box-shadow: inset 3px 0 0 #5eb8ff; }
.aw-nav-icon { display: grid; place-items: center; width: 27px; height: 27px; border-radius: 8px; background: rgba(255, 255, 255, .06); font-size: 15px; flex: 0 0 auto; }
.aw-nav-item.active .aw-nav-icon { background: rgba(101, 188, 255, .22); color: #aaddff; }
.aw-nav-text b { display: block; font-size: 13px; font-weight: 600; letter-spacing: .3px; }.aw-nav-text small { display: block; font-size: 10px; color: #7896b4; margin-top: 1px; }.aw-nav-item.active .aw-nav-text small { color: #a3c5e4; }
.aw-side-bottom { margin-top: auto; padding-top: 22px; }
.aw-user-card { display: flex; gap: 9px; align-items: center; padding: 10px; border-radius: 11px; background: rgba(255, 255, 255, .055); border: 1px solid rgba(173, 212, 246, .11); }
.aw-avatar { width: 32px; height: 32px; display: grid; place-items: center; border-radius: 50%; flex: 0 0 auto; background: linear-gradient(145deg, #ffcc78, #e79a34); color: #3d2a0d; font-weight: 700; font-size: 13px; }
.aw-user-card b { display: block; color: #e5f1fc; font-size: 11.5px; max-width: 160px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }.aw-user-card small { display: block; color: #84a4c1; font-size: 9.5px; margin-top: 2px; line-height: 1.5; max-width: 160px; }
.aw-logout { margin-top: 9px; width: 100%; display: flex; align-items: center; justify-content: center; gap: 7px; padding: 8px; border: 1px solid rgba(170, 207, 238, .15); border-radius: 9px; background: transparent; color: #a9c3dc; font-size: 12px; cursor: pointer; }
.aw-logout:hover { background: rgba(255, 255, 255, .07); color: #fff; }
.aw-side-foot { color: #506f8f; font-size: 9px; text-align: center; line-height: 1.8; margin-top: 15px; }
.aw-main { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.aw-topbar { height: 62px; box-sizing: border-box; display: flex; align-items: center; justify-content: space-between; gap: 15px; padding: 0 30px; border-bottom: 1px solid #e2edf6; background: rgba(255, 255, 255, .72); backdrop-filter: blur(9px); position: sticky; top: 0; z-index: 5; }
.aw-breadcrumb { display: flex; align-items: center; gap: 9px; color: #8a9fb4; font-size: 12px; }.aw-breadcrumb i { font-style: normal; color: #c1cedc; }.aw-breadcrumb b { color: #34516f; font-weight: 600; }
.aw-top-right { display: flex; align-items: center; gap: 13px; }.aw-live { display: inline-flex; align-items: center; gap: 5px; font-size: 11px; color: #6e8ba6; }.aw-live i { width: 6px; height: 6px; border-radius: 50%; background: #20ab8d; box-shadow: 0 0 0 3px rgba(32, 171, 141, .14); }.aw-role-chip { display: inline-block; padding: 4px 11px; border-radius: 999px; font-size: 11px; font-weight: 600; color: #1e64a2; background: #e8f3ff; }
.aw-content { padding: 23px 30px 42px; width: 100%; max-width: 1570px; box-sizing: border-box; margin: 0 auto; }
.performance-frame { display: block; width: 100%; height: max(36rem, calc(100dvh - 8rem)); border: 0; border-radius: 0.6rem; }
.forbidden { padding: 50px 24px; text-align: center; max-width: 620px; margin: 40px auto; }.forbidden-icon { font-size: 36px; }.forbidden h3 { margin: 10px 0 5px; color: #24486b; }.forbidden p { color: #7e95ac; font-size: 13px; line-height: 1.85; margin: 0 auto 18px; max-width: 500px; }
@media (max-width: 980px) {
  .aw-shell { flex-direction: column; }
  .aw-side { width: 100%; height: auto; min-height: 0; flex: none; position: static; padding: 14px 16px 10px; overflow: visible; }
  .aw-brand { padding-bottom: 11px; }.aw-side-label, .aw-side-foot { display: none; }
  .aw-nav { flex-direction: row; flex-wrap: nowrap; overflow-x: auto; padding-bottom: 3px; }
  .aw-nav-item { flex: 0 0 auto; padding: 7px 11px; }.aw-nav-text small { display: none; }
  .aw-side-bottom { display: flex; align-items: center; gap: 10px; padding-top: 10px; }.aw-user-card { flex: 1; min-width: 0; border: none; padding: 4px; background: transparent; }.aw-avatar { width: 27px; height: 27px; }.aw-user-card b { max-width: none; }.aw-user-card small { max-width: none; }.aw-logout { width: auto; margin: 0; white-space: nowrap; padding: 7px 10px; }
  .aw-topbar { padding: 0 18px; height: 50px; }.aw-content { padding: 18px 16px 32px; }
  .aw-live { display: none; }
}
</style>
