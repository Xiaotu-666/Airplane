<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { download as downloadFile, request as send, RequestError, setToken, type Row } from './api'
import { session } from './common/session'

const props = defineProps<{ embedded?: boolean; initialTab?: string; publicationId?: string }>()
const standaloneUser = ref<Row | null>(null)
const user = computed(() => props.embedded ? session.user : standaloneUser.value)
function request<T = Row>(path: string, method?: string, body?: object, key?: string): Promise<T> {
  return send<T>(path, method, body, key, props.embedded ? session.token : undefined)
}
function download(path: string) {
  return downloadFile(path, props.embedded ? session.token : undefined)
}
const username = ref(''), password = ref(''), tab = ref('events'), error = ref(''), message = ref(''), busy=ref(false)
const rows=ref<Row[]>([]), rules=ref<Row[]>([]), publications=ref<Row[]>([]), total=ref(0), page=ref(1)
const filters=reactive({ employee_id:'', period_id:'', status:'' })
const role = computed(()=>user.value?.role_code || '')
const canWrite = computed(()=>role.value==='TEAM_ASSISTANT')
const canCorrect = computed(()=>['TEAM_ASSISTANT','DEPT_REVIEWER'].includes(role.value))
const isEmployee = computed(()=>role.value==='EMPLOYEE')
const selected=ref<Row|null>(null), corrections=ref<Row[]>([]), history=ref<Row[]>([])
const drawer=ref(''), file=ref<File|null>(null), importMode=ref<Row|null>(null)
const operationNote=ref(''), decision=ref('APPROVE'), appealId=ref(''), correctionKind=ref('EVENT')
const appealForm=reactive({ publication_id:'', reason:'' })
const ruleForm=reactive({rule_id:'',rule_version:'',category:'SERVICE',rule_name:'',points:'1.00',effective_from:'2025-01-01',effective_to:'2025-12-25'})
const categories=['SAFETY','SERVICE','FLIGHT_OPERATION','FLIGHT_PERFORMANCE','ATTENDANCE','COST','CONDUCT','TRAINING','CONTRIBUTION']
const emptyEvent=()=>({employee_id:'',rule_id:'',rule_version:'',source_type:'DOCUMENT',occurred_on:'',issued_on:'',received_on:'',flight_no:'',source_no:'',description:''})
const eventForm=reactive(emptyEvent())
const statusNames:Record<string,string>={DRAFT:'草稿',SUBMITTED:'待处理',APPROVED:'已通过',REJECTED:'已驳回',INVESTIGATING:'调查中',CORRECTION_PENDING:'待来源更正',RECALC_PENDING:'待复算／重审公示',CLOSED:'已结案'}
const statusLabel=(s:string)=>statusNames[s]||s
const labels:Record<string,string>={events:'事件台账',rules:'计分规则',imports:'CSV 导入',appeals:'申诉处理'}
const navigation=computed(()=>isEmployee.value?['appeals']:role.value==='TEAM_ASSISTANT'?['events','rules','imports']:['events','rules','appeals'])
const eventTabs=computed(()=>navigation.value.filter(name=>name!=='appeals'))
const scopeLabel=computed(()=>user.value?.scope_type==='ALL'?'全司':user.value?.scope_id)
const currentPublication=computed(()=>publications.value.find(p=>p.publication_id===appealForm.publication_id))

let actionSequence=0, loadSequence=0
async function perform(action:()=>Promise<void>, success='') {
  const sequence=++actionSequence
  busy.value=true; error.value=''; message.value=''
  try { await action(); if(sequence===actionSequence && success)message.value=success }
  catch(e) { if(sequence===actionSequence)error.value=e instanceof Error?e.message:String(e) }
  finally { if(sequence===actionSequence)busy.value=false }
}

