export type Org={org_id:string;org_name:string;parent_id:string|null;org_type:string}
export type Employee={employee_id:string;display_name:string;base_id:string;team_id:string;
  qualification:string;hire_date:string;status:string;version?:number}
export type Page<T>={items:T[];total:number;page:number;page_size:number}

export async function request<T>(token:string,path:string,method='GET',body?:unknown,key?:string){
  const headers:Record<string,string>={Authorization:'Bearer '+token}
  if(key){
    headers['Idempotency-Key']=key
    headers['Content-Type']='application/json'
  }
  const res=await fetch('/api/v1/'+path,{headers,method,body:JSON.stringify(body),signal:AbortSignal.timeout(12000)})
  const data=await res.json().catch(()=>null)
  if(!res.ok||!data)throw Error(data?.message?data.message+' · '+data.traceId:'请求失败，请检查网关连接（'+res.status+'）')
  return {data:data as T,write:res.headers.get('X-Personnel-Write')==='true',
    canExport:res.headers.get('X-Personnel-Export')==='true',
    imports:(res.headers.get('X-Directory-Import')||'').split(',').filter(Boolean)}
}
