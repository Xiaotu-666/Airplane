<script setup lang="ts">
import {computed,ref} from 'vue'
import {uploadCsv,type Batch} from '../../../api/personnel/imports'

const props=defineProps<{token:string;types:string[]}>()
const emit=defineEmits<{pending:[boolean]}>()
const type=ref(props.types[0]),file=ref<File>(),batch=ref<Batch>()
const pending=ref(false),error=ref(''),page=ref(1),input=ref<HTMLInputElement>()
const labels:Record<string,string>={employees:'员工档案',assignments:'派驻草稿'}
const names:Record<string,string>={employee_id:'员工编号',display_name:'姓名',base_id:'基地',team_id:'队别',
 qualification:'资格',hire_date:'入职日期',status:'状态',assignment_id:'派驻编号',home_base_id:'原属基地',
 destination_base_id:'派驻基地',position_code:'岗位',start_at:'开始时间',end_at:'结束时间'}
const columns=computed(()=>Object.keys(batch.value?.preview?.[0]?.values||{}))
const issues=computed(()=>batch.value?.errors||[])
let previewKey='',commitKey=''
function reset(){
  batch.value=undefined;error.value='';page.value=1
  file.value=input.value?.files?.[0]
  if(file.value&&(!file.value.name.toLowerCase().endsWith('.csv')||file.value.size>4*1024*1024)){
    error.value='请选择不超过 4 MiB 的 CSV 文件';file.value=undefined
  }
  previewKey=crypto.randomUUID()
  commitKey=crypto.randomUUID()
}
function change(){
  if(input.value)input.value.value=''
  reset()
}
async function submit(commit:boolean){
  if(pending.value||!file.value)return
  if(commit&&batch.value?.status!=='VALIDATED')return
  error.value='';pending.value=true;emit('pending',true);page.value=1
  try{
    batch.value=await uploadCsv(props.token,type.value,file.value,commit?'COMMIT':'PREVIEW',commit?commitKey:previewKey)
  }catch(e){
    error.value=e instanceof Error?e.message:'上传失败，可使用同一文件重试'
  }finally{pending.value=false;emit('pending',false)}
}
</script>
<template>
<div class="bar"><h1>批量导入</h1><a :href="'/'+type+'-template.csv'" download>下载{{labels[type]}}模板</a></div>
<section class="card">
<div class="bar">
<label>导入内容<select v-model="type" @change="change" :disabled="pending">
<option v-for="t in types" :key="t" :value="t">{{labels[t]}}</option></select></label>
<label>选择 CSV 文件<input type="file" accept=".csv" ref="input" :disabled="pending" @change="reset"></label>
<button :disabled="pending||!file||!!batch" @click="submit(false)">预览校验</button>
<button class="primary" :disabled="pending||batch?.status!=='VALIDATED'" @click="submit(true)">确认导入</button>
<button :disabled="pending" @click="change">重新选择</button>
</div>
<p>UTF-8 或 UTF-8 BOM，最多 10,000 条、4 MiB。请保留模板表头。任一行有误时，整批都不会写入。</p>
<p v-if="type==='employees'">员工编号不能复用，队别必须属于相应基地。日期格式为 YYYY-MM-DD，状态填写 ACTIVE 或 INACTIVE。</p>
<p v-else>仅导入本队员工的 DRAFT 草稿。起止时间示例 2025-05-10T00:00:00+08:00。保存后请到派驻管理提交审核。</p>
<p v-if="pending" role="status">正在处理，请稍候…</p>
<p v-if="error" class="error" role="alert">{{error}}</p>
</section>
<section class="card results" v-if="batch">
<div class="bar"><h2>{{labels[type]}} · {{batch.total_rows}} 条</h2><small>批次 {{batch.batch_id}}</small></div>
<template v-if="batch.status==='REJECTED'">
<p role="alert" class="error">整批拒绝，未写入业务数据。共 {{issues.length}} 个错误，请按原始行号修正后重新选择文件。</p>
<div class="scroll"><table><thead><tr><th>原始行号</th><th>字段</th><th>错误码</th><th>原因</th></tr></thead>
<tbody><tr v-for="e in issues.slice((page-1)*20,page*20)" :key="e.row_number+e.field+e.code">
<td>{{e.row_number}}</td><td>{{e.field}}</td><td>{{e.code}}</td><td>{{e.message}}</td></tr></tbody></table></div>
<footer v-if="issues.length>20">第 {{page}} 页<button :disabled="page===1" @click="page--">上一页</button>
<button :disabled="page*20>=issues.length" @click="page++">下一页</button></footer>
</template>
<template v-else-if="batch.status==='VALIDATED'">
<p class="ok" role="status">{{batch.existing?'文件已导入，确认后将复用原批次。':'校验通过，尚未写入。'}}预览最多显示 10 行。</p>
<div class="scroll"><table><thead><tr><th>原始行号</th><th v-for="c in columns" :key="c">{{names[c]||c}}</th></tr></thead>
<tbody><tr v-for="r in batch.preview" :key="r.row_number"><td>{{r.row_number}}</td>
<td v-for="c in columns" :key="c">{{r.values[c]}}</td></tr></tbody></table></div>
</template>
<p v-else role="status" class="ok">{{batch.existing?'已复用原批次，未重复写入。':type==='employees'?'员工已导入，可在组织与员工页面查看。':'派驻草稿已导入，请到派驻管理提交审核。'}}</p>
<small>请求追踪号 {{batch.traceId}}</small>
</section>
</template>
<style scoped>
.results{margin-top:18px}
.bar{align-items:end}
h2{font-size:18px;margin:0 auto 0 0}
label{margin:0}
.ok{color:#076548;background:#e5f8ef;padding:12px}
small{display:block;overflow-wrap:anywhere;margin-top:10px}
a{align-self:center;color:#165a98}
input{max-width:100%}
</style>