async function login() {
  await perform(async()=>{
    const response=await request('/auth/login','POST',{username:username.value,password:password.value})
    setToken(response.access_token); password.value=''
    standaloneUser.value=response.user||await request('/auth/me')
    tab.value=isEmployee.value?'appeals':'events'
    await load()
  })
}
async function logout() {
  await perform(async()=>{
    await request('/auth/logout','POST')
    ++loadSequence
    setToken(''); standaloneUser.value=null; drawer.value=''; selected.value=null
    rows.value=[]; rules.value=[]; publications.value=[]; history.value=[]; corrections.value=[]
    total.value=0; page.value=1; file.value=null; importMode.value=null
    Object.assign(filters,{employee_id:'',period_id:'',status:''})
    Object.assign(appealForm,{publication_id:'',reason:''})
    Object.assign(eventForm,emptyEvent())
  })
}
async function navigate(name:string) {
  rows.value=[]; total.value=0
  tab.value=name; page.value=1; filters.employee_id='';filters.period_id='';filters.status='';drawer.value='';selected.value=null
  await perform(load)
}
async function load() {
  const sequence=++loadSequence
  if(tab.value==='imports') return
  const params=new URLSearchParams({page:String(page.value),page_size:'20'})
  if(tab.value==='events') Object.entries(filters).forEach(([k,v])=>{if(v)params.set(k,v)})
  if(tab.value==='appeals'&&filters.status)params.set('status',filters.status)
  const result=await request('/'+tab.value+'?'+params)
  if(sequence!==loadSequence) return
  rows.value=result.items||[]; total.value=result.total||0
  if(tab.value==='appeals'&&isEmployee.value) {
    const visible=(await allRows('/publications')).filter(p=>p.status==='PUBLICIZED' && p.appeal_open!==false)
    if(sequence===loadSequence) publications.value=visible
  }
}
async function allRows(path:string) {
  const items:Row[]=[]
  for(let pageNumber=1; ; pageNumber++) {
    const result=await request(path+'?page='+pageNumber+'&page_size=100')
    items.push(...result.items)
    if(result.items.length<100 || items.length>=result.total) return items
  }
}
onMounted(() => {
  if (!props.embedded) return
  const initial = props.initialTab || (isEmployee.value ? 'appeals' : 'events')
  tab.value = navigation.value.includes(initial) ? initial : navigation.value[0]
  void perform(async () => {
    await load()
    const publicationId = props.publicationId
    if (isEmployee.value && publicationId && publications.value.some(item => item.publication_id === publicationId)) {
      appealForm.publication_id = publicationId
      drawer.value = 'appeal-create'
    }
  })
})
async function getRules() {
  rules.value=await allRows('/rules')
}
function selectRule(e:Event) {
  const value=(e.target as HTMLSelectElement).value
  const r=rules.value.find(r=>r.rule_id+'|'+r.rule_version===value)
  if(r) { eventForm.rule_id=r.rule_id;eventForm.rule_version=r.rule_version }
}
async function openEvent(row?:Row,kind='event') {
  selected.value=row||null;drawer.value=kind;operationNote.value='';history.value=[];corrections.value=[];appealId.value=''
  Object.assign(eventForm,emptyEvent())
  if(row) for(const k of Object.keys(eventForm) as (keyof typeof eventForm)[])eventForm[k]=row[k]||''
  await perform(async()=>{
    await getRules()
    if(row) {
      const event=await request('/events/'+row.event_id); selected.value=event
      for(const k of Object.keys(eventForm) as (keyof typeof eventForm)[])eventForm[k]=event[k]||''
      history.value=(await request('/events/'+row.event_id+'/reviews')).items
      corrections.value=(await request('/events/'+row.event_id+'/corrections')).items
    }
  })
}
async function saveEvent() {
  await perform(async()=>{
    const data={...eventForm}
    if(data.source_type==='NOTICE')data.issued_on=''
    if(drawer.value==='correction') {
      await request('/events/'+selected.value!.event_id+'/corrections','POST',{replacement:data,reason:operationNote.value,appeal_id:appealId.value,expected_version:selected.value!.version})
    } else if(selected.value) {
      await request('/events/'+selected.value.event_id,'PUT',{...data,expected_version:selected.value.version})
    } else await request('/events','POST',data)
    drawer.value='';await load()
  },'已保存')
}
async function transition(row:Row,action:string,revision?:Row) {
  await perform(async()=>{
    const base='/events/'+row.event_id+(revision?'/corrections/'+revision.revision_id:'')
    await request(base+'/'+action,'POST',{expected_version:(revision||row).version,comment:operationNote.value,...(action==='review'?{decision:decision.value}:{})})
    drawer.value='';await load()
  },'处理成功')
}
async function saveRule() {
  await perform(async()=>{await request('/rules','POST',ruleForm);drawer.value='';await load()},'新规则版本已创建')
}
async function importFile(mode:string) {
  await perform(async()=>{
    if(!file.value)throw new Error('请选择 CSV 文件')
    const form=new FormData();form.append('file',file.value);form.append('mode',mode)
    try { importMode.value=await request('/imports/events','POST',form) }
    catch(e) {
      if(e instanceof RequestError && e.data.code==='IMPORT_REJECTED') importMode.value=e.data
      throw e
    }
  },mode==='PREVIEW'?'校验完成':'批次处理完成')
}
async function exportEvents() {
  await perform(async()=>{
    const result=await request('/exports/events','POST',{filters:{...filters},format:'CSV'})
    if(result.download_url)await download(result.download_url)
    else throw new Error('导出任务仍在处理')
  },'导出完成')
}
async function openAppeal(row:Row) {
  drawer.value='appeal-detail';operationNote.value='';selected.value=null
  await perform(async()=>{selected.value=await request('/appeals/'+row.appeal_id)})
}
async function submitAppeal() {
  await perform(async()=>{
    if(!currentPublication.value)throw new Error('请选择本人公示')
    await request('/appeals','POST',{...appealForm,expected_version:currentPublication.value.version})
    drawer.value='';await load()
  },'申诉已受理')
}
async function updateAppeal(action:string,accept=false) {
  await perform(async()=>{
    const item=selected.value!
    const body=action==='investigate'?{comment:operationNote.value,expected_version:item.version}:
      {decision:accept?'ACCEPT':'REJECT',reason:operationNote.value,expected_version:item.version,...(accept?{correction_kind:correctionKind.value}:{})}
    await request('/appeals/'+item.appeal_id+'/'+action,'POST',body)
    drawer.value='';await load()
  },'处理已提交')
}
const changePage=(step:number)=>perform(async()=>{page.value+=step;await load()})
</script>

