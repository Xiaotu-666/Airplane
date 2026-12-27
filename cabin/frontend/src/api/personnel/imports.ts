type Issue={row_number:number;field:string;code:string;message:string;stage:string}
type Sample={row_number:number;values:Record<string,string>}
export type Batch={batch_id:string;status:'IMPORTED'|'VALIDATED'|'REJECTED';total_rows:number;
  existing:boolean;preview?:Sample[];errors?:Issue[];traceId:string}
export async function uploadCsv(token:string,type:string,file:File,mode:'PREVIEW'|'COMMIT',key:string):Promise<Batch>{
  const body=new FormData()
  body.set('file',file)
  body.set('mode',mode)
  const response=await fetch('/api/v1/imports/'+type,{method:'POST',body,signal:AbortSignal.timeout(75000),
    headers:{Authorization:'Bearer '+token,'Idempotency-Key':key}})
  const result=await response.json().catch(()=>null)
  if(!result||(!response.ok&&result.status!=='REJECTED')){
    throw Error(result?.message?result.message+' · '+result.traceId:'上传失败，请检查网关和文件大小')
  }
  return {...result,traceId:response.headers.get('X-Trace-Id')||result.traceId}
}
