<script setup lang="ts">
import {computed,onMounted,ref} from 'vue'
import {request,type Employee,type Page} from '../../../api/personnel/directory'
import {assignments,AssignmentError,type Assignment,type Listing,type Review} from '../../../api/personnel/assignment'

import ExportCsv from '../ExportCsv.vue'
const props=defineProps<{token:string;canExport:boolean}>()
const applied=ref('')
const emit=defineEmits<{pending:[boolean]}>()
const states:Record<string,string>={DRAFT:'草稿',SUBMITTED:'待审核',APPROVED:'已通过',REJECTED:'已驳回',CANCELLED:'已取消'}
const labels:Record<string,string>={CREATE:'登记派驻',SUBMIT:'提交审核',APPROVE:'批准',REJECT:'驳回',CANCEL:'取消派驻',HISTORY:'审批记录',TIMELINE:'人员时间轴'}
const time=(s:string)=>s.replace('T',' ').replace(/\+08:00$/,'')
const empty=()=>({employee_id:'',destination_base_id:'',status:'',start_on:'',end_on:''})
const filters=ref(empty()),draft=ref({...empty(),position_code:'',start_at:'',end_at:''})
const page=ref<Listing>(),timeline=ref<Listing>(),staff=ref<Employee[]>([])
const base=(id:string)=>page.value?.bases.find(b=>b.base_id===id)?.name||id
const employee=computed(()=>staff.value.find(s=>s.employee_id===draft.value.employee_id))
const dialog=ref<HTMLDialogElement>(),mode=ref(''),row=ref<Assignment>()
const pending=ref(false),error=ref(''),notice=ref(''),comment=ref('')
const conflicts=ref<Assignment[]>([]),checked=ref(false),reviews=ref<Review[]>([])
let last='',key=''
function resetCheck(){conflicts.value=[];checked.value=false;error.value=''}
async function run(job:()=>Promise<void>){
  if(pending.value)return
  pending.value=true;emit('pending',true);notice.value=error.value=''
  try{await job()}catch(e){
    error.value=e instanceof Error?e.message:'请求失败'
    if(e instanceof AssignmentError)conflicts.value=e.overlaps
  }finally{pending.value=false;emit('pending',false)}
}
async function load(n=1){
  const submitted=JSON.stringify(filters.value)
  const q=new URLSearchParams({page:String(n)})
  for(const [k,v] of Object.entries(filters.value))if(v)q.set(k,v)
  page.value=await assignments<Listing>(props.token,'?'+q)
  applied.value=submitted
}
function search(n=1){run(()=>load(n))}
function close(){dialog.value?.close();resetCheck()}
function open(action:string,r?:Assignment){
  run(async()=>{
    mode.value=action;row.value=r;last=comment.value='';resetCheck()
    if(action==='CREATE'){
      draft.value={...empty(),position_code:'',start_at:'',end_at:''}
      const people:Employee[]=[]
      for(let n=1;;n++){
        const {data}=await request<Page<Employee>>(props.token,'employees?status=ACTIVE&page_size=100&page='+n)
        people.push(...data.items)
        if(!data.items.length||people.length>=data.total)break
      }
      staff.value=people
    }
    if(action==='HISTORY'&&r)
      reviews.value=(await assignments<{items:Review[]}>(props.token,'/'+r.assignment_id+'/reviews')).items
    if(action==='TIMELINE')await loadTimeline(1)
    dialog.value?.showModal()
  })
}
async function loadTimeline(n:number){
  timeline.value=await assignments<Listing>(props.token,'/timeline?employee_id='+encodeURIComponent(row.value!.employee_id)+'&page='+n)
}
function interval(){
  const d=draft.value
  if(!d.employee_id||!d.start_at||!d.end_at)throw Error('请选择员工并填写开始、结束时间')
  return {employee_id:d.employee_id,start_at:d.start_at+'+08:00',end_at:d.end_at+'+08:00'}
}
function check(){
  run(async()=>{
    resetCheck()
    const q=new URLSearchParams(interval())
    conflicts.value=(await assignments<{items:Assignment[]}>(props.token,'/conflicts?'+q)).items
    checked.value=true
  })
}
function save(){
  run(async()=>{
    const action=mode.value,r=row.value,review=['APPROVE','REJECT'].includes(action)
    const path=!r?'':'/'+r.assignment_id+'/'+(review?'review':action.toLowerCase())
    const data=!r?{...interval(),home_base_id:employee.value?.base_id,destination_base_id:draft.value.destination_base_id,
      position_code:draft.value.position_code}:{expected_version:r.version,comment:comment.value,decision:review?action:undefined}
    const payload=JSON.stringify([path,data])
    if(payload!==last){last=payload;key=crypto.randomUUID()}
    await assignments(props.token,path,data,key)
    close()
    if(!r)filters.value={...empty(),employee_id:draft.value.employee_id,status:'DRAFT'}
    notice.value=!r?'已保存草稿，请在清单中提交审核。':labels[action]+'成功'
    await load()
  })
}
onMounted(()=>search())
</script>
<template>
<div class="bar"><h1>派驻管理</h1>
<ExportCsv v-if="canExport" resource="assignments" :token="token" :filters="filters" :applied="applied" :busy="pending"/>
<button v-if="page?.can_create" :disabled="pending" class="primary" @click="open('CREATE')">＋ 登记派驻</button></div>
<section class="card">
<form @submit.prevent="search()">
<fieldset class="bar" :disabled="pending">
<input aria-label="派驻员工编号" placeholder="员工编号" size="13" v-model.trim="filters.employee_id">
<select aria-label="派驻基地" v-model="filters.destination_base_id"><option value="">全部派驻基地</option>
<option v-for="b in page?.bases" :value="b.base_id">{{b.name}}</option></select>
<select aria-label="派驻状态" v-model="filters.status"><option value="">全部状态</option>
<option v-for="(label,k) in states" :value="k">{{label}}</option></select>
<input type="date" aria-label="开始日期" v-model="filters.start_on">至<input type="date" aria-label="结束日期" v-model="filters.end_on">
<button class="primary">查询</button><button type="button" @click="filters=empty();search()">重置</button>
</fieldset>
</form>
<p>按北京时间查询与所选日期相交的记录。临时派驻期间，绩效仍归原属基地。</p>
<p v-if="notice" class="ok" role="status">{{notice}}</p>
<p v-if="error&&!dialog?.open" class="error" role="alert">{{error}}</p>
<template v-if="page">
<div class="scroll"><table><thead><tr><th>员工 / 派驻编号</th><th>原属 → 派驻基地</th><th>岗位</th><th>起止时间</th><th>状态</th><th>操作</th></tr></thead>
<tbody><tr v-for="r in page.items" :key="r.assignment_id">
<td><button class="link" title="查看人员时间轴" @click="open('TIMELINE',r)">{{r.employee_id}}</button>
<br><small class="code" :title="r.assignment_id">{{r.assignment_id}}</small></td>
<td>{{base(r.home_base_id)}} → {{base(r.destination_base_id)}}</td><td>{{r.position_code}}</td>
<td>{{time(r.start_at)}}<br>{{time(r.end_at)}}</td>
<td><span :class="r.status">{{states[r.status]}}</span></td>
<td><button class="link" :disabled="pending" @click="open('HISTORY',r)">审批记录</button>
<button v-for="action in page.actions[r.assignment_id]" :disabled="pending" :key="action" @click="open(action,r)"
 :class="{primary:action==='APPROVE'||action==='SUBMIT'}">{{labels[action]}}</button></td>
