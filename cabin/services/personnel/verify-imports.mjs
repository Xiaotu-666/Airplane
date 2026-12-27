import assert from 'node:assert/strict'
import {createHash,randomUUID as uuid} from 'node:crypto'
import {readFileSync,writeFileSync} from 'node:fs'
import {join} from 'node:path'
import {cpus} from 'node:os'

const sha=x=>createHash('sha256').update(x).digest('hex')
const employees='employee_id,display_name,base_id,team_id,qualification,hire_date,status'
const assignments='assignment_id,employee_id,home_base_id,destination_base_id,position_code,start_at,end_at,status'
const staff=(...rows)=>[employees,...rows].join('\r\n')+'\r\n'
const trips=(...rows)=>[assignments,...rows].join('\n')+'\n'
const emp=id=>id+',测试员工,BASE-01,TEAM-01-01,CREW,2024-01-01,ACTIVE'
const trip=(id,person)=>id+','+person+',BASE-01,BASE-02,CREW,2025-05-05T00:00:00+08:00,2025-05-09T23:59:59+08:00,DRAFT'
export async function verify({api,target,jar,tokens,query,restart}){
  const pack=process.env.CABIN_DATA_DIR||join(target,'../../../../02_数据包')
  const manifest=JSON.parse(readFileSync(join(pack,'manifest.json'),'utf8').replace(/^\uFEFF/,''))
  const tests=[],metrics={}
  const check=()=>query('CHECKSUM TABLE employees,assignments,assignment_reviews,scope_guard')
  async function upload(name,resource,file,mode='PREVIEW',status=201,user='team',key=uuid(),filename='test.csv'){
    assert.ok(file!==undefined&&file!=='PREVIEW'&&file!=='COMMIT','CSV required: '+name)
    const headers={'X-Role':'SYSTEM_ADMIN','X-Trace-Id':uuid()}
    if(user)headers.Authorization='Bearer '+tokens.get(user)
    if(key)headers['Idempotency-Key']=key
    const body=new FormData()
    body.set('file',new Blob([file]),filename);body.set('mode',mode)
    const start=performance.now()
    const res=await fetch(api+'/api/v1/imports/'+resource,{method:'POST',headers,body})
    const raw=await res.text(),ms=Math.round(performance.now()-start)
    assert.equal(res.status,status,name+' '+res.status+' '+raw.slice(0,300))
    const data=JSON.parse(raw),trace=res.headers.get('x-trace-id')
    assert.equal(trace,headers['X-Trace-Id'])
    if(status>=400){assert.equal(data.traceId,trace);assert.ok(data.code&&data.details)}
    if(data.status==='REJECTED')assert.ok(data.batch_id&&data.details.length)
    tests.push({name,resource,user,mode,status,trace,ms,sha256:sha(file),
      sample:typeof file==='string'&&file.length<1200?file:undefined,
      result:{...data,preview:data.preview?.slice(0,1),errors:undefined}})
    return data
  }
  const before=check()
  for(const type of ['employees','assignments']){
    const file=readFileSync(join(pack,'01_业务数据',type+'.csv'))
    assert.equal(sha(file),manifest.csv_files.find(x=>x.path.endsWith('/'+type+'.csv')).sha256)
    assert.equal(+query('SELECT COUNT(*) FROM '+type),manifest.counts[type])
    const p=await upload('seed preview '+type,type,file,'PREVIEW',201,'admin')
    assert.equal(p.existing,true);assert.equal(p.total_rows,manifest.counts[type])
    const b=await upload('seed replay '+type,type,file,'COMMIT',201,'admin')
    assert.equal(b.batch_id,'SEED-CABIN-1.1-'+type)
  }
  const valid='\uFEFF'+staff(emp('F4-A').replace('测试员工','"测试,员工""甲"""'),emp('F4-B'))
  const people=(name,file,...args)=>upload(name,'employees',file,...args)
  const moves=(name,file,...args)=>upload(name,'assignments',file,...args)
  await people('anonymous',valid,'PREVIEW',401,null)
  await people('readonly',valid,'PREVIEW',403,'self')
  await people('leader denied',valid,'PREVIEW',403,'leader')
  await people('other team',valid,'COMMIT',403,'otherTeam')
  await people('missing key',valid,'PREVIEW',422,'team',null)
  await people('bad extension',valid,'PREVIEW',422,'team',uuid(),'bad.xlsx')
  await people('encoding',Buffer.from([255,0,255]),'PREVIEW',422)
  await people('header','wrong\n','PREVIEW',422)
  await people('empty',staff(),'PREVIEW',422)
  await people('unclosed quote',staff('F4-A,"invalid'),'PREVIEW',422)
  const invalid=staff(emp('F4-A'),emp('F4-A'),emp('SIM-E0001'),emp('F4-X').replace('BASE-01','BASE-02'),
    emp('F4-Y').replace('2024-01-01','2025-02-29').replace('CREW','BAD').replace('ACTIVE','NA'))
  const bad=await people('atomic employee',invalid,'COMMIT',422)
  for(const [n,code] of [[3,'DUPLICATE_EMPLOYEE'],[4,'DUPLICATE_EMPLOYEE'],[5,'TEAM_BASE_MISMATCH'],
    [6,'INVALID_DATE'],[6,'INVALID_QUALIFICATION'],[6,'INVALID_STATUS']])
    assert.ok(bad.details.some(x=>x.row_number===n&&x.code===code))
  assert.equal((await people('repeat bad',invalid,'COMMIT',422)).batch_id,bad.batch_id)
  assert.equal(+query("SELECT COUNT(*) FROM import_error WHERE batch_id='"+bad.batch_id+"'"),bad.details.length)
  await people('missing preview',valid,'COMMIT',409)
  const k=uuid(),preview=await people('employee preview',valid,'PREVIEW',201,'team',k)
  assert.equal(preview.preview[0].values.display_name,'测试,员工"甲"')
  await people('distinct keys',valid,'COMMIT',409,'team',k)
  await people('different operator',valid,'COMMIT',409,'admin')
  const where=" WHERE base_id='BASE-01' AND period_id='2025-03'"
  query("UPDATE scope_guard SET command_id='test',guard_token='1',guard_owner='op',acquired_at=NOW()"+where)
  await people('guarded employee',valid,'COMMIT',409)
  query("UPDATE scope_guard SET command_id=NULL,guard_token=NULL,guard_owner=NULL,acquired_at=NULL"+where)
  const unchanged=check()
  assert.equal(before,unchanged)
  const source=+query('SELECT source_version FROM scope_guard'+where),key=uuid()
  const [x,y]=await Promise.all([people('employee import',valid,'COMMIT',201,'team',key),people('parallel replay',valid,'COMMIT')])
  assert.equal(x.batch_id,y.batch_id)
  assert.equal(+query('SELECT source_version FROM scope_guard'+where),source+1)
  assert.equal(query("SELECT display_name FROM employees WHERE employee_id='F4-A'"),'测试,员工"甲"')
  await people('key conflict',staff(emp('F4-C')),'COMMIT',409,'team',key)
  await people('no overwrite',staff(emp('F4-A')),'PREVIEW',422)
  const draft=trips(trip('D-1','F4-A'))
  const invalidTrips=trips(trip('D-1','F4-A'),trip('D-2','F4-A').replace('05-05T00:00:00','05-09T23:59:59'),
    trip('D-3','F4-B').replace('DRAFT','APPROVED'),trip('D-4','SIM-E0003'),
    trip('D-5','F4-B').replace('05-05','05-15'),trip('D-6','F4-A').replace('BASE-02','BASE-01'))
  const snapshot=check()
  const badTrip=await moves('atomic assignments',invalidTrips,'COMMIT',422)
  for(const [line,code] of [[3,'OVERLAP'],[4,'INVALID_STATUS'],[5,'OVERLAP'],[6,'INVALID_RANGE'],[7,'INVALID_DESTINATION']])
    assert.ok(badTrip.details.some(x=>x.row_number===line&&x.code===code))
  await moves('outside team',draft,'PREVIEW',403,'otherTeam')
  await moves('admin cannot originate',draft,'PREVIEW',403,'admin')
  await moves('draft preview',draft)
  assert.equal(check(),snapshot)
  query("UPDATE employees SET status='INACTIVE' WHERE employee_id='F4-A'")
  const changed=await moves('revalidate',draft,'COMMIT',422)
  assert.equal(changed.details[0].code,'INACTIVE_EMPLOYEE')
  query("UPDATE employees SET status='ACTIVE' WHERE employee_id='F4-A'")
  const [a,b]=await Promise.all([moves('import draft',draft,'COMMIT'),moves('duplicate draft',draft,'COMMIT')])
  assert.equal(a.batch_id,b.batch_id)
  assert.equal(query("SELECT CONCAT(status,'/',submitter_id,'/',source_kind) FROM assignments WHERE assignment_id='D-1'"),'DRAFT/team/ONLINE')
  await moves('same slot different id',trips(trip('D-NEW','F4-A')),'PREVIEW',422)
  for(const [op,user,body] of [['submit','team',{expected_version:0}],['review','leader',{expected_version:1,decision:'APPROVE',comment:'已核对'}]]){
    const headers={Authorization:'Bearer '+tokens.get(user),'Idempotency-Key':uuid(),'Content-Type':'application/json'}
    const r=await fetch(api+'/api/v1/assignments/D-1/'+op,{method:'POST',body:JSON.stringify(body),headers})
    assert.equal(r.status,200)
    assert.equal((await r.json()).status,op==='submit'?'SUBMITTED':'APPROVED')
  }
  assert.equal(+query("SELECT COUNT(*) FROM assignment_reviews WHERE assignment_id='D-1'"),2)
  await restart()
  assert.equal((await people('restart',valid,'COMMIT',201,'team',key)).batch_id,x.batch_id)
  assert.equal((await moves('replay after approval',draft,'COMMIT')).batch_id,a.batch_id)
  assert.equal(query("SELECT status FROM assignments WHERE assignment_id='D-1'"),'APPROVED')
  const ids=Array.from({length:10000},(_,i)=>'L'+i)
  for(const [resource,file] of [['employees',staff(...ids.map(emp))],['assignments',trips(...ids.map(i=>trip('A'+i,i)))]]){
    const tooMany=await upload('limit '+resource,resource,file+'extra','PREVIEW',422)
    assert.equal(tooMany.details[0].code,'ROW_LIMIT')
    const p=await upload('10k preview '+resource,resource,file)
    assert.equal(p.preview.length,10)
    const preview_ms=tests.at(-1).ms
    const batch=await upload('10k commit '+resource,resource,file,'COMMIT')
    const commit_ms=tests.at(-1).ms
    assert.equal(batch.total_rows,10000)
    assert.equal(+query("SELECT COUNT(*) FROM "+resource+" WHERE employee_id LIKE 'L%'"),10000)
    assert.equal(+query("SELECT accepted_rows FROM import_batch WHERE batch_id='"+batch.batch_id+"'"),10000)
    metrics[resource]={preview_ms,commit_ms}
  }
  writeFileSync(join(target,'fr04-evidence.json'),JSON.stringify({time:new Date(),jarSha256:sha(readFileSync(jar)),
    environment:{cpu:cpus()[0].model,node:process.version,mysql:query('SELECT VERSION()')},before,unchanged,
    approved:'D-1',metrics,tests},null,2))
  console.log('PASS FR04',tests.length,'import requests, submit and review',metrics)
}
