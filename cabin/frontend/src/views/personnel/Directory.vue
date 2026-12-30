<script setup lang="ts">
import {ref,computed,onMounted} from 'vue'
import {request,type Employee,type Org,type Page} from '../../api/personnel/directory'
import './directory.css'
import Attendance from './attendance/Attendance.vue'
import Assignments from './assignment/Assignments.vue'
import Imports from './imports/Imports.vue'
import ExportCsv from './ExportCsv.vue'
const props=defineProps<{initialToken?:string;embedded?:boolean}>()
const canExport=ref(false),applied=ref('')
const importTypes=ref<string[]>([])
const section=ref('directory')

const token=ref(props.initialToken||''),connected=ref(false),busy=ref(false),write=ref(false)
const message=ref(''),error=ref(''),orgs=ref<Org[]>([]),rows=ref<Employee[]>([])
const page=ref(1),total=ref(0)
const empty=()=>({base_id:'',team_id:'',qualification:'',status:'',employee_id:''})
const filters=ref(empty())
const qualifications=['MANAGER','CABIN','CREW','PROBATION','TRAINEE']
const statuses:Record<string,string>={ACTIVE:'在职',INACTIVE:'停用'}
const types:Record<string,string>={COMPANY:'公司',BASE:'基地',TEAM:'乘务队'}
const ofType=(type:string)=>orgs.value.filter(o=>o.org_type===type)
const bases=computed(()=>ofType('BASE'))
const teams=(base:string)=>ofType('TEAM').filter(o=>!base||o.parent_id===base)
const label=(id:string)=>orgs.value.find(o=>o.org_id===id)?.org_name||id
const modal=ref<HTMLDialogElement>(),kind=ref('')
const person=ref<Employee>({...empty(),display_name:'',hire_date:''})
const org=ref<Org>({org_id:'',org_name:'',org_type:'TEAM',parent_id:null})
let last='',key=''

async function run(job:()=>Promise<void>){
  if(busy.value)return
  busy.value=true
  error.value=message.value=''
  try{await job()}catch(e){error.value=e instanceof Error?e.message:'连接失败'}
  finally{busy.value=false}
}
async function loadOrgs(){
  const all:Org[]=[]
  for(let i=1;;i++){
    const {data}=await request<Page<Org>>(token.value,'organizations?page_size=100&page='+i)
    all.push(...data.items)
    if(!data.items.length||all.length>=data.total)break
  }
  orgs.value=all
}
async function load(n:number){
  const submitted=JSON.stringify(filters.value)
  const q=new URLSearchParams({page:String(n),page_size:'20'})
  for(const [k,v] of Object.entries(filters.value))if(v)q.set(k,v)
  const result=await request<Page<Employee>>(token.value,'employees?'+q)
  write.value=result.write
  applied.value=submitted
  canExport.value=result.canExport
  importTypes.value=result.imports
  rows.value=result.data.items
  total.value=result.data.total
  page.value=n
}
function locationReload(){window.location.reload()}
function connect(){run(async()=>{await loadOrgs();await load(1);connected.value=true})}
onMounted(()=>{if(props.initialToken)connect()})
function search(n=1){run(()=>load(n))}
function select(base_id='',team_id=''){
  filters.value={...empty(),base_id,team_id}
  search()
}
function open(type:string,row?:Employee){
  kind.value=type
  person.value=row?{...row}:{...empty(),display_name:'',hire_date:'',status:'ACTIVE',
    base_id:filters.value.base_id,team_id:filters.value.team_id}
  org.value={org_id:'',org_name:'',org_type:'TEAM',parent_id:null}
  last=error.value=''
  modal.value?.showModal()
}
function save(){
  run(async()=>{
    const {version,...fields}=person.value
    const isOrg=kind.value==='组织'
    const path=isOrg?'organizations':version===undefined?'employees':'employees/'+fields.employee_id
    const body=isOrg?org.value:{...fields,expected_version:version}
    const payload=JSON.stringify([path,body])
    if(payload!==last){last=payload;key=crypto.randomUUID()}
    await request(token.value,path,!isOrg&&version!==undefined?'PUT':'POST',body,key)
    modal.value?.close()
    message.value='已保存 '+(isOrg?org.value.org_id:fields.employee_id)
    if(isOrg)await loadOrgs()
    else filters.value={...empty(),employee_id:fields.employee_id}
    await load(1)
  })
}
</script>