</tr></tbody></table></div>
<p v-if="!page.total">当前条件下没有派驻记录。</p>
<footer>共 {{page.total}} 条 · 第 {{page.page}} 页
<button :disabled="pending||page.page<=1" @click="search(page.page-1)">上一页</button>
<button :disabled="pending||page.page*page.page_size>=page.total" @click="search(page.page+1)">下一页</button></footer>
</template>
</section>
<dialog ref="dialog" @cancel="pending&&$event.preventDefault()">
<form @submit.prevent="save">
<h2>{{labels[mode]}}　{{row?.employee_id}}</h2>
<template v-if="mode==='CREATE'">
<fieldset class="grid" :disabled="pending" @input="resetCheck">
<label>员工<select required aria-label="登记员工" v-model="draft.employee_id" @change="draft.position_code=employee?.qualification||'';draft.destination_base_id=''">
<option value="">选择本队在职员工</option><option v-for="e in staff" :value="e.employee_id">{{e.employee_id}} · {{e.display_name}}</option></select></label>
<label>原属基地<input disabled :value="employee?base(employee.base_id):'随员工自动填写'"></label>
<label>派驻基地<select aria-label="登记目的基地" required v-model="draft.destination_base_id"><option value="">请选择</option>
<option v-for="b in page?.bases.filter(o=>o.base_id!==employee?.base_id)" :value="b.base_id">{{b.name}}</option></select></label>
<label>岗位<select required v-model="draft.position_code"><option v-for="q in ['MANAGER','CABIN','CREW','PROBATION','TRAINEE']">{{q}}</option></select></label>
<label>开始时间<input required type="datetime-local" step="1" v-model="draft.start_at"></label>
<label>结束时间<input required type="datetime-local" step="1" v-model="draft.end_at"></label>
</fieldset>
<p>按北京时间填写。上一条结束时刻与本条开始时刻相同也算重叠。</p>
<button type="button" :disabled="pending" @click="check">检查冲突</button>
<p v-if="checked&&!conflicts.length" class="ok">未发现生效派驻冲突，批准时会再次核对。</p>
</template>
<template v-else-if="mode==='TIMELINE'&&timeline">
<ol><li v-for="e in timeline.items" :key="e.assignment_id">{{time(e.start_at)}} 至 {{time(e.end_at)}}
<br>{{base(e.home_base_id)}} → {{base(e.destination_base_id)}} · {{e.position_code}} · {{states[e.status]}}</li></ol>
<footer v-if="timeline.total>20">
<button type="button" :disabled="pending||timeline.page===1" @click="run(()=>loadTimeline(timeline!.page-1))">上一页</button>
<button type="button" :disabled="pending||timeline.page*20>=timeline.total" @click="run(()=>loadTimeline(timeline!.page+1))">下一页</button>
</footer></template>
<template v-else-if="row">
<p>{{base(row.home_base_id)}} → {{base(row.destination_base_id)}} · {{row.position_code}} · {{states[row.status]}}</p>
<p>{{time(row.start_at)}} 至 {{time(row.end_at)}}</p>
<template v-if="mode==='HISTORY'">
<ol><li v-for="r in reviews" :key="r.expected_version">{{labels[r.action]}} · {{r.actor_id}} · {{time(r.reviewed_at)}}<br>
{{states[r.from_status]}} → {{states[r.to_status]}}　{{r.comment}}</li></ol>
<p v-if="!reviews.length">{{row.source_kind==='SEED'?'初始化记录，数据包未提供在线审核轨迹。':'尚无审批记录。'}}</p>
</template>
<label v-else>操作说明<textarea :required="mode!=='SUBMIT'" maxlength="1000" v-model.trim="comment" rows="3"></textarea></label>
</template>
<p v-if="error" class="error" role="alert">{{error}}</p>
<div class="error" v-if="conflicts.length">发现 {{conflicts.length}} 条重叠记录
<p v-for="e in conflicts">{{e.assignment_id}} · {{base(e.destination_base_id)}} · {{time(e.start_at)}} 至 {{time(e.end_at)}}</p></div>
<footer><button type="button" :disabled="pending" @click="close">关闭</button>
<button v-if="!['HISTORY','TIMELINE'].includes(mode)" class="primary" :disabled="pending||!!conflicts.length">
{{mode==='CREATE'?'保存草稿':'确认'+labels[mode]}}</button></footer>
</form></dialog>
</template>
<style scoped>
fieldset{border:0;margin:0;padding:0;min-width:0}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:0 14px}
dialog{width:min(710px,94vw)}
.code{max-width:145px;display:inline-block;overflow:hidden;text-overflow:ellipsis;vertical-align:middle}
.link{border:none;color:#115f9f;background:none;padding:4px 0}
td button+button{margin-left:8px}
.APPROVED,.ok{color:#087450;background:#e8f7f0}
.REJECTED{color:#a03923;background:#fff1e9}
.SUBMITTED{background:#fff4d5;color:#92600b}
span,.ok{border-radius:6px;padding:5px 8px}
textarea{border:1px solid #b3c5da;padding:10px;font:inherit}
ol{padding-left:16px;max-height:50vh;overflow:auto}
li{border-left:2px solid #a1c6e6;list-style:none;padding:8px 18px;position:relative}
li:before{content:'';position:absolute;left:-5px;top:15px;background:#1362a7;width:8px;height:8px;border-radius:50%}
</style>
