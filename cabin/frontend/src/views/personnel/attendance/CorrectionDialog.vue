<script setup lang="ts">
import {ref} from 'vue'
import {attendanceApi,type Attendance,type Work,type Corrections,type Correction} from '../../../api/personnel/attendance'
const props=defineProps<{token:string}>()
const emit=defineEmits<{changed:[]}>()
const api=attendanceApi(props.token)
const dialog=ref<HTMLDialogElement>(),row=ref<Attendance>(),records=ref<Corrections>()
const work=ref<Work>(),reason=ref(''),appeal=ref(''),comments=ref<Record<string,string>>({})
const busy=ref(false),error=ref(''),message=ref('')
const labels={duty_days:'工作日',absence_days:'缺勤日',flight_minutes:'飞行分钟',flight_count:'班次'}
const states:Record<string,string>={DRAFT:'草稿',SUBMITTED:'待审核',APPROVED:'已通过',REJECTED:'已驳回'}
const buttons:Record<string,string>={SUBMIT:'提交更正',APPROVE:'通过更正',REJECT:'驳回更正'}
let last='',key='',changed=false
async function run(job:()=>Promise<void>){
  if(busy.value)return
  busy.value=true
  error.value=message.value=''
  try{await job()}catch(e){error.value=e instanceof Error?e.message:'请求失败，请刷新后重试'}
  finally{busy.value=false}
}
async function refresh(){
  records.value=(await api.corrections(row.value!.attendance_id)).data
}
function open(r:Attendance){
  row.value=r
  work.value={duty_days:r.duty_days,absence_days:r.absence_days,flight_minutes:r.flight_minutes,flight_count:r.flight_count}
  reason.value=appeal.value=last=''
  comments.value={}
  changed=false
  records.value=undefined
  dialog.value?.showModal()
  run(refresh)
}
function save(path:string,input:object){
  run(async()=>{
    const body=JSON.stringify(input)
    if(last!==path+body){last=path+body;key=crypto.randomUUID()}
    const {data}=await api.change(path,body,key)
    if(data.status==='APPROVED')changed=true
    if(!path)reason.value=appeal.value=''
    last=''
    message.value='修订 v'+data.revision_no+' · '+states[data.status]
    await refresh()
  })
}
function create(){
  save('',{attendance_id:row.value!.attendance_id,expected_version:row.value!.version,
    work:work.value,reason:reason.value,appeal_id:appeal.value||null})
}
function act(r:Correction,action:string){
  const review=action!=='SUBMIT'
  save('/'+r.revision_id+(review?'/review':'/submit'),{expected_version:r.version,
    ...(review?{decision:action,comment:comments.value[r.revision_id]}:{})})
}
defineExpose({open})
</script>

<template>
<dialog ref="dialog" @cancel="busy&&$event.preventDefault()" @close="changed&&emit('changed')">
<header class="bar"><h2>考勤更正 · {{row?.period_id}}</h2>
<button :disabled="busy" @click="dialog?.close()">关闭</button></header>
<p>{{row?.display_name}} · {{row?.employee_id}}　审核通过后才会替换生效考勤。</p>
<p v-if="error" role="alert" class="error">{{error}}</p>
<p v-if="message" role="status" class="ok">{{message}}</p>
<fieldset :disabled="busy">
<form v-if="records?.can_create && row && work" @submit.prevent="create">
<div class="fields">
<label v-for="(label,k) in labels" :key="k">{{label}}（原 {{row[k]}}）
<input type="number" required min="0" step="1" :max="k.endsWith('days')?31:2147483647" v-model.number="work[k]" :aria-label="'更正'+label"></label>
</div>
<label>更正理由<input v-model.trim="reason" maxlength="1000" required></label>
<div class="bar"><label>申诉编号（可选）<input v-model.trim="appeal" maxlength="64"></label>
<button class="primary" :disabled="!reason">保存更正草稿</button></div>
</form>
<p v-if="records&&!records.items.length">暂无更正记录</p>
<article v-for="r in records?.items" :key="r.revision_id">
<strong>v{{r.revision_no}} · {{states[r.status]}}</strong>　申请人 {{r.created_by}}
<span v-if="r.appeal_id"> · 申诉 {{r.appeal_id}}</span>
<p>{{r.reason}}</p>
<div class="fields"><div v-for="(label,k) in labels" :key="k">{{label}}<br>
<span :class="{delta:r.original[k]!==r.work[k]}">{{r.original[k]}} → {{r.work[k]}}</span></div></div>
<p v-if="r.reviewed_by">审核人 {{r.reviewed_by}} · {{r.review_comment}}</p>
<label v-if="r.actions.includes('REJECT')">审核意见<input v-model.trim="comments[r.revision_id]" maxlength="1000"></label>
<button v-for="action in r.actions" :key="action" :class="{primary:action!=='REJECT'}"
 :disabled="action!=='SUBMIT'&&!comments[r.revision_id]" @click="act(r,action)">{{buttons[action]}}</button>
</article>
</fieldset>
</dialog>
</template>
<style scoped>
dialog{width:min(760px,95vw);overflow-wrap:anywhere}
header{justify-content:space-between}
fieldset{min-width:0;padding:0;border:0}
.fields{display:grid;grid-template-columns:repeat(auto-fit,minmax(128px,1fr));gap:12px;background:#f2f7fa;padding:14px;border-radius:10px}
label{display:grid;gap:5px;margin:8px 0}
input{width:100%;min-width:0}
article{padding:18px 0;border-top:1px solid #d2dfe7}
.delta{color:#006859;font-weight:700}
article button{margin:10px 8px 0 0}
</style>