<template>
<header v-if="!embedded"><strong>✈　云岚航空　 /　客舱管理</strong>
<button v-if="connected" :disabled="busy" @click="locationReload">断开连接</button></header>
<component :is="embedded ? 'section' : 'main'" :class="{ 'directory-embedded': embedded }">
<form v-if="!connected && !embedded" class="login card" @submit.prevent="connect">
  <small>人员服务　/　FR-02 · FR-03 · FR-04 · FR-07</small><h1>组织、派驻与考勤</h1>
  <label>访问令牌<input type="password" required v-model.trim="token" placeholder="输入身份服务签发的令牌" autocomplete="off"></label>
  <button class="primary" :disabled="busy">{{busy?'连接中…':'进入人员管理'}}</button>
  <p>令牌仅保存在当前页面内存中。</p>
</form>
<section v-else-if="!connected" class="card" style="margin-top:16px">
  <p v-if="busy">正在连接人员服务…</p>
  <p v-else>人员服务暂时未能连接，请检查网关与人员服务后重试。</p>
  <button class="primary" :disabled="busy" @click="connect">{{ busy ? '连接中…' : '重新连接' }}</button>
</section>
<template v-else>
<nav :class="embedded ? 'aw-feature-tabs' : 'bar directory-tabs'" aria-label="人员服务功能">
  <button :class="{primary:!embedded&&section==='directory'}" :aria-current="section==='directory' ? 'page' : undefined" :disabled="busy" @click="section='directory';select()">组织与员工</button>
  <button :class="{primary:!embedded&&section==='assignments'}" :aria-current="section==='assignments' ? 'page' : undefined" :disabled="busy" @click="section='assignments';error=''">派驻管理</button>
  <button :class="{primary:!embedded&&section==='attendance'}" :aria-current="section==='attendance' ? 'page' : undefined" :disabled="busy" @click="section='attendance';error=''">考勤汇总</button>
  <button v-if="importTypes.length" :class="{primary:!embedded&&section==='imports'}" :aria-current="section==='imports' ? 'page' : undefined" :disabled="busy" @click="section='imports';error=''">批量导入</button>
