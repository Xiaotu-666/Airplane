import type {Page} from './directory'

export type Assignment={
  assignment_id:string;employee_id:string;home_base_id:string;destination_base_id:string
  position_code:string;start_at:string;end_at:string;status:string;version:number;source_kind:string
}
export type Review={action:string;actor_id:string;from_status:string;to_status:string;comment:string|null;reviewed_at:string;expected_version:number}
export type Listing=Page<Assignment>&{
  actions:Record<string,string[]>;can_create:boolean;bases:{base_id:string;name:string}[]
}

export class AssignmentError extends Error{
  constructor(message:string,public overlaps:Assignment[]){super(message)}
}

export async function assignments<T>(token:string,path:string,body?:unknown,key?:string){
  const headers:Record<string,string>={Authorization:'Bearer '+token}
  if(key){
    headers['Idempotency-Key']=key
    headers['Content-Type']='application/json'
  }
  const r=await fetch('/api/v1/assignments'+path,{headers,method:body?'POST':'GET',
    body:JSON.stringify(body),signal:AbortSignal.timeout(12000)})
  const data=await r.json().catch(()=>null)
  if(!r.ok||!data)throw new AssignmentError(data?.message?data.message+' · '+data.traceId:'无法连接人员服务',
    data?.code==='OVERLAP'?data.details:[])
  return data as T
}
