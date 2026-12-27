import assert from 'node:assert/strict'
import {randomUUID as uuid,createHash} from 'node:crypto'
import {readFileSync,writeFileSync} from 'node:fs'
import {join} from 'node:path'

const sha=b=>createHash('sha256').update(b).digest('hex')
export async function verify({api,tokens,roles,target,jar,workflowToken,performanceToken,query,restart}){
  const tests=[]
  async function call(user,path,status,body,key=uuid()){
    const trace=uuid()
    const headers={'X-Trace-Id':trace,'X-Service-Name':'workflow','X-Role':'SYSTEM_ADMIN','Content-Type':'application/json'}
    const token=user==='workflow'?workflowToken:user==='performance'?performanceToken:tokens.get(user)
    if(token)headers.Authorization='Bearer '+token
    if(body&&key)headers['Idempotency-Key']=key
    const r=await fetch(api+path,{headers,method:body?'POST':'GET',body:JSON.stringify(body)})
    const bytes=Buffer.from(await r.arrayBuffer())
    assert.equal(r.status,status,path+' '+r.status+' '+bytes.toString().slice(0,220))
    assert.equal(r.headers.get('x-trace-id'),trace)
    if(r.headers.get('content-type')?.startsWith('text/csv')){
      assert.ok(r.headers.get('cache-control').includes('no-store'))
      assert.match(r.headers.get('content-disposition'),/attachment;.*\.csv/)
      assert.equal(bytes[0],0xef)
      tests.push({path,user,status,trace,sha256:sha(bytes),bytes:bytes.length})
      return bytes
    }
    const result=JSON.parse(bytes)
    if(status>=400)assert.equal(result.traceId,trace)
    tests.push({path,user,status,trace,body,result})
    return result
  }
  const staff='/api/v1/exports/employees',assign='/api/v1/exports/assignments'
  const csv=(filters={})=>({format:'CSV',filters})
  await call('anon',staff,401,csv())
  await call('audit',staff,403,csv())
  await call('team',staff,403,csv({team_id:'TEAM-02-01'}))
  await call('team',staff,403,csv({base_id:'BASE-02'}))
  await call('self',assign,403,csv({employee_id:'SIM-E0002'}))
  await call('team',staff,422,csv(),null)
  await call('team',staff,422,{format:'XLSX',filters:{}})
  await call('team',staff,422,csv({status:'ANY'}))
  await call('team',staff,422,csv({unexpected:'value'}))
  await call('team',assign,422,csv({start_on:'2025-02-30'}))
  await call('team',assign,422,csv({start_on:'2025-02-01',end_on:'2025-01-01'}))
  assert.equal(query('SELECT COUNT(*) FROM export_task'),'0')
  const all=await call('admin',staff,202,csv())
  assert.equal(all.row_count,240)
  assert.equal((await call('admin',all.download_url,200)).toString().split('\r\n').length,242)
  const empty=await call('admin',staff,202,csv({employee_id:'MISSING'}))
  assert.equal(empty.row_count,0)
  const own=await call('self',staff,202,csv())
  assert.equal(own.row_count,1)
  assert.ok((await call('self',own.download_url,200)).toString().includes('SIM-E0001'))
  const filter={employee_id:'SIM-E0001',destination_base_id:'BASE-02',status:'APPROVED',start_on:'2025-03-05',end_on:'2025-03-06'}
  const a=await call('team',assign,202,csv(filter))
  assert.equal(a.row_count,1)
  assert.ok((await call('team',a.download_url,200)).toString().includes('AS-0001'))
  for(const [i,name] of ['=1+2','+SUM(2,3)','-10','@TEST','  =4','a,"quoted"'].entries())
    query("UPDATE employees SET display_name='"+name+"' WHERE employee_id='SIM-E000"+(i+1)+"'")
  const body=csv({team_id:'TEAM-01-01',status:'ACTIVE'})
  const [t,replay]=await Promise.all([1,2].map(()=>call('team',staff,202,body,'same')))
  assert.deepEqual(t,replay)
  assert.equal(t.row_count,Number(query("SELECT COUNT(*) FROM employees WHERE team_id='TEAM-01-01' AND status='ACTIVE'")))
  assert.deepEqual(await call('team',t.status_url,200),t)
  await call('team',staff,409,csv(),'same')
  await call('team',assign,409,csv(),'same')
  await call('admin',t.status_url,403)
  await call('leader',t.download_url,403)
  await call('anon',t.download_url,401)
  await call('team','/api/v1/export-tasks/MISSING',404)
  const bytes=await call('team',t.download_url,200)
  assert.equal(sha(bytes),t.version_id)
  for(const v of ['=1+2','+SUM(2,3)','-10','@TEST','  =4'])assert.ok(bytes.toString().includes("\"'"+v+"\""),v)
  assert.ok(bytes.toString().includes('"a,""quoted"""'))
  assert.ok(!bytes.toString().includes('TEAM-02-01'))
  query("UPDATE employees SET display_name='更新测试' WHERE employee_id='SIM-E0001'")
  await restart()
  assert.deepEqual(await call('team',staff,202,body,'same'),t)
  assert.deepEqual(await call('team',t.download_url,200),bytes)
  const last=tests.at(-1)
  const audit='/internal/v1/personnel-audits?object_type=EXPORT_TASK&object_id='+t.task_id
  await call('audit',audit,401)
  await call('performance',audit,401)
  await call('workflow',audit+'&page_size=101',422)
  const log=await call('workflow',audit,200)
  assert.equal(log.total,3)
  assert.equal(log.items.filter(x=>x.action==='EXPORT_CREATE').length,1)
  const download=(await call('workflow',audit+'&traceId='+last.trace,200)).items[0]
  assert.equal(download.before_version,t.version_id)
  assert.equal(download.after_version,t.version_id)
  assert.equal(download.role,'TEAM_ASSISTANT')
  assert.equal(download.actor_id,'team')
  assert.match(download.occurred_at,/Z$/)
  roles.team=['TEAM_LEADER','TEAM','TEAM-01-01']
  await call('team',t.download_url,403)
  roles.team=['TEAM_ASSISTANT','TEAM','TEAM-01-01']
  query("UPDATE employees SET team_id='TEAM-01-02' WHERE employee_id='SIM-E0001'")
  await call('team',t.status_url,403)
  await call('team',t.download_url,403)
  await call('team',a.download_url,403)
  query("UPDATE personnel_export_file SET content='tampered' WHERE task_id='"+all.task_id+"'")
  await call('admin',all.download_url,409)
  query("UPDATE export_task SET expires_at=UTC_TIMESTAMP()-INTERVAL 1 DAY WHERE task_id='"+own.task_id+"'")
  await call('self',own.status_url,410)
  await call('self',own.download_url,410)
  assert.equal(query("SELECT COUNT(*) FROM audit_log WHERE action='EXPORT_CREATE'"),'5')
  await call('admin','/api/v1/employees',201,{employee_id:'E-LOG',display_name:'审计测试',
    base_id:'BASE-01',team_id:'TEAM-01-01',qualification:'CABIN',status:'ACTIVE',hire_date:'2025-01-01'})
  const employeeLog=await call('workflow','/internal/v1/personnel-audits?object_type=EMPLOYEE&object_id=E-LOG',200)
  assert.equal(employeeLog.items[0].role,'SYSTEM_ADMIN')
  assert.equal(employeeLog.items[0].after_version,'0')
  writeFileSync(join(target,'exports-evidence.json'),JSON.stringify({jarSha256:sha(readFileSync(jar)),tests},null,2))
  console.log('PASS FR-14',tests.length,'HTTP checks: permissions, CSV, restart, ownership, expiry, audit')
}