</nav>
<Attendance v-if="section==='attendance'" :token="token" :orgs="orgs" @pending="busy=$event" />
<Assignments v-else-if="section==='assignments'" :token="token" :can-export="canExport" @pending="busy=$event" />
<Imports v-else-if="section==='imports'" :token="token" :types="importTypes" @pending="busy=$event" />
<template v-else>
<div class="bar"><h1>组织与员工</h1><span v-if="!write">只读</span>
<ExportCsv v-if="canExport" resource="employees" :token="token" :filters="filters" :applied="applied" :busy="busy"/>
<button v-if="write" :disabled="busy" @click="open('组织')">＋ 新增组织</button>
<button class="primary" v-if="write" :disabled="busy" @click="open('员工')">＋ 新增员工</button></div>
<p v-if="message" role="status">{{message}}</p>
<div class="layout">
<details open class="card org-tree"><summary>组织架构</summary>
<button :disabled="busy" @click="select()">全部授权范围</button>
<div v-for="company in ofType('COMPANY')" :key="company.org_id">
<h4>{{company.org_name}}</h4>
<details open v-for="b in bases.filter(o=>o.parent_id===company.org_id)" :key="b.org_id">
<summary>{{b.org_name}}</summary>
<button :disabled="busy" @click="select(b.org_id)">基地全员</button>
<button :disabled="busy" v-for="t in teams(b.org_id)" :key="t.org_id" @click="select(b.org_id,t.org_id)">{{t.org_name}}</button>
</details></div></details>
<section class="card">
<form class="bar" @submit.prevent="search()">
<select aria-label="基地" v-model="filters.base_id" @change="filters.team_id=''"><option value="">全部基地</option><option v-for="b in bases" :value="b.org_id">{{b.org_name}}</option></select>
<select aria-label="队别" v-model="filters.team_id"><option value="">全部队别</option><option v-for="t in teams(filters.base_id)" :value="t.org_id">{{t.org_name}}</option></select>
<select aria-label="资格" v-model="filters.qualification"><option value="">全部资格</option><option v-for="q in qualifications">{{q}}</option></select>
<select aria-label="状态" v-model="filters.status"><option value="">全部状态</option><option v-for="(s,k) in statuses" :value="k">{{s}}</option></select>
<input aria-label="员工编号" v-model.trim="filters.employee_id" placeholder="员工编号" size="12">
<button class="primary" :disabled="busy">查询</button><button type="button" :disabled="busy" @click="select()">重置</button>
</form>
<div class="scroll"><table><thead><tr><th>员工编号</th><th>姓名</th><th>基地 / 乘务队</th><th>资格</th><th>入职日期</th><th>状态</th><th v-if="write">操作</th></tr></thead>
<tbody><tr v-for="e in rows" :key="e.employee_id">
<td>{{e.employee_id}}</td><td>{{e.display_name}}</td><td>{{label(e.base_id)}}<br><small>{{label(e.team_id)}}</small></td>
<td>{{e.qualification}}</td><td>{{e.hire_date}}</td><td><span :class="{active:e.status==='ACTIVE'}">{{statuses[e.status]}}</span></td>
<td v-if="write"><button :disabled="busy" @click="open('员工',e)">编辑</button></td></tr></tbody></table></div>
<p v-if="!rows.length">当前筛选条件下没有员工。</p>
<footer>共 {{total}} 人 · 第 {{page}} 页
<button :disabled="busy||page<=1" @click="search(page-1)">上一页</button>
<button :disabled="busy||page*20>=total" @click="search(page+1)">下一页</button></footer>
</section></div>
</template>
</template>
<p class="error" role="alert" v-if="error">{{error}}</p>
</component>
<dialog ref="modal" @cancel="busy&&$event.preventDefault()">
<form @submit.prevent="save">
<h2>{{person.version===undefined?'新增':'编辑'}}{{kind}}</h2>
<template v-if="kind==='组织'">
<label>组织编号<input required maxlength="64" v-model.trim="org.org_id"></label>
<label>组织名称<input required maxlength="300" v-model.trim="org.org_name"></label>
<label>类型<select v-model="org.org_type" @change="org.parent_id=null"><option v-for="(s,k) in types" :value="k">{{s}}</option></select></label>
<label v-if="org.org_type!=='COMPANY'">上级组织<select required v-model="org.parent_id"><option v-for="o in ofType(org.org_type==='TEAM'?'BASE':'COMPANY')" :value="o.org_id">{{o.org_name}}</option></select></label>
</template>
<template v-else>
<label>员工编号<input required maxlength="64" :disabled="person.version!==undefined" v-model.trim="person.employee_id"></label>
<label>姓名<input required maxlength="300" v-model.trim="person.display_name"></label>
<label>基地<select required v-model="person.base_id" @change="person.team_id=''"><option v-for="b in bases" :value="b.org_id">{{b.org_name}}</option></select></label>
<label>乘务队<select required :disabled="!person.base_id" v-model="person.team_id"><option v-for="t in teams(person.base_id)" :value="t.org_id">{{t.org_name}}</option></select></label>
<label>资格<select required v-model="person.qualification"><option v-for="q in qualifications">{{q}}</option></select></label>
<label>入职日期<input required type="date" v-model="person.hire_date"></label>
<label>状态<select v-model="person.status"><option v-for="(s,k) in statuses" :value="k">{{s}}</option></select></label>
</template>
<p v-if="error" role="alert" class="error">{{error}}</p>
<footer><button type="button" :disabled="busy" @click="modal?.close()">取消</button><button class="primary" :disabled="busy">保存</button></footer>
</form></dialog>
</template>
