import assert from 'node:assert/strict'
import {readFileSync,writeFileSync,existsSync} from 'node:fs'
import {randomUUID as uuid,createHash} from 'node:crypto'
import {join} from 'node:path'
import {cpus,platform,release} from 'node:os'

const header='attendance_id,employee_id,period_id,duty_days,absence_days,flight_minutes,flight_count'
const csv=(...lines)=>[header,...lines].join('\r\n')+'\r\n'
const sha=x=>createHash('sha256').update(x).digest('hex')
export async function verify({api,tokens,target,jar,query,restart}){
  const tests=[],metrics={}
  const root=api+'/api/v1/'
  async function check(name,path,status,user='admin',file,mode,key=uuid(),filename='test.csv'){
    const headers={'X-Role':'SYSTEM_ADMIN'}
    if(user)headers.Authorization='Bearer '+tokens.get(user)
    let body
    if(file!==undefined){
      body=new FormData()
      body.set('mode',mode)
      body.set('file',new Blob([file]),filename)
      headers['Idempotency-Key']=key
    }
    const t=performance.now()
    const res=await fetch(root+path,{method:body?'POST':'GET',headers,body})
    const data=await res.json()
    const ms=Math.round(performance.now()-t)
    const trace=res.headers.get('x-trace-id')
    console.log(name,res.status,data.code||data.status||data.total||'',ms)
    assert.equal(res.status,status,JSON.stringify(data).slice(0,500))
    assert.ok(trace)
    if(status>=400){assert.equal(data.traceId,trace);assert.ok(data.details)}
    tests.push({name,user,path,mode,status,trace,ms,hash:file?sha(file):undefined,
      input:typeof file==='string'&&file.length<800?file:undefined,
      result:data.items?{total:data.total,sample:data.items[0]}:
        data.preview?{batch:data.batch_id,status:data.status,total:data.total_rows}:data})
    return data
  }
  const upload=(name,file,mode,status=201,user='admin',key=uuid(),filename)=>
      check(name,'imports/attendance',status,user,file,mode,key,filename)
  const list='attendance?period_id=2025-03'
  const coverage='attendance/completeness?period_id=2025-03'
  const state=()=>query('CHECKSUM TABLE attendance,attendance_revision,scope_guard')
  const original=state()
  await check('anonymous',list,401,null)
  const all=await check('seed','attendance',200)
  assert.equal(all.total,2880)
  const march=await check('March',list,200)
  assert.equal(march.total,240)
  assert.equal(march.items.length,20)
  const second=await check('second page',list+'&page=2',200)
  assert.ok(second.items[0].employee_id>march.items.at(-1).employee_id)
  await check('invalid month','attendance?period_id=2025-13',422)
  await check('limit','attendance?page_size=101',422)
  assert.equal((await check('self',list,200,'self')).total,1)
  assert.ok((await check('team',list,200,'team')).items.every(x=>x.team_id==='TEAM-01-01'))
  await check('cross-team',list+'&team_id=TEAM-02-01',403,'team')
  await check('other',list+'&employee_id=SIM-E0002',403,'self')
  await check('history access','attendance/AT-01-0002/revisions',403,'self')
  assert.ok((await check('history','attendance/AT-01-0001/revisions',200,'self')).items[0].active)
  assert.equal((await check('complete',coverage,200)).period_days,28)
  await check('invalid coverage',coverage+'&base_id=BASE-01&team_id=TEAM-02-01',422)
  await check('coverage access',coverage+'&base_id=BASE-02',403,'team')
  const file=process.env.ATTENDANCE_CSV||join(target,'../../../../02_数据包/01_业务数据/attendance.csv')
  const seed=existsSync(file)?readFileSync(file):null
  if(seed){
    const expected=new Map(seed.toString('utf8').trim().split(/\r?\n/).slice(1).map(line=>{
      const [id,employee,period,...work]=line.split(',')
      return [employee+'/'+period,[id,...work.map(Number)]]
    }))
    assert.equal(expected.size,2880)
    for(let page=1;page<=29;page++){
      const r=await fetch(root+'attendance?page_size=100&page='+page,{headers:{Authorization:'Bearer '+tokens.get('admin')}})
      for(const record of (await r.json()).items){
        const k=record.employee_id+'/'+record.period_id
        assert.deepEqual([record.attendance_id,record.duty_days,record.absence_days,record.flight_minutes,record.flight_count],expected.get(k))
        assert.equal(record.full_attendance,record.duty_days>0&&record.absence_days===0)
        expected.delete(k)
      }
    }
    assert.equal(expected.size,0)
    metrics.matchedByEmployeePeriod=2880
    assert.equal(sha(seed),query("SELECT file_hash FROM import_batch WHERE resource_type='attendance'"))
    assert.equal((await upload('seed preview',seed,'PREVIEW')).total_rows,2880)
    assert.equal((await upload('seed replay',seed,'COMMIT')).batch_id,'SEED-CABIN-1.1-attendance')
  }
  const durations=[]
  for(let i=0;i<3;i++)await Promise.all(Array.from({length:50},async()=>{
    const t=performance.now()
    const r=await fetch(root+list,{headers:{Authorization:'Bearer '+tokens.get('admin')}})
    assert.equal(r.status,200)
    assert.equal((await r.json()).total,240)
    durations.push(Math.ceil(performance.now()-t))
  }))
  metrics.queries={concurrency:50,samples:durations.length,p95_ms:durations.sort((a,b)=>a-b)[142],failed:0}
  assert.equal(original,state())
  query("INSERT INTO employees(employee_id,display_name,base_id,team_id,qualification,hire_date,status) VALUES ('NEW1','test','BASE-01','TEAM-01-01','CREW','2025-03-01','ACTIVE'),('OFF','test','BASE-01','TEAM-01-01','CREW','2025-01-01','INACTIVE')")
  const missing=await check('missing',coverage,422,'team')
  assert.equal(missing.code,'MISSING_ATTENDANCE')
  assert.deepEqual(missing.details.map(x=>x.employee_id),['NEW1'])
  const row='NEW-AT,NEW1,2025-03,0,0,0,0',valid='\uFEFF'+csv(row)
  await upload('employee denied',valid,'PREVIEW',403,'self')
  await upload('audit denied',valid,'COMMIT',403,'audit')
  await upload('other team file',csv('TEST,SIM-E0240,2025-03,0,0,0,0'),'PREVIEW',403,'team')
  await upload('bad extension',valid,'PREVIEW',422,'admin',uuid(),'file.xlsx')
  await upload('invalid header','employee_id\nNEW1','PREVIEW',422)
  await upload('encoding',Buffer.from([255,255]),'PREVIEW',422)
  await upload('preview required',valid,'COMMIT',409)
  const invalid=csv(row,'A,NEW1,2025-03,28,1,1,0','B,NEW1,2025-03,-1,-1,-5,-4',
     'C,UNKNOWN,2025-03,1,0,1,0','D,OFF,2025-03,1,0,1,0','E,NEW1,2025-02,1,0,1,0',
     'F,NEW1,2025-03,,0,0,0','G,NEW1,2025-03,1,0,0,0','H,NEW1,2025-13,1,0,0,0')
  const bad=await upload('atomic rejection',invalid,'COMMIT',422)
  assert.equal((await upload('same invalid file',invalid,'COMMIT',422)).batch_id,bad.batch_id)
  for(const [line,code] of [[3,'DAYS_EXCEEDED'],[4,'INVALID_INTEGER'],[5,'UNKNOWN_EMPLOYEE'],
    [6,'INACTIVE_EMPLOYEE'],[7,'BEFORE_HIRE'],[8,'INVALID_INTEGER'],[9,'DUPLICATE_ATTENDANCE'],[10,'UNKNOWN_PERIOD']])
    assert.ok(bad.details.some(x=>x.row_number===line&&x.code===code))
  assert.equal(+query("SELECT COUNT(*) FROM import_error WHERE batch_id='"+bad.batch_id+"'"),bad.details.length)
  const preview=await upload('team preview',valid,'PREVIEW',201,'team')
  assert.equal(preview.preview[0].employee_id,'NEW1')
  query("UPDATE employees SET status='INACTIVE' WHERE employee_id='NEW1'")
  const changed=await upload('recheck after preview',valid,'COMMIT',422,'team')
  assert.equal(changed.details[0].code,'INACTIVE_EMPLOYEE')
  query("UPDATE employees SET status='ACTIVE' WHERE employee_id='NEW1'")
  assert.equal(original,state())
  const guard=" WHERE base_id='BASE-01' AND period_id='2025-03'"
  query("UPDATE scope_guard SET command_id='a',guard_token='t',guard_owner='u',acquired_at=NOW()"+guard)
  await upload('publication guard',valid,'COMMIT',409,'team')
  query("UPDATE scope_guard SET command_id=NULL,guard_token=NULL,guard_owner=NULL,acquired_at=NULL"+guard)
  const unchanged=state()
  assert.equal(original,unchanged)
  const before=+query('SELECT source_version FROM scope_guard'+guard)
  const key=uuid()
  const [a,b]=await Promise.all([upload('team commit',valid,'COMMIT',201,'team',key),
     upload('same file other key',valid,'COMMIT',201,'team')])
  assert.equal(a.batch_id,b.batch_id)
  assert.equal(+query('SELECT source_version FROM scope_guard'+guard),before+1)
  await upload('idempotency conflict',csv(row+'1'),'COMMIT',409,'team',key)
  await upload('existing business key',csv(row.replace('NEW-AT','NEW-B')),'PREVIEW',422)
  const zero=(await check('zero duty',list+'&employee_id=NEW1',200)).items[0]
  assert.equal(zero.eligible,false);assert.equal(zero.full_attendance,false)
  assert.equal((await check('complete after repair',coverage,200)).ready,true)
  await restart()
  assert.equal((await upload('restart replay',valid,'COMMIT',201,'team',key)).batch_id,a.batch_id)
  query("INSERT INTO attendance_revision(revision_id,attendance_id,revision_no,previous_revision_id,duty_days,absence_days,flight_minutes,flight_count,status) VALUES ('R2','NEW-AT',2,'"+zero.attendance_revision_id+"',28,0,100,3,'APPROVED'); UPDATE attendance SET active_revision_id='R2',version=1 WHERE attendance_id='NEW-AT'")
  const history=await check('revision fixture','attendance/NEW-AT/revisions',200)
  assert.equal(history.total,2);assert.ok(history.items[0].active&&!history.items[1].active)
  assert.ok((await check('full attendance',list+'&employee_id=NEW1',200)).items[0].full_attendance)
  query("INSERT INTO employees(employee_id,display_name,base_id,team_id,qualification,hire_date,status) WITH RECURSIVE n AS (SELECT 1 i UNION ALL SELECT i+1 FROM n WHERE i<834) SELECT CONCAT('LOAD',i),'load','BASE-01','TEAM-01-01','CREW','2024-01-01','ACTIVE' FROM n")
  const lines=Array.from({length:10000},(_,i)=>'BIG'+i+',LOAD'+(1+Math.floor(i/12))+',2025-'+String(1+i%12).padStart(2,'0')+',1,0,15,1')
  const large=csv(...lines)
  await upload('10001 rows',large+row,'PREVIEW',422)
  await upload('10k preview',large,'PREVIEW')
  metrics.preview_ms=tests.at(-1).ms
  await upload('10k commit',large,'COMMIT')
  metrics.commit_ms=tests.at(-1).ms
  assert.equal(+query("SELECT COUNT(*) FROM attendance WHERE employee_id LIKE 'LOAD%' AND active_revision_id IS NOT NULL"),10000)
  const environment={platform:platform()+release(),cpu:cpus()[0].model,node:process.version,mysql:query('SELECT VERSION()')}
  writeFileSync(join(target,'fr07-evidence.json'),JSON.stringify({time:new Date(),jarSha256:sha(readFileSync(jar)),environment,original,unchanged,metrics,tests},null,2))
  console.log('PASS',tests.length,metrics)
}
