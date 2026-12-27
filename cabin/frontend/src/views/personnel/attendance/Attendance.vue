<script setup lang="ts">
import {computed,onMounted,ref} from 'vue'
import CorrectionDialog from './CorrectionDialog.vue'
const canCorrect=ref(false),correction=ref<InstanceType<typeof CorrectionDialog>>()
import {attendanceApi,type Attendance,type Batch,type Coverage,type Revision} from '../../../api/personnel/attendance'
import type {Page,Org} from '../../../api/personnel/directory'

const props=defineProps<{token:string;orgs:Org[]}>()
const emit=defineEmits<{pending:[boolean]}>()
const api=attendanceApi(props.token)
const filters=ref({base_id:'',team_id:'',employee_id:'',period_id:'2025-03'})
const bases=computed(()=>props.orgs.filter(o=>o.org_type==='BASE'))
const teams=computed(()=>props.orgs.filter(o=>o.org_type==='TEAM'&&(!filters.value.base_id||o.parent_id===filters.value.base_id)))
const teamName=(id:string)=>props.orgs.find(o=>o.org_id===id)?.org_name||id
const months=Array.from({length:12},(_,i)=>'2025-'+String(i+1).padStart(2,'0'))
const page=ref<Page<Attendance>>(),coverage=ref<Coverage>(),history=ref<Page<Revision>>()
const busy=ref(false),error=ref(''),canImport=ref(false),selected=ref<Attendance>()
const revisions=ref<HTMLDialogElement>(),importer=ref<HTMLDialogElement>()
const file=ref<File>(),batch=ref<Batch>(),errorPage=ref(1)
let previewKey='',commitKey=''

async function run(job:()=>Promise<void>){
  if(busy.value)return
  busy.value=true
  emit('pending',true)
  error.value=''
  try{await job()}catch(e){error.value=e instanceof Error?e.message:'请求失败'}
  finally{busy.value=false;emit('pending',false)}
}
async function load(n:number){
  const q=new URLSearchParams()
  for(const [k,v] of Object.entries(filters.value))if(v)q.set(k,v)
  q.set('page',String(n))
  const response=await api.list(q)
  page.value=response.data
  canImport.value=response.canImport
  canCorrect.value=response.corrections
}
function search(n=1){
  page.value=undefined
  run(()=>load(n))
}
function check(){
  coverage.value=undefined
  run(async()=>{
    const q=new URLSearchParams({period_id:filters.value.period_id})
    if(filters.value.base_id)q.set('base_id',filters.value.base_id)
    if(filters.value.team_id)q.set('team_id',filters.value.team_id)
    coverage.value=(await api.coverage(q)).data
  })
}
function show(row:Attendance,n=1){
  run(async()=>{
    selected.value=row
    history.value=(await api.revisions(row.attendance_id,n)).data
    if(!revisions.value?.open)revisions.value?.showModal()
  })
}
function choose(event:Event){
  file.value=(event.target as HTMLInputElement).files?.[0]
  error.value=''
  batch.value=undefined
  errorPage.value=1
  previewKey=crypto.randomUUID()
  commitKey=crypto.randomUUID()
}
function upload(commit:boolean){
  if(!file.value)return
  const input=file.value
  run(async()=>{
    batch.value=(await api.upload(input,commit?'COMMIT':'PREVIEW',commit?commitKey:previewKey)).data
    errorPage.value=1
    if(batch.value.status==='IMPORTED'){
      coverage.value=undefined
      await load(1)
    }
  })
}
onMounted(()=>search())
</script>