<template>
  <p v-if="!user && embedded" class="empty" role="status">正在读取业务权限…</p>
  <div v-else-if="!user" class="login-layout">
    <div class="welcome"><div class="brand-mark">YL</div><h1>云岚航空</h1><p>客舱人员绩效与协同管理系统</p><div class="welcome-line"></div><p>事件管理与申诉更正工作台</p></div>
    <form class="login" @submit.prevent="login"><h2>登录工作台</h2><label>账号<input v-model="username" autocomplete="username" required placeholder="输入模拟或授权账号"></label>
      <label>密码<input v-model="password" type="password" autocomplete="current-password" required></label>
      <p v-if="error" class="error">{{error}}</p><button class="primary" :disabled="busy">登录</button>
    </form>
  </div>
  <div v-else class="shell" :class="{ 'embedded-workspace': embedded }">
    <aside v-if="!embedded"><div class="aside-brand"><div class="brand-mark">YL</div><div>云岚航空<small>客舱绩效管理</small></div></div>
      <nav><button v-for="name in navigation" :key="name" :class="{active:tab===name}" @click="navigate(name)">{{labels[name]}}</button></nav>
      <div class="aside-footer">CABIN-1.1</div>
    </aside>
    <component :is="embedded ? 'div' : 'main'">
      <header v-if="!embedded"><span>运营管理 / {{labels[tab]}}</span><div>{{user.user_id}} <span class="scope">{{scopeLabel}}</span> <button class="plain" @click="logout">退出</button></div></header>
      <section class="content">
        <nav v-if="embedded && tab !== 'appeals' && eventTabs.length > 1" class="aw-feature-tabs" aria-label="奖惩事件功能">
          <button v-for="name in eventTabs" :key="name" type="button" :aria-current="tab===name ? 'page' : undefined"
            @click="navigate(name)">{{labels[name]}}</button>
        </nav>
        <div class="title-row"><h1>{{tab==='appeals'&&isEmployee ? '我的申诉' : labels[tab]}}</h1>
          <div class="actions"><button v-if="tab==='events'" @click="exportEvents" :disabled="busy">导出 CSV</button><button v-if="tab==='events'&&canWrite" class="primary" @click="openEvent()">新增事件</button>
            <button v-if="tab==='rules'&&role==='DEPT_REVIEWER'" class="primary" @click="drawer='rule'">新增规则版本</button>
            <button v-if="tab==='appeals'&&isEmployee" class="primary" @click="drawer='appeal-create'">提交申诉</button></div>
        </div>
        <div v-if="error" class="error" role="alert">{{error}}</div><div v-if="message" class="success" role="status">{{message}}</div>
        <div v-if="tab==='imports'" class="panel import-panel">
          <h2>导入事件文件</h2><p>UTF-8 CSV，每批最多 10000 行。普通导入生成草稿，审核后计分。</p>
          <input type="file" accept=".csv,text/csv" @change="e=>{file=(e.target as HTMLInputElement).files?.[0]||null;importMode=null}">
          <div class="actions"><button @click="importFile('PREVIEW')" :disabled="!file||busy">预览校验</button>
            <button class="primary" @click="importFile('COMMIT')" :disabled="importMode?.status!=='VALIDATED'||busy">整批提交</button></div>
          <div v-if="importMode"><h3>{{importMode.status}} · {{importMode.total_rows}} 行</h3><div class="subtle">{{importMode.batch_id}}</div>
            <table v-if="importMode.errors?.length"><thead><tr><th>原始行</th><th>字段</th><th>错误码</th><th>原因</th></tr></thead><tbody><tr v-for="(e,i) in importMode.errors" :key="i"><td>{{e.row_number}}</td><td>{{e.field}}</td><td>{{e.code}}</td><td>{{e.message}}</td></tr></tbody></table>
          </div>
        </div>
        <div v-else class="panel">
          <form v-if="tab==='events'||tab==='appeals'" class="filters" @submit.prevent="page=1;perform(load)">
            <label v-if="tab==='events'">员工编号<input v-model="filters.employee_id" placeholder="SIM-E0001"></label>
            <label v-if="tab==='events'">考核月<input v-model="filters.period_id" type="month"></label>
            <label>状态<select v-model="filters.status"><option value="">全部</option><option v-for="s in (tab==='events'?['DRAFT','SUBMITTED','APPROVED','REJECTED']:['SUBMITTED','INVESTIGATING','REJECTED','CORRECTION_PENDING','RECALC_PENDING','CLOSED'])" :key="s" :value="s">{{statusLabel(s)}}</option></select></label>
            <button class="primary" :disabled="busy">查询</button><button type="button" @click="perform(load)">刷新</button>
          </form>
          <div class="table-wrap">
            <table v-if="tab==='events'"><thead><tr><th>事件 / 来源号</th><th>员工</th><th>考核月</th><th>规则版本</th><th>分值</th><th>状态</th><th>操作</th></tr></thead>
              <tbody><tr v-for="row in rows" :key="row.event_id"><td><strong>{{row.event_id}}</strong><small>{{row.source_no}}</small></td><td>{{row.employee_id}}</td><td>{{row.period_id}}</td><td>{{row.rule_id}} / {{row.rule_version}}</td><td :class="Number(row.points_snapshot)<0?'negative':'positive'">{{row.points_snapshot}}</td><td><span :class="'badge '+row.status">{{statusLabel(row.status)}}</span></td><td><button class="link" @click="openEvent(row,'detail')">查看</button><button class="link" v-if="canWrite&&['DRAFT','REJECTED'].includes(row.status)" @click="openEvent(row)">编辑</button></td></tr></tbody></table>
            <table v-if="tab==='rules'"><thead><tr><th>规则编号</th><th>版本</th><th>名称</th><th>类别</th><th>分值</th><th>生效区间</th></tr></thead><tbody><tr v-for="r in rows" :key="r.rule_id+r.rule_version"><td>{{r.rule_id}}</td><td>{{r.rule_version}}</td><td>{{r.rule_name}}</td><td>{{r.category}}</td><td>{{r.points}}</td><td>{{r.effective_from}} 至 {{r.effective_to}}</td></tr></tbody></table>
            <table v-if="tab==='appeals'"><thead><tr><th>申诉编号</th><th>员工</th><th>原公示</th><th>目标版本</th><th>事由</th><th>进度</th><th>操作</th></tr></thead><tbody><tr v-for="a in rows" :key="a.appeal_id"><td>{{a.appeal_id}}</td><td>{{a.employee_id}}</td><td>{{a.publication_id}}</td><td>{{a.target_version_id}}</td><td class="truncate">{{a.reason}}</td><td><span :class="'badge '+a.status">{{statusLabel(a.status)}}</span></td><td><button class="link" @click="openAppeal(a)">查看 / 处理</button></td></tr></tbody></table>
          </div>
          <p v-if="!rows.length" class="empty">{{busy?'正在加载…':'暂无符合条件的记录'}}</p>
          <div class="paging"><span>共 {{total}} 条</span><button :disabled="page===1||busy" @click="changePage(-1)">上一页</button><span>第 {{page}} 页</span><button :disabled="page*20>=total||busy" @click="changePage(1)">下一页</button></div>
        </div>
      </section>
    </component>
    <div v-if="drawer" class="overlay" @click.self="drawer=''">
      <section class="drawer"><div class="drawer-heading"><h2>{{drawer==='event'?(selected?'编辑事件':'新增事件'):drawer==='correction'?'来源更正':drawer==='rule'?'新增规则版本':drawer==='appeal-create'?'本人申诉':drawer==='appeal-detail'?'申诉详情':'事件详情'}}</h2><button class="plain" @click="drawer=''">关闭 ×</button></div>
        <div v-if="error" class="error">{{error}}</div>
        <form v-if="['event','correction'].includes(drawer)" @submit.prevent="saveEvent" class="form-grid">
          <label>员工编号<input v-model="eventForm.employee_id" required></label><label>来源号<input v-model="eventForm.source_no" required :disabled="!!selected"></label>
          <label class="wide">规则版本<select :value="eventForm.rule_id+'|'+eventForm.rule_version" @change="selectRule" required><option value="|">请选择</option><option v-for="r in rules" :key="r.rule_id+r.rule_version" :value="r.rule_id+'|'+r.rule_version">{{r.rule_id}} / {{r.rule_version}} · {{r.rule_name}} · {{r.points}}</option></select></label>
          <label>来源类型<select v-model="eventForm.source_type"><option>DOCUMENT</option><option>NOTICE</option></select></label><label>航班号<input v-model="eventForm.flight_no"></label>
          <label>发生日期<input type="date" v-model="eventForm.occurred_on" required></label><label v-if="eventForm.source_type==='DOCUMENT'">发文日期<input type="date" v-model="eventForm.issued_on" required></label><label>接收日期<input type="date" v-model="eventForm.received_on" required></label>
          <label class="wide">事件描述<textarea v-model="eventForm.description" required></textarea></label>
          <label v-if="drawer==='correction'">关联申诉编号<input v-model="appealId" placeholder="可选"></label><label v-if="drawer==='correction'" class="wide">更正理由<textarea v-model="operationNote" required></textarea></label>
          <button class="primary wide" :disabled="busy">保存草稿</button>
        </form>
        <form v-if="drawer==='rule'" @submit.prevent="saveRule" class="form-grid">
          <label>规则编号<input v-model="ruleForm.rule_id" required></label><label>版本<input v-model="ruleForm.rule_version" required></label><label class="wide">规则名称<input v-model="ruleForm.rule_name" required></label><label>类别<select v-model="ruleForm.category"><option v-for="c in categories" :key="c">{{c}}</option></select></label><label>分值<input v-model="ruleForm.points" required></label><label>生效日<input type="date" v-model="ruleForm.effective_from" required></label><label>失效日<input type="date" v-model="ruleForm.effective_to" required></label><button class="primary wide" :disabled="busy">创建版本</button>
        </form>
        <form v-if="drawer==='appeal-create'" @submit.prevent="submitAppeal" class="form-grid">
          <label class="wide">本人有效公示<select v-model="appealForm.publication_id" required><option value="">选择对应公示</option><option v-for="p in publications" :value="p.publication_id" :key="p.publication_id">{{p.period_id}} · {{p.publication_id}} · {{p.version_id}}</option></select></label>
          <p v-if="currentPublication" class="wide subtle">窗口 {{currentPublication.start_at}} 至 {{currentPublication.end_at}}</p>
          <label class="wide">申诉理由<textarea v-model="appealForm.reason" required></textarea></label><button class="primary wide" :disabled="busy">提交</button>
        </form>
        <template v-if="drawer==='detail'&&selected">
          <dl><dt>事件</dt><dd>{{selected.event_id}}</dd><dt>人员 / 考核月</dt><dd>{{selected.employee_id}} / {{selected.period_id}}</dd><dt>规则分</dt><dd>{{selected.points_snapshot}}</dd><dt>状态</dt><dd>{{statusLabel(selected.status)}}</dd><dt>描述</dt><dd>{{selected.description}}</dd></dl>
          <button v-if="canWrite&&selected.status==='DRAFT'" class="primary" @click="transition(selected,'submit')">提交待审</button>
          <div v-if="role==='TEAM_LEADER'&&selected.status==='SUBMITTED'" class="action-box"><label>审核意见<textarea v-model="operationNote"></textarea></label><select v-model="decision"><option value="APPROVE">通过</option><option value="REJECT">驳回</option></select><button class="primary" @click="transition(selected,'review')" :disabled="!operationNote.trim()">审核</button></div>
          <h3>来源修订</h3><button v-if="canCorrect&&selected.status==='APPROVED'" @click="openEvent(selected,'correction')">登记更正</button>
          <div v-for="r in corrections" :key="r.revision_id" class="action-box"><strong>{{r.revision_id}}</strong><p>{{statusLabel(r.status)}} · {{r.points_snapshot}} · {{r.reason}}</p><p v-if="r.appeal_id">申诉 {{r.appeal_id}}</p>
            <button v-if="canCorrect&&r.status==='DRAFT'" @click="transition(selected,'submit',r)">提交更正审核</button>
            <template v-if="role==='DEPT_REVIEWER'&&r.status==='SUBMITTED'"><label>审批理由<textarea v-model="operationNote"></textarea></label><select v-model="decision"><option value="APPROVE">通过</option><option value="REJECT">驳回</option></select><button class="primary" @click="transition(selected,'review',r)" :disabled="!operationNote.trim()">审批更正</button></template>
          </div><h3>审核历史</h3><p v-if="!history.length" class="subtle">暂无审核记录</p><div v-for="r in history" :key="r.review_id" class="history"><strong>{{r.decision}} · {{r.reviewer_user_id}}</strong><p>{{r.reviewed_at}} · {{r.comment}}</p></div>
        </template>
        <template v-if="drawer==='appeal-detail'&&selected">
          <dl><dt>申诉</dt><dd>{{selected.appeal_id}}</dd><dt>原公示</dt><dd>{{selected.publication_id}}</dd><dt>目标结果版本</dt><dd>{{selected.target_version_id}}</dd><dt>进度</dt><dd>{{statusLabel(selected.status)}}</dd><dt>理由</dt><dd>{{selected.reason}}</dd><dt>调查</dt><dd>{{selected.investigation||'—'}}</dd><dt>决定</dt><dd>{{selected.resolution||'—'}}</dd><dt>来源修订</dt><dd>{{selected.revision_id||'—'}}</dd><dt>待办错误</dt><dd>{{selected.last_error||'—'}}</dd></dl>
          <div v-if="role==='TEAM_LEADER'&&['SUBMITTED','INVESTIGATING'].includes(selected.status)" class="action-box"><label>调查意见<textarea v-model="operationNote"></textarea></label><button class="primary" :disabled="!operationNote.trim()" @click="updateAppeal('investigate')">保存调查</button></div>
          <div v-if="role==='DEPT_REVIEWER'&&selected.status==='INVESTIGATING'" class="action-box"><label>决定理由<textarea v-model="operationNote"></textarea></label><label>成立时需修订的来源<select v-model="correctionKind"><option value="EVENT">奖惩事件</option><option value="ATTENDANCE">考勤（人员服务）</option></select></label><div class="actions"><button :disabled="!operationNote.trim()" @click="updateAppeal('decision',false)">驳回</button><button :disabled="!operationNote.trim()" class="primary" @click="updateAppeal('decision',true)">申诉成立</button></div></div>
          <h3>更正复算任务</h3><div v-for="cmd in selected.commands" :key="cmd.command_id" class="history"><strong>{{cmd.period_id}} {{cmd.scope_type}} / {{cmd.scope_id}}</strong><p>{{cmd.state}} · {{cmd.task_id||'等待提交'}} · {{cmd.version_id||'待生成版本'}} · {{cmd.last_error||''}}</p></div>
          <button @click="openAppeal(selected)">刷新进度</button>
        </template>
      </section>
    </div>
  </div>
</template>

<style scoped src="./style.css"></style>
<style scoped>
.embedded-workspace.shell { min-height: auto; display: block; }
.embedded-workspace .content { padding:0; max-width:none; }
.embedded-workspace .title-row { flex-wrap:wrap; }
.embedded-workspace .title-row h1 { margin:0; }
.embedded-workspace .table-wrap { min-width:0; }
@media (max-width:600px) {
  .embedded-workspace .filters { padding:12px; gap:10px; }
  .embedded-workspace .filters label { flex:1 1 125px; min-width:0; }
  .embedded-workspace .filters input,.embedded-workspace .filters select { width:100%; max-width:none; min-width:0; }
  .embedded-workspace .drawer { width:min(100%,560px); }
}
</style>
