<script setup lang="ts">
import {computed,ref} from 'vue'
import {request} from '../../api/personnel/directory'
type Task={task_id:string;status:string;row_count:number;expires_at:string;version_id:string}
const props=defineProps<{token:string;resource:'employees'|'assignments';filters:Record<string,string>;applied:string;busy:boolean}>()
const title=computed(()=>props.resource==='employees'?'人员':'派驻')
const dirty=computed(()=>props.applied!==JSON.stringify(props.filters))
const dialog=ref<HTMLDialogElement>(),task=ref<Task>(),loading=ref(false),error=ref(''),done=ref(false)
let key=''
function open(){
  if(dirty.value||loading.value)return
  task.value=undefined
  done.value=false
  key=crypto.randomUUID()
  dialog.value?.showModal()
  prepare()
}
async function prepare(){
  error.value=''
  loading.value=true
  try{
    const filters=Object.fromEntries(Object.entries(props.filters).filter(([,v])=>v))
    const created=(await request<Task>(props.token,'exports/'+props.resource,'POST',{filters,format:'CSV'},key)).data
    const path='export-tasks/'+encodeURIComponent(created.task_id)
    const info=(await request<Task>(props.token,path)).data
    if(info.status!=='SUCCEEDED')throw Error('文件尚未就绪，请稍后重试')
    task.value=info
  }catch(e){error.value=e instanceof Error?e.message:'创建失败'}
  finally{loading.value=false}
}
async function download(){
  const current=task.value
  if(!current||loading.value)return
  error.value=''
  done.value=false
  loading.value=true
  try{
    const response=await fetch('/api/v1/export-tasks/'+encodeURIComponent(current.task_id)+'/download',{
      headers:{Authorization:'Bearer '+props.token},signal:AbortSignal.timeout(60000)})
    if(!response.ok){
      const data=await response.json().catch(()=>null)
      throw Error(data?.message?data.message+' · '+data.traceId:'文件下载失败')
    }
    if(!response.headers.get('content-type')?.startsWith('text/csv'))throw Error('下载格式异常')
    const url=URL.createObjectURL(await response.blob())
    const link=document.createElement('a')
    link.href=url
    link.download=props.resource+'-'+current.task_id+'.csv'
    link.click()
    setTimeout(()=>URL.revokeObjectURL(url),30000)
    done.value=true
  }catch(e){error.value=e instanceof Error?e.message:'下载失败'}
  finally{loading.value=false}
}
</script>

<template>
<button type="button" :disabled="busy||dirty||loading" @click="open">导出{{title}} CSV</button>
<small v-if="dirty&&!busy">请先查询，再按筛选条件导出</small>
<dialog ref="dialog" @cancel="loading&&$event.preventDefault()">
<h2>{{title}}导出</h2>
<p>包含当前筛选下的全部授权记录，覆盖所有分页。</p>
<p v-if="loading" role="status">{{task?'正在下载':'正在生成 CSV…'}}</p>
<section v-if="task">
<strong>文件已就绪 · {{task.row_count}} 条</strong>
<p>有效期至 {{new Date(task.expires_at).toLocaleString('zh-CN')}}</p>
<small>任务编号 {{task.task_id}}</small>
</section>
<p v-if="error" role="alert" class="error">{{error}}</p>
<p v-if="done" class="ok" role="status">已发起下载</p>
<footer>
<button :disabled="loading" @click="dialog?.close()">关闭</button>
<button v-if="task" class="primary" :disabled="loading" @click="download">下载 CSV</button>
<button v-else-if="error" :disabled="loading" @click="prepare">重试</button>
</footer>
</dialog>
</template>

<style scoped>
dialog{width:min(470px,94vw);overflow-wrap:anywhere}
section{padding:16px;background:#f1f7f8;border-radius:10px}
strong{color:#006859}
</style>
