import assert from 'node:assert/strict'
import {createHash,randomUUID as uuid} from 'node:crypto'
import {readFileSync,writeFileSync} from 'node:fs'
import {join} from 'node:path'
import {setTimeout as sleep} from 'node:timers/promises'

export async function verify({api,tokens,target,jar,grants,performanceToken,workflowToken,workflow,query,restart}){
  const tests=[]
  async function call(role,path,status,body,key=uuid()){
    const trace=uuid()
    const internal=['workflow','performance'].includes(role)
    const token=role==='workflow'?workflowToken:role==='performance'?performanceToken:tokens.get(role)
    const headers={'X-Trace-Id':trace,'X-Service-Name':role,Authorization:'Bearer '+token,'Content-Type':'application/json'}
    if(key)headers['Idempotency-Key']=key
    const res=await fetch(api+(internal?'/internal':'/api')+'/v1/'+path,{headers,method:body?'POST':'GET',body:JSON.stringify(body)})
    const data=await res.json()
    assert.ok([status].flat().includes(res.status),path+' '+res.status+' '+JSON.stringify(data).slice(0,280))
    assert.equal(res.headers.get('x-trace-id'),trace)
    if(res.status>=400)assert.equal(data.traceId,trace)
    tests.push({role,path,trace,status:res.status,body,key,result:data.items?{total:data.total,first:data.items[0]}:data})
    return data
  }
  const root='attendance-corrections',guard='source-guards',snap='personnel-snapshots'
  const scope={period_id:'2025-03',scope_type:'BASE',scope_id:'BASE-01'}
  const all={...scope,scope_type:'ALL',scope_id:'CO-SIM'}
  const version=(s=scope)=>call('performance','input-versions?'+new URLSearchParams(s),200)
  const before=await version()
  const task={...scope,task_id:'T1',operator_id:'tester',rule_set_version:'CABIN-1.1'}
  grants.set('T1',{authorized:true,operator_id:'tester',period_id:scope.period_id,base_ids:['BASE-01']})
  const meta=await call('performance',snap,201,task,'T1-personnel')
  const frozen=()=>call('performance',snap+'/'+meta.snapshot_id+'?page=1&page_size=100',200)
  const original=await frozen()
  const input={attendance_id:'AT-03-0001',expected_version:0,reason:'补录经核对的飞行时间',
    work:{duty_days:19,absence_days:0,flight_minutes:4100,flight_count:10}}
  const list=root+'?attendance_id='+input.attendance_id
  for(const role of ['admin','self','audit','leader','otherTeam','dept'])await call(role,root,403,input)
  await call('otherTeam',list,403)
  await call('team',root,422,input,null)
  await call('team',root,422,{...input,reason:' '})
  await call('team',root,422,{...input,work:{...input.work,duty_days:29}})
  await call('team',root,422,{...input,work:{...input.work,flight_count:1.9}})
  await call('team',root,422,{...input,expected_version:0.5})
  await call('team',root,422,{...input,work:{...input.work,flight_minutes:4071}})
  await call('team',root,409,{...input,expected_version:1})
  const appeal={...input,appeal_id:'AP1'}
  await call('team',root,503,appeal)
  workflow.set('AP1',{appeal_id:'AP1',status:'CORRECTION_PENDING',attendance_id:'other',previous_revision_id:'SEED-AT-03-0001'})
  await call('team',root,409,appeal)
  workflow.get('AP1').attendance_id=input.attendance_id
  const draft=await call('team',root,201,appeal,'create')
  assert.deepEqual(await call('team',root,201,appeal,'create'),draft)
  await call('team',root,409,input,'create')
  const path=d=>root+'/'+d.revision_id
  const submit=d=>call('team',path(d)+'/submit',200,{expected_version:0})
  const review=(d,status=200,decision='APPROVE',key=uuid(),role='dept')=>
    call(role,path(d)+'/review',status,{expected_version:1,decision,comment:'核对原始排班记录'},key)
  await call('otherTeam',path(draft),403)
  await call('dept',path(draft)+'/review',409,{expected_version:0,decision:'APPROVE',comment:'核对'})
  assert.equal((await submit(draft)).status,'SUBMITTED')
  await review(draft,403,'APPROVE',uuid(),'sameSubject')
  await call('dept',path(draft)+'/review',422,{expected_version:1,decision:'APPROVE'})
  assert.equal((await call('audit',list,200)).items[0].status,'SUBMITTED')
  const rejected=await call('team',root,201,input)
  await submit(rejected)
  assert.equal((await review(rejected,200,'REJECT')).status,'REJECTED')
  assert.deepEqual(await version(),before)
  const request={...scope,command_id:'CMD1',expected_source_version:before.source_version}
  await call('performance',guard,401,request)
  await call('workflow','input-versions?'+new URLSearchParams(scope),401)
  const held=await call('workflow',guard,200,request)
  assert.equal(held.status,'HELD')
  assert.deepEqual(await call('workflow',guard,200,request),held)
  await call('workflow',guard,409,{...request,...all})
  const allReq={...all,command_id:'CMD2',expected_source_version:(await version(all)).source_version}
  assert.equal((await call('workflow',guard,409,allReq)).code,'SOURCE_BUSY')
  assert.equal((await review(draft,409)).code,'SOURCE_BUSY')
  const release=guard+'/'+held.guard_id+'/release'
  const cmd={command_id:'CMD1'}
  await call('workflow',release,403,{command_id:'wrong'})
  await call('workflow',release,503,cmd)
  await restart()
  assert.deepEqual(await call('workflow',guard+'/'+held.guard_id,200),held)
  workflow.set('CMD1',{...cmd,status:'PREPARING'})
  await call('workflow',release,409,cmd)
  assert.equal((await review(draft,409)).code,'SOURCE_BUSY')
  workflow.set('CMD1',{...cmd,status:'COMMITTED'})
  assert.equal((await call('workflow',release,200,cmd)).terminal_status,'COMMITTED')
  assert.equal((await call('workflow',guard,200,request)).status,'RELEASED')
  const heldAll=await call('workflow',guard,200,allReq)
  assert.equal(query("SELECT COUNT(*) FROM scope_guard WHERE command_id='CMD2'"),'4')
  workflow.set('CMD2',{command_id:'CMD2',status:'ABORTED'})
  for(let i=0;i<20 && query("SELECT COUNT(*) FROM scope_guard WHERE command_id='CMD2'")!=='0';i++)await sleep(500)
  assert.equal((await call('workflow',guard+'/'+heldAll.guard_id,200)).terminal_status,'ABORTED')
  const approved=await review(draft,200,'APPROVE','approve')
  assert.equal(approved.status,'APPROVED')
  const audit=await call('workflow','personnel-audits?object_type=ATTENDANCE_REVISION&object_id='+approved.revision_id,200)
  assert.equal(audit.total,3)
  assert.equal(audit.items[0].role,'DEPT_REVIEWER')
  assert.equal(audit.items[0].before_version,'1')
  assert.equal(audit.items[0].after_version,'2')
  workflow.delete('AP1')
  assert.deepEqual(await review(draft,200,'APPROVE','approve'),approved)
  const after=await version()
  assert.equal(after.watermarks['BASE-01'],before.watermarks['BASE-01']+1)
  assert.equal((await call('workflow',guard,409,{...request,command_id:'CMD3'})).code,'SOURCE_STALE')
  assert.deepEqual(await frozen(),original)
  const history=await call('self','attendance/'+input.attendance_id+'/revisions',200)
  assert.equal(history.total,2)
  assert.equal(history.items[0].flight_minutes,4100)
  assert.equal(history.items[1].flight_minutes,4071)
  const pair=[]
  for(const flight_count of [11,12]){
    const d=await call('team',root,201,{...input,expected_version:1,work:{...input.work,flight_count}})
    pair.push(await submit(d))
  }
  const results=await Promise.all(pair.map(d=>review(d,[200,409])))
  assert.deepEqual(results.map(r=>r.status||r.code).sort(),['APPROVED','SOURCE_STALE'])
  assert.equal((await version()).watermarks['BASE-01'],before.watermarks['BASE-01']+2)
  assert.equal(query("SELECT COUNT(*) FROM audit_log WHERE action='CORRECTION_APPROVED'"),'2')
  assert.equal(query("SELECT COUNT(*) FROM audit_log WHERE action='GUARD_RELEASED'"),'2')
  const competing=await submit(await call('team',root,201,{...input,expected_version:2,
    work:{...input.work,flight_count:13}}))
  const race={...request,command_id:'CMD4',expected_source_version:(await version()).source_version}
  const [publication,correction]=await Promise.all([
    call('workflow',guard,[200,409],race),review(competing,[200,409])])
  if(publication.status==='HELD'){
    assert.equal(correction.code,'SOURCE_BUSY')
    workflow.set('CMD4',{command_id:'CMD4',status:'ABORTED'})
    await call('workflow',guard+'/'+publication.guard_id+'/release',200,{command_id:'CMD4'})
    await review(competing)
  }else{
    assert.equal(publication.code,'SOURCE_STALE')
    assert.equal(correction.status,'APPROVED')
  }
  assert.equal((await version()).watermarks['BASE-01'],before.watermarks['BASE-01']+3)
  assert.equal(query("SELECT COUNT(*) FROM scope_guard WHERE command_id IS NOT NULL"),'0')
  writeFileSync(join(target,'corrections-evidence.json'),JSON.stringify({
    sha256:createHash('sha256').update(readFileSync(jar)).digest('hex'),tests},null,2))
  console.log(tests.length,'checks passed: corrections, guards, recovery, concurrency, frozen snapshots')
}