<template>
<div class="bar"><h1>考勤与工作量</h1>
<button v-if="canImport" :disabled="busy" class="primary" @click="error='';importer?.showModal()">导入 CSV</button></div>
<section class="card">
<form @submit.prevent="search()" @input="coverage=undefined;page=undefined">
<fieldset class="bar" :disabled="busy">
<select aria-label="考核月份" v-model="filters.period_id"><option value="">全部考核月</option><option v-for="m in months">{{m}}</option></select>
<select aria-label="基地" v-model="filters.base_id" @change="filters.team_id=''"><option value="">全部基地</option><option v-for="b in bases" :value="b.org_id">{{b.org_name}}</option></select>
<select aria-label="队别" v-model="filters.team_id"><option value="">全部队别</option><option v-for="t in teams" :value="t.org_id">{{t.org_name}}</option></select>
<input aria-label="考勤员工编号" placeholder="员工编号" v-model.trim="filters.employee_id">
<button class="primary">查询</button>
<button type="button" :disabled="!filters.period_id" @click="check">检查本月完整性</button>
</fieldset>
</form>
<p>考核周期为上月 26 日至当月 25 日。完整性检查覆盖所选组织内的授权人员，忽略员工编号筛选。</p>
<div v-if="coverage" role="status" :class="coverage.ready?'ok':'error'">
{{coverage.period_id}} · {{coverage.period_days}} 天 · {{coverage.ready?'考勤完整':'存在缺失考勤，禁止核算'}}
<div v-for="m in coverage.details" :key="m.employee_id">{{m.employee_id}}　{{m.display_name}}　{{teamName(m.team_id)}}</div>
</div>
<p v-if="error" class="error" role="alert">{{error}}</p>
<template v-if="page">
<div class="scroll"><table>
<thead><tr><th>考核月</th><th>员工</th><th>乘务队</th><th>工作日</th><th>缺勤日</th><th>飞行分钟</th><th>班次</th><th>参评情况</th><th>记录</th></tr></thead>
<tbody><tr v-for="r in page.items" :key="r.attendance_id">
<td>{{r.period_id}}</td><td>{{r.display_name}}<br><small>{{r.employee_id}}</small></td><td>{{teamName(r.team_id)}}</td>
<td>{{r.duty_days}}</td><td>{{r.absence_days}}</td><td>{{r.flight_minutes}}</td><td>{{r.flight_count}}</td>
<td><span :class="{active:r.full_attendance}">{{!r.eligible?'不参评':r.full_attendance?'全勤':'参评'}}</span></td>
<td><button :disabled="busy" @click="show(r)">版本记录</button>
<button v-if="canCorrect" :disabled="busy" @click="correction?.open(r)">考勤更正</button></td>
</tr></tbody></table></div>
<p v-if="!page.total">当前范围内没有生效考勤。</p>
<footer>共 {{page.total}} 条 · 第 {{page.page}} 页
<button :disabled="busy||page.page===1" @click="search(page.page-1)">上一页</button>
<button :disabled="busy||page.page*page.page_size>=page.total" @click="search(page.page+1)">下一页</button></footer>
</template>
<p v-else>{{busy?'读取中…':'请点击查询以更新列表。'}}</p>
</section>
<CorrectionDialog v-if="canCorrect" ref="correction" :token="token" @changed="coverage=undefined;search(page?.page)"/>
<dialog ref="revisions" @cancel="busy&&$event.preventDefault()">
<h2>{{selected?.display_name}} · {{selected?.period_id}} 生效记录</h2>
<p>{{selected?.attendance_id}} · 仅显示已批准版本</p>
<p v-if="error" class="error">{{error}}</p>
<div class="scroll"><table><thead><tr><th>版本</th><th>来源</th><th>工作日</th><th>缺勤日</th><th>飞行分钟</th><th>班次</th></tr></thead>
<tbody><tr v-for="r in history?.items" :key="r.revision_id"><td>v{{r.revision_no}} {{r.active?'· 当前':''}}</td>
<td>{{r.source_kind==='SEED'?'初始化':'在线'}}</td><td>{{r.duty_days}}</td><td>{{r.absence_days}}</td><td>{{r.flight_minutes}}</td><td>{{r.flight_count}}</td></tr></tbody></table></div>
<footer><template v-if="history&&selected&&history.total>20">
<button :disabled="busy||history.page===1" @click="show(selected,history.page-1)">上一页</button>
<button :disabled="busy||history.page*20>=history.total" @click="show(selected,history.page+1)">下一页</button></template>
<button :disabled="busy" @click="revisions?.close()">关闭</button></footer>
</dialog>
<dialog ref="importer" @cancel="busy&&$event.preventDefault()">
<h2>考勤导入</h2>
<p>UTF-8 CSV · 4 MiB 以内 · 最多 10,000 行。任一行无效将整批拒绝。相同文件复用原批次。</p>
<a href="/attendance-template.csv" download>下载空白模板</a>
<label>选择文件<input type="file" accept=".csv" :disabled="busy" @change="choose"></label>
<p class="error" v-if="error" role="alert">{{error}}</p>
<template v-if="batch">
<p>批次 {{batch.batch_id}} · {{batch.total_rows}} 行</p>
<template v-if="batch.status==='REJECTED'">
<p class="error" role="alert">整批拒绝 · {{batch.errors.length}} 个错误 · {{batch.traceId}}</p>
<div class="scroll"><table><thead><tr><th>原始行</th><th>字段</th><th>错误码</th><th>原因</th></tr></thead>
<tbody><tr v-for="i in batch.errors.slice((errorPage-1)*20,errorPage*20)"><td>{{i.row_number}}</td><td>{{i.field}}</td><td>{{i.code}}</td><td>{{i.message}}</td></tr></tbody></table></div>
<footer v-if="batch.errors.length>20"><button :disabled="errorPage===1" @click="errorPage--">上一页</button><button :disabled="errorPage*20>=batch.errors.length" @click="errorPage++">下一页</button></footer>
</template>
<template v-else-if="batch.status==='VALIDATED'">
<p class="ok">校验通过，以下预览最多 10 行，尚未写入。</p>
<div class="scroll"><table><thead><tr><th>行</th><th>员工编号</th><th>月份</th><th>工作日</th><th>缺勤日</th><th>飞行分钟</th><th>班次</th></tr></thead>
<tbody><tr v-for="r in batch.preview"><td>{{r.row_number}}</td><td>{{r.employee_id}}</td><td>{{r.period_id}}</td><td>{{r.duty_days}}</td><td>{{r.absence_days}}</td><td>{{r.flight_minutes}}</td><td>{{r.flight_count}}</td></tr></tbody></table></div>
</template>
<p v-else class="ok" role="status">导入完成或已复用原批次，未覆盖既有考勤。</p>
</template>
<footer><button :disabled="busy" @click="importer?.close()">关闭</button>
<button :disabled="busy||!file" @click="upload(false)">预览校验</button>
<button class="primary" :disabled="busy||batch?.status!=='VALIDATED'" @click="upload(true)">确认导入</button></footer>
</dialog>
</template>

<style scoped>
fieldset{border:0;padding:0;margin:0;min-width:0}
dialog{width:min(840px,94vw)}
.ok{background:#e4f6ee;color:#096c51;padding:12px}
.scroll{max-height:58vh}
th{position:sticky;top:0}
</style>
