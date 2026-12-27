import assert from 'node:assert/strict'
import {createHash,randomUUID as uuid} from 'node:crypto'
import {readFileSync,writeFileSync} from 'node:fs'
import {join} from 'node:path'

const sha=value=>createHash('sha256').update(value).digest('hex')
function canonical(value){
  if(Array.isArray(value))return value.map(canonical)
  if(value && typeof value==='object')
    return Object.fromEntries(Object.keys(value).sort().map(k=>[k,canonical(value[k])]))
  return value
}

export async function verify({api,tokens,target,jar,grants,callbacks,performanceToken,query,restart}){
  const tests=[]
  const bases=['BASE-01','BASE-02','BASE-03','BASE-04']
  const path='personnel-snapshots'
  const scope={period_id:'2025-03',scope_type:'BASE',scope_id:'BASE-01'}
  const body={...scope,operator_id:'performance-operator',rule_set_version:'CABIN-1.1',task_id:'TASK-01'}
  const grant={authorized:true,operator_id:body.operator_id,period_id:body.period_id,base_ids:['BASE-01']}
  const versions=q=>'input-versions?'+new URLSearchParams(q)
  const read=(meta,page=1,size=100)=>path+'/'+meta.snapshot_id+'?page='+page+'&page_size='+size
  async function call(name,url,status,input,options={}){
    const trace=uuid()
    const headers={'X-Trace-Id':trace,'X-Service-Name':options.peer??'performance',
      Authorization:'Bearer '+(options.token??performanceToken),'Content-Type':'application/json'}
    if(input && options.key!==null)headers['Idempotency-Key']=options.key??input.task_id+'-personnel'
    const started=performance.now()
    const res=await fetch(api+'/internal/v1/'+url,{headers,method:input?'POST':'GET',body:JSON.stringify(input)})
    const data=await res.json()
    const ms=Math.ceil(performance.now()-started)
    assert.equal(res.status,status,name+' '+res.status+' '+JSON.stringify(data).slice(0,280))
    assert.equal(res.headers.get('x-trace-id'),trace)
    if(status>=400){assert.equal(data.traceId,trace);assert.ok(data.code&&data.details)}
    const callback=callbacks.find(x=>x.trace===trace)
    if(status===201 || (status===200&&url.startsWith(path+'/')))assert.ok(callback)
    if(status===201)assert.equal(callback.task,input.task_id)
    tests.push({name,url,input,status,trace,ms,callback,result:data.items?
      {page:data.page,page_size:data.page_size,total:data.total,rows:data.items.length,first:data.items[0]}:data})
    return data
  }
  const refs='employee-references'
  await call('wrong token',refs,401,undefined,{token:uuid()})
  await call('user denied',refs,401,undefined,{token:tokens.get('admin')})
  await call('wrong peer',refs,403,undefined,{peer:'event'})
  const roster=(await call('references',refs,200)).items
  assert.equal(roster.length,240)
  await call('missing key',path,422,body,{key:null})
  await call('no lease',path,403,body)
  grants.set(body.task_id,'offline')
  await call('dependency unavailable',path,503,body)
  grants.set(body.task_id,grant)
  await call('wrong operator',path,403,{...body,operator_id:'other'})
  await call('wrong period',path,403,{...body,period_id:'2025-02'})
  await call('wrong base',path,403,{...body,scope_id:'BASE-02'})
  await call('partial ALL',path,403,{...body,scope_type:'ALL',scope_id:'CO-SIM'})
  await call('team denied',path,422,{...body,scope_type:'TEAM',scope_id:'TEAM-01-01'})
  await call('invalid month',path,422,{...body,period_id:'2025-13'})
  assert.equal(query('SELECT COUNT(*) FROM source_snapshot'),'0')
  const original=await call('initial version',versions(scope),200)
  const results=await Promise.all(Array.from({length:5},(_,i)=>call('concurrent '+i,path,201,body,
    i===4?{key:uuid()}:{})))
  const meta=results[0]
  assert.equal(meta.count,60)
  assert.equal(original.source_version,meta.source_version)
  results.forEach(m=>assert.deepEqual(m,meta))
  assert.equal(query('SELECT COUNT(*) FROM source_snapshot'),'1')
  assert.equal(query("SELECT COUNT(*) FROM audit_log WHERE action='CREATE_SNAPSHOT'"),'1')
  await call('changed task parameters',path,409,{...body,scope_id:'BASE-02'},{key:uuid()})
  const other={...body,task_id:'other'}
  grants.set('other',grant)
  await call('changed key payload',path,409,other,{key:body.task_id+'-personnel'})
  const baseRows=(await call('base page',read(meta),200)).items
  assert.equal(baseRows.length,60)
  assert.ok(baseRows.every(r=>r.base_id==='BASE-01'&&r.attendance.attendance_revision_id))
  assert.equal(sha(JSON.stringify(canonical(baseRows))),meta.hash)
  await call('invalid page',read(meta,0),422)
  await call('invalid size',read(meta,1,101),422)
  await call('unknown snapshot',path+'/missing',404)
  grants.set(body.task_id,{...grant,base_ids:['BASE-02']})
  await call('page reauthorization',read(meta),403)
  grants.delete(body.task_id)
  await call('expired task',read(meta),403)
  grants.set(body.task_id,grant)
  for(let i=1;i<=12;i++){
    const period_id='2025-'+String(i).padStart(2,'0'),task_id=uuid()
    const all={...body,task_id,period_id,scope_type:'ALL',scope_id:'CO-SIM'}
    grants.set(task_id,{...grant,period_id,base_ids:bases})
    const result=await call('ALL '+period_id,path,201,all)
    assert.equal(result.count,240)
    assert.deepEqual(Object.keys(result.watermarks).sort(),bases)
    const rows=[]
    for(let page=1;page<=3;page++){
      const data=await call(period_id+' page '+page,read(result,page),200)
      assert.equal(data.items.length,page===3?40:100)
      assert.equal(data.page_size,100);assert.equal(data.total,240);assert.equal(data.page,page)
      rows.push(...data.items)
    }
    assert.deepEqual(rows.map(({attendance,...ref})=>ref),roster)
    assert.ok(rows.every(r=>r.attendance.employee_id===r.employee_id&&r.attendance.period_id===period_id))
    assert.equal(sha(JSON.stringify(canonical(rows))),result.hash)
  }
  console.log('PASS 12 months / 36 pages / 2880 records')
  await restart()
  assert.deepEqual(await call('restart replay',path,201,body),meta)
  const auth={Authorization:'Bearer '+tokens.get('admin'),'Content-Type':'application/json'}
  const e=(await (await fetch(api+'/api/v1/employees?employee_id=SIM-E0001',{headers:auth})).json()).items[0]
  const {version,...edit}=e
  const res=await fetch(api+'/api/v1/employees/'+edit.employee_id,{method:'PUT',headers:{...auth,'Idempotency-Key':uuid()},
      body:JSON.stringify({...edit,qualification:'CREW',expected_version:version})})
  assert.equal(res.status,200,await res.text())
  const changed=await call('changed version',versions(scope),200)
  assert.notEqual(changed.source_version,meta.source_version)
  // 模拟后续更正审批的有效修订切换，仅在临时库使用。
  query("START TRANSACTION; INSERT INTO attendance_revision(revision_id,attendance_id,revision_no,previous_revision_id,duty_days,absence_days,flight_minutes,flight_count,status) SELECT 'T-R2',attendance_id,2,active_revision_id,0,0,0,0,'APPROVED' FROM attendance WHERE attendance_id='AT-03-0001'; UPDATE attendance SET active_revision_id='T-R2',version=version+1 WHERE attendance_id='AT-03-0001'; UPDATE scope_guard SET source_version=source_version+1 WHERE base_id='BASE-01' AND period_id='2025-03'; COMMIT")
  assert.deepEqual((await call('frozen page',read(meta),200)).items,baseRows)
  const fresh=await call('new task',path,201,other)
  assert.notEqual(fresh.hash,meta.hash)
  assert.notEqual(fresh.source_version,changed.source_version)
  const first=(await call('revised page',read(fresh),200)).items[0]
  assert.equal(first.qualification,'CREW');assert.equal(first.attendance.duty_days,0)
  assert.equal(first.attendance.attendance_revision_id,'T-R2')
  query("UPDATE attendance SET active_revision_id=NULL WHERE attendance_id='AT-03-0001'")
  grants.set('missing',grant)
  const missing=await call('missing attendance',path,422,{...body,task_id:'missing'})
  assert.equal(missing.code,'MISSING_ATTENDANCE');assert.equal(missing.details[0].employee_id,'SIM-E0001')
  assert.equal(query("SELECT COUNT(*) FROM source_snapshot WHERE task_id='missing'"),'0')
  assert.equal(query("SELECT COUNT(*) FROM idempotency_record WHERE idempotency_key='missing'"),'0')
  async function add(resource,input){
    const r=await fetch(api+'/api/v1/'+resource,{method:'POST',headers:{...auth,'Idempotency-Key':uuid()},
        body:JSON.stringify(input)})
    assert.equal(r.status,201,await r.text())
  }
  await add('organizations',{org_id:'BASE-05',parent_id:'CO-SIM',org_name:'test base',org_type:'BASE'})
  await add('organizations',{org_id:'T5',parent_id:'BASE-05',org_name:'test team',org_type:'TEAM'})
  await add('employees',{...edit,employee_id:'NEW5',team_id:'T5',base_id:'BASE-05',hire_date:'2025-06-26'})
  assert.equal(query("SELECT COUNT(*) FROM scope_guard WHERE base_id='BASE-05' AND source_version=1"),'12')
  assert.equal((await call('undated references',refs,200)).items.length,241)
  assert.equal((await call('before hire',refs+'?period_id=2025-06',200)).items.length,240)
  assert.equal((await call('after hire',refs+'?period_id=2025-07',200)).items.length,241)
  const july=await call('new base version',versions({...scope,period_id:'2025-07',scope_id:'BASE-05'}),200)
  assert.equal(july.watermarks['BASE-05'],1)
  const newGrant={...grant,period_id:'2025-07',base_ids:['BASE-05']}
  grants.set('new5',newGrant)
  const newMissing=await call('new base missing',path,422,{...body,scope_id:'BASE-05',task_id:'new5',period_id:'2025-07'})
  assert.equal(newMissing.details[0].employee_id,'NEW5')
  const counts=query('SELECT (SELECT COUNT(*) FROM source_snapshot),(SELECT COUNT(*) FROM snapshot_scope),(SELECT COUNT(*) FROM snapshot_item)')
  assert.equal(counts,'14\t50\t3000')
  const resultsFile={time:new Date(),jarSha256:sha(readFileSync(jar)),counts,tests}
  writeFileSync(join(target,'snapshot-evidence.json'),JSON.stringify(resultsFile,null,2))
  console.log('PASS',tests.length,'HTTP checks, snapshot/scope/item rows',counts)
}
