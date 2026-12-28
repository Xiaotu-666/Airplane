import type {Page} from './directory'

export type Work={duty_days:number;absence_days:number;flight_minutes:number;flight_count:number}
export type Attendance=Work & {attendance_id:string;employee_id:string;display_name:string;period_id:string;
  team_id:string;eligible:boolean;full_attendance:boolean;version:number}
export type Revision=Work & {revision_id:string;revision_no:number;source_kind:string;active:boolean}
type Missing={employee_id:string;display_name:string;team_id:string}
type Issue={row_number:number;field:string;message:string;code:string}
export type Batch={batch_id:string;status:string;total_rows:number;preview:(Work & {
  row_number:number;employee_id:string;period_id:string})[];errors:Issue[];traceId?:string}
export type Coverage={period_id:string;period_days:number;ready:boolean;details?:Missing[]}

export function attendanceApi(token:string){
  async function send<T>(path:string,body?:FormData,key?:string){
    const headers:Record<string,string>={Authorization:'Bearer '+token}
    if(key)headers['Idempotency-Key']=key
    const response=await fetch('/api/v1/'+path,{method:body?'POST':'GET',headers,body,
      signal:AbortSignal.timeout(body?75000:12000)})
    const data=await response.json().catch(()=>null)
    if(!data || (!response.ok && !['IMPORT_REJECTED','MISSING_ATTENDANCE'].includes(data.code)))
      throw Error(data?.message?data.message+' · '+data.traceId:'请求失败，请检查服务连接')
    return {data:data as T,canImport:response.headers.get('X-Attendance-Import')==='true'}
  }
  return {
    list:(params:URLSearchParams)=>send<Page<Attendance>>('attendance?'+params),
    coverage:(params:URLSearchParams)=>send<Coverage>('attendance/completeness?'+params),
    revisions:(id:string,page:number)=>send<Page<Revision>>('attendance/'+encodeURIComponent(id)+'/revisions?page='+page),
    upload:(file:File,mode:string,key:string)=>{
      const body=new FormData()
      body.set('mode',mode)
      body.set('file',file)
      return send<Batch>('imports/attendance',body,key)
    }
  }
}
