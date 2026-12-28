import assert from 'node:assert/strict'
import {createHash,randomUUID as uuid} from 'node:crypto'
import {readFileSync,writeFileSync} from 'node:fs'
import {join} from 'node:path'

export async function verify({api,tokens,target,jar,grants,performanceToken,query,restart}){
  const pack=process.env.CABIN_DATA_DIR||join(target,'../../../../02_数据包')
  function records(file){
    const [header,...rows]=readFileSync(join(pack,file),'utf8').trim().split(/\r?\n/)
    return rows.map(line=>Object.fromEntries(header.split(',').map((key,i)=>[key,line.split(',')[i]])))
  }
  const seed=records('01_业务数据/assignments.csv'),cases=records('03_异常与边界/assignment_cases.csv')
  assert.equal(seed.length,48);assert.equal(cases.length,3)
  const tests=[]
  async function call(name,path,status,user='team',input,key=uuid()){
    const trace=uuid(),headers={'Content-Type':'application/json','X-Trace-Id':trace,'X-Role':'TEAM_LEADER'}
    if(user)headers.Authorization='Bearer '+tokens.get(user)
    if(input&&key)headers['Idempotency-Key']=key
    const r=await fetch(api+'/api/v1/assignments'+path,{headers,method:input?'POST':'GET',body:JSON.stringify(input)})
    const text=await r.text()
    assert.ok([status].flat().includes(r.status),name+' '+r.status+' '+text.slice(0,300))
    const data=JSON.parse(text)
    assert.equal(trace,r.headers.get('x-trace-id'))
    if(r.status>=400)assert.equal(trace,data.traceId)
    tests.push({name,user,input,path,status:r.status,trace,result:data.items?.length>5?{total:data.total}:data})
    return data
  }
  await call('AC01','',401,null)
  const initial=await call('seed','?page_size=100',200,'audit')
  assert.equal(initial.total,48)
  for(const row of seed){
    const found=initial.items.find(i=>i.assignment_id===row.assignment_id)
    for(const [k,v] of Object.entries(row))assert.equal(found[k],v,k)
  }
  assert.equal((await call('self','',200,'self')).total,1)
  await call('cross team','?employee_id=SIM-E0001',403,'otherTeam')
  await call('other employee','/timeline?employee_id=SIM-E0002',403,'self')
  await call('history denied','/AS-0001/reviews',403,'otherLeader')
  assert.equal((await call('date intersection','?employee_id=SIM-E0003&start_on=2025-05-09&end_on=2025-05-09&destination_base_id=BASE-02',200)).total,1)
  assert.equal((await call('next day','?employee_id=SIM-E0003&start_on=2025-05-10',200)).total,0)
  const row={employee_id:'SIM-E0003',home_base_id:'BASE-01',destination_base_id:'BASE-02',position_code:'CREW'}
  let valid
  for(const c of cases){
    const existing=seed.find(r=>r.employee_id===row.employee_id)
    assert.equal(existing.start_at,c.existing_start_at);assert.equal(existing.end_at,c.existing_end_at)
    const data={...row,assignment_id:c.case_id,start_at:c.new_start_at,end_at:c.new_end_at}
    const response=await call(c.case_id,'',{VALID:201,OVERLAP:409,INVALID_RANGE:422}[c.expected_status],'team',data)
    if(c.expected_status==='VALID')valid=response
    else assert.equal(response.code,c.expected_status)
    if(response.code==='OVERLAP')assert.equal(response.details[0].assignment_id,'AS-0003')
  }
  const input={...row,employee_id:'SIM-E0001',start_at:'2025-05-11T00:00:00+08:00',end_at:'2025-05-15T23:59:59+08:00'}
  const before=query('CHECKSUM TABLE employees,scope_guard,attendance')
  await call('same base','',422,'team',{...input,destination_base_id:'BASE-01'})
  await call('wrong home','',422,'team',{...input,home_base_id:'BASE-03'})
  await call('not a base','',422,'team',{...input,destination_base_id:'TEAM-02-01'})
  await call('invalid date','',422,'team',{...input,start_at:'2025-02-30'})
  await call('bad position','',422,'team',{...input,position_code:'BAD'})
  await call('missing key','',422,'team',input,null)
  await call('readonly','',403,'self',input)
  await call('out of scope','',403,'otherTeam',input)
  const key=uuid(),one=await call('draft','',201,'team',input,key)
  assert.equal(one.status,'DRAFT')
  await call('changed payload','',409,'team',{...input,position_code:'CABIN'},key)
  const two=await call('second draft','',201,'team',{...input,destination_base_id:'BASE-03'})
  const submit=e=>'/'+e.assignment_id+'/submit',review=e=>'/'+e.assignment_id+'/review'
  const state={expected_version:0},approve={decision:'APPROVE',expected_version:1,comment:'核对通过'}
  for(const e of [one,two])assert.equal((await call('submit',submit(e),200,'team',state)).status,'SUBMITTED')
  await call('same person',review(one),403,'sameSubject',approve)
  await call('wrong team review',review(one),403,'otherLeader',approve)
  await call('admin cannot approve',review(one),403,'admin',approve)
  await call('stale version',review(one),409,'leader',{...approve,expected_version:0})
  const outcomes=await Promise.all([one,two].map(e=>call('race '+e.assignment_id,review(e),[200,409],'leader',approve)))
  assert.equal(outcomes.filter(x=>x.status==='APPROVED').length,1)
  assert.equal(outcomes.filter(x=>x.code==='OVERLAP').length,1)
  const win=outcomes.find(x=>x.status==='APPROVED').resource_id,lose=[one,two].find(e=>e.assignment_id!==win)
  assert.equal(query("SELECT COUNT(*) FROM assignments WHERE employee_id='SIM-E0001' AND source_kind='ONLINE' AND status='APPROVED'"),'1')
  const qs=new URLSearchParams({employee_id:input.employee_id,start_at:input.end_at,end_at:input.end_at})
  assert.equal((await call('conflicts','/conflicts?'+qs,200)).items[0].assignment_id,win)
  assert.equal((await call('reject',review(lose),200,'leader',{...approve,decision:'REJECT',comment:'时间重叠'})).status,'REJECTED')
  const timeline=await call('timeline','/timeline?employee_id=SIM-E0001',200,'self')
  assert.equal(timeline.items[0].assignment_id,'AS-0001')
  const task='ASSIGNMENT-CHECK',trace=uuid(),headers={'X-Service-Name':'performance',Authorization:'Bearer '+performanceToken,
    'X-Trace-Id':trace,'Content-Type':'application/json','Idempotency-Key':task+'-personnel'}
  grants.set(task,{authorized:true,operator_id:'op',period_id:'2025-05',base_ids:['BASE-01']})
  const url=api+'/internal/v1/personnel-snapshots'
  const res=await fetch(url,{method:'POST',headers,body:JSON.stringify({task_id:task,operator_id:'op',period_id:'2025-05',
    scope_type:'BASE',scope_id:'BASE-01',rule_set_version:'CABIN-1.1'})})
  assert.equal(res.status,201)
  const meta=await res.json()
  const page=await (await fetch(url+'/'+meta.snapshot_id+'?page_size=100',{headers})).json()
  const person=page.items.find(x=>x.employee_id===input.employee_id)
  assert.equal(person.base_id,'BASE-01');assert.equal(page.total,60)
  const after=query('CHECKSUM TABLE employees,scope_guard,attendance')
  assert.equal(before,after)
  await call('cannot cancel approved','/'+win+'/cancel',403,'team',{expected_version:2})
  const cancelled=await call('cancel approved','/'+win+'/cancel',200,'leader',{expected_version:2,comment:'计划变更'})
  assert.equal(cancelled.status,'CANCELLED')
  assert.equal((await call('released','/conflicts?'+qs,200)).items.length,0)
  const reviews=await call('history','/'+win+'/reviews',200,'audit')
  assert.deepEqual(reviews.items.map(x=>x.action),['SUBMIT','APPROVE','CANCEL'])
  assert.equal(query("SELECT COUNT(*) FROM audit_log WHERE resource_id='"+win+"'"),'4')
  await call('cancel draft','/'+valid.assignment_id+'/cancel',200,'team',state)
  await call('terminal',submit(valid),409,'team',{expected_version:1})
  const instant={...input,employee_id:'SIM-E0004',end_at:input.start_at}
  const single=await call('instant interval','',201,'team',instant)
  await call('submit instant',submit(single),200,'team',state)
  const race=await Promise.all(['APPROVE','REJECT'].map(decision=>call('same row '+decision,review(single),
    [200,409],'leader',{...approve,decision})))
  assert.equal(race.filter(r=>r.code==='VERSION_CONFLICT').length,1)
  assert.equal(query("SELECT COUNT(*) FROM assignment_reviews WHERE assignment_id='"+single.assignment_id+"'"),'2')
  const stopped=await call('before deactivation','',201,'team',{...input,employee_id:'SIM-E0005'})
  await call('submit before deactivation',submit(stopped),200,'team',state)
  query("UPDATE employees SET status='INACTIVE' WHERE employee_id='SIM-E0005'")
  assert.equal((await call('inactive approval',review(stopped),422,'leader',approve)).code,'INACTIVE_EMPLOYEE')
  await call('inactive draft','',422,'team',{...input,employee_id:'SIM-E0005'})
  await call('withdraw pending','/'+stopped.assignment_id+'/cancel',200,'team',{expected_version:1,comment:'员工停用'})
  await restart()
  assert.deepEqual(await call('replay','',201,'team',input,key),one)
  writeFileSync(join(target,'fr03-evidence.json'),JSON.stringify({time:new Date(),
    jarSha256:createHash('sha256').update(readFileSync(jar)).digest('hex'),matched:seed.length,cases,
    performance:{trace,meta,person,before,after},tests},null,2))
  console.log('PASS FR03',tests.length,'HTTP checks, 48 seed rows, 3 cases, concurrent approval, home snapshot')
}
