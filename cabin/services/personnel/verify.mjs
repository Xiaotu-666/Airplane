// Node 22+, MySQL 8.4, Java 21. Only creates and writes a temporary instance.
import {spawn,execFileSync} from 'node:child_process'
import {once} from 'node:events'
import {mkdtempSync,writeFileSync,readFileSync,openSync,closeSync,rmSync,realpathSync,copyFileSync} from 'node:fs'
import {createServer} from 'node:http'
import {tmpdir} from 'node:os'
import {join,dirname,basename} from 'node:path'
import {fileURLToPath} from 'node:url'
import {setTimeout as sleep} from 'node:timers/promises'
import assert from 'node:assert/strict'
import {randomUUID as uuid,createHash} from 'node:crypto'

const root=dirname(fileURLToPath(import.meta.url)), target=join(root,'target')
const artifact=join(target,'personnel-service.jar')
const mysql=process.env.MYSQL_HOME||'D:/mysql', bin=name=>join(mysql,'bin',name)
const temp=realpathSync(tmpdir()), dir=mkdtempSync(join(temp,'personnel-check-'))
const jar=join(dir,'personnel-service.jar')
const log=join(dir,'application.log'), fd=openSync(log,'a')
const base=['--no-defaults','--basedir='+mysql,'--datadir='+join(dir,'data'),'--log-error='+join(dir,'mysql.log')]
const roles={
  dept:['DEPT_REVIEWER','ALL'],
  admin:['SYSTEM_ADMIN','ALL'], team:['TEAM_ASSISTANT','TEAM','TEAM-01-01'],
  leader:['TEAM_LEADER','TEAM','TEAM-01-01'], otherTeam:['TEAM_ASSISTANT','TEAM','TEAM-02-01'],
  otherLeader:['TEAM_LEADER','TEAM','TEAM-02-01'],
  self:['EMPLOYEE','SELF',null,'SIM-E0001'], audit:['AUDITOR','ALL']
}
const tokens=new Map(Object.keys(roles).map(k=>[k,uuid()]))
const assignments=process.argv.includes('--assignments')
if(assignments){
  roles.sameSubject=['TEAM_LEADER','TEAM','TEAM-01-01']
  tokens.set('sameSubject',uuid())
}
const corrections=process.argv.includes('--corrections')
const exporting=process.argv.includes('--exports')
const workflowToken=uuid(),workflow=new Map()
if(corrections){
  roles.sameSubject=roles.dept
  tokens.set('sameSubject',uuid())
}
const snapshots=process.argv.includes('--snapshots')||assignments||corrections||exporting
const performanceToken=uuid(),personnelToken=uuid(),grants=new Map(),callbacks=[]
const identity=createServer((req,res)=>{
  if(corrections && /^\/internal\/v1\/(appeals|publication-commands)\//.test(req.url)){
    if(req.headers.authorization!=='Bearer '+personnelToken||req.headers['x-service-name']!=='personnel'){
      res.writeHead(401);return res.end()
    }
    const result=workflow.get(req.url.split('/').pop())
    if(!result){res.writeHead(503);return res.end()}
    res.writeHead(200,{'content-type':'application/json'})
    return res.end(JSON.stringify(result))
  }
  if(snapshots && req.url.startsWith('/internal/v1/calculation-tasks/')){
    if(req.headers.authorization!=='Bearer '+personnelToken||req.headers['x-service-name']!=='personnel'){
      res.writeHead(401);return res.end()
    }
    const task=req.url.match(/^\/internal\/v1\/calculation-tasks\/([^/]+)\/authorization$/)?.[1]
    callbacks.push({task,trace:req.headers['x-trace-id']})
    const grant=grants.get(task)
    if(grant==='offline'){res.writeHead(503);return res.end()}
    res.writeHead(200,{'content-type':'application/json'})
    return res.end(JSON.stringify(grant||{authorized:false,base_ids:[]}))
  }
  const key=[...tokens.keys()].find(k=>req.headers.authorization==='Bearer '+tokens.get(k))
  if(!key){res.writeHead(401);return res.end()}
  const [role,scope,team_id,employee_id]=roles[key]
  res.writeHead(200,{'content-type':'application/json'})
  res.end(JSON.stringify({subject_id:key==='sameSubject'?'team':key,role,scope,team_id,employee_id}))
})
async function listen(s){s.listen(0,'127.0.0.1');await once(s,'listening');return s.address().port}
async function port(){let s=createServer(),p=await listen(s);s.close();return p}
const dbPort=await port(), apiPort=await port(), idPort=await listen(identity)
const api='http://127.0.0.1:'+apiPort
const pass=uuid(),migration=uuid(),admin=uuid()
let db,app
const sql=q=>execFileSync(bin('mysql'),['--no-defaults','--default-character-set=utf8mb4','--protocol=tcp','-h127.0.0.1','-P'+dbPort,'-uroot','-NBe',q],
  {windowsHide:true,encoding:'utf8',env:{...process.env,MYSQL_PWD:admin},stdio:['ignore','pipe','pipe']}).trim()
async function ready(proc,check){
  for(let i=0;i<180;i++){
    if(proc.exitCode!==null)break
    try{if(await check())return}catch{}
    await sleep(500)
  }
  throw Error('Startup failed: '+readFileSync(log,'utf8').slice(-2600))
}
async function stop(p){if(p&&p.exitCode===null&&p.signalCode===null){const done=once(p,'exit');p.kill();await done}}
const env={...process.env,SERVER_ADDRESS:'127.0.0.1',SERVER_PORT:String(apiPort),
  CABIN_TOKEN_PERFORMANCE:snapshots?performanceToken:'',CABIN_TOKEN_PERSONNEL:snapshots?personnelToken:'',
  PERFORMANCE_URL:'http://127.0.0.1:'+idPort,
  WORKFLOW_URL:'http://127.0.0.1:'+idPort,CABIN_TOKEN_WORKFLOW:(corrections||exporting)?workflowToken:'',
  GUARD_RECOVERY_MS:corrections?'3000':'60000',
  PERSONNEL_DB_URL:'jdbc:mysql://127.0.0.1:'+dbPort+'/personnel_db?connectionTimeZone=UTC&forceConnectionTimeZoneToSession=true',
  PERSONNEL_DB_USER:'personnel_app',PERSONNEL_DB_PASSWORD:pass,
  PERSONNEL_MIGRATION_USER:'personnel_migration',PERSONNEL_MIGRATION_PASSWORD:migration,
  PERSONNEL_IDENTITY_URL:'http://127.0.0.1:'+idPort+'/internal/v1/session'}
async function start(){
  app=spawn(join(process.env.JAVA_HOME,'bin','java'),['-jar',jar],{windowsHide:true,cwd:dir,env,stdio:['ignore',fd,fd]})
  await ready(app,async()=> (await fetch(api+'/actuator/health')).ok)
}
const evidence=[]
async function test(name,path,status,user='admin',body,key=uuid(),method=body?'POST':'GET'){
  const headers={'X-Role':'SYSTEM_ADMIN','X-Team-Id':'TEAM-02-01','Content-Type':'application/json'}
  if(user)headers.Authorization='Bearer '+(tokens.get(user)||'invalid')
  if(key)headers['Idempotency-Key']=key
  const r=await fetch(api+'/api/v1/'+path,{headers,method,body:JSON.stringify(body)})
  const data=await r.json(), trace=r.headers.get('x-trace-id')
  console.log(name,r.status,data.code||'',trace)
  assert.equal(r.status,status,JSON.stringify(data).slice(0,300))
  assert.ok(trace)
  if(status>=400){assert.equal(data.traceId,trace);assert.ok(data.code&&data.message&&data.details)}
  evidence.push({name,path,method,user,body,key,status,trace,response:data.items?{total:data.total,count:data.items.length}:data})
  return data
}
try{
  copyFileSync(artifact,jar)
  execFileSync(bin('mysqld'),[...base,'--initialize-insecure'],{windowsHide:true})
  const init=join(dir,'init.sql')
  writeFileSync(init,[
    "ALTER USER 'root'@'localhost' IDENTIFIED BY '"+admin+"';",
    "CREATE DATABASE personnel_db;",
    "CREATE USER 'personnel_app'@'localhost' IDENTIFIED BY '"+pass+"';",
    "CREATE USER 'personnel_migration'@'localhost' IDENTIFIED BY '"+migration+"';",
    "GRANT SELECT,INSERT,UPDATE,DELETE ON personnel_db.* TO 'personnel_app'@'localhost';",
    "GRANT ALL ON personnel_db.* TO 'personnel_migration'@'localhost';"
  ].join('\n')+'\n')
  db=spawn(bin('mysqld'),[...base,'--port='+dbPort,'--bind-address=127.0.0.1','--mysqlx=0','--skip-log-bin','--init-file='+init],{windowsHide:true,stdio:['ignore',fd,fd]})
  await ready(db,()=>sql('SELECT 1')==='1')
  await start()
  if(process.argv.includes('--demo')){
    const {demo}=await import('../../frontend/demo.mjs')
    await demo(api,tokens)
  }else if(snapshots||process.argv.includes('--attendance')||process.argv.includes('--imports')){
    const {verify}=await import(exporting?'./verify-exports.mjs':corrections?'./verify-corrections.mjs':assignments?'./verify-assignments.mjs':snapshots?'./verify-snapshots.mjs':
      process.argv.includes('--imports')?'./verify-imports.mjs':'./verify-attendance.mjs')
    await verify({api,tokens,roles,target,jar,grants,callbacks,performanceToken,workflowToken,workflow,query:q=>sql('USE personnel_db; '+q),restart:async()=>{
      await stop(app)
      await assert.rejects(fetch(api+'/actuator/health'))
      await start()
    }})
  }else{
  const query=q=>sql('USE personnel_db; '+q)
  const state=()=>query('CHECKSUM TABLE employees,organizations,audit_log,idempotency_record,scope_guard')
  await test('AC01','employees',401,null)
  await test('invalid bearer','employees',401,'bad')
  const list=await test('seed','employees',200)
  assert.equal(list.total,240);assert.equal(list.items.length,20)
  assert.equal((await test('tree','organizations',200)).total,17)
  assert.equal((await test('team tree','organizations',200,'team')).total,3)
  assert.equal((await test('self','employees',200,'self')).total,1)
  const team=await test('team','employees',200,'team')
  assert.ok(team.total<240&&team.items.every(e=>e.team_id==='TEAM-01-01'))
  await test('AC02 team','employees?team_id=TEAM-02-01',403,'team')
  await test('AC02 self','employees?employee_id=SIM-E0002',403,'self')
  await test('page limit','employees?page_size=101',422)
  const filters=await test('filters','employees?base_id=BASE-01&team_id=TEAM-01-01&qualification=MANAGER&status=ACTIVE',200)
  assert.ok(filters.items.length&&filters.items.every(e=>e.qualification==='MANAGER'&&e.team_id==='TEAM-01-01'&&e.status==='ACTIVE'))
  const e={employee_id:'TEST-1',display_name:'测试人员',base_id:'BASE-01',team_id:'TEAM-01-01',qualification:'CABIN',status:'ACTIVE',hire_date:'2025-01-01'}
  const before=state()
  await test('readonly','employees',403,'audit',e)
  await test('missing key','employees',422,'admin',e,null)
  await test('AC04 duplicate','employees',409,'admin',{...e,employee_id:'SIM-E0001'})
  await test('AC04 unknown','employees',422,'admin',{...e,base_id:'BASE-X'})
  await test('AC04 cross base','employees',422,'admin',{...e,team_id:'TEAM-02-01'})
  await test('qualification','employees',422,'admin',{...e,qualification:'INVALID'})
  const org={org_id:'TEST-T',org_name:'测试队',parent_id:'BASE-01',org_type:'TEAM'}
  await test('hierarchy','organizations',422,'admin',{...org,parent_id:'CO-SIM'})
  const after=state();assert.equal(before,after)
  await test('org','organizations',201,'admin',org)
  const key=uuid()
  const created=await test('create','employees',201,'admin',e,key)
  assert.equal(created.version,0)
  await test('key conflict','employees',409,'admin',{...e,status:'INACTIVE'},key)
  const update={...e,team_id:'TEST-T',status:'INACTIVE',qualification:'CREW',expected_version:0}
  const put=(name,status,input)=>test(name,'employees/TEST-1',status,'admin',input,uuid(),'PUT')
  await put('immutable',422,{...update,employee_id:'TEST-2'})
  query("UPDATE scope_guard SET command_id='test',guard_token='t',guard_owner='o',acquired_at=NOW() WHERE base_id='BASE-01'")
  await put('guard',409,update)
  query("UPDATE scope_guard SET command_id=NULL,guard_token=NULL,guard_owner=NULL,acquired_at=NULL WHERE base_id='BASE-01'")
  assert.equal((await put('update',200,update)).version,1)
  await put('stale',409,update)
  await test('reuse','employees',409,'admin',e)
  await stop(app)
  await assert.rejects(fetch(api+'/actuator/health'))
  await start()
  assert.deepEqual(await test('replay after restart','employees',201,'admin',e,key),created)
  assert.equal((await test('history','employees?employee_id=TEST-1',200)).items[0].status,'INACTIVE')
  const audit=query("SELECT action,trace_id,before_data,after_data FROM audit_log WHERE resource_id='TEST-1' ORDER BY occurred_at")
  assert.equal(audit.split('\n').length,2)
  assert.ok(audit.includes('测试人员'))
  assert.ok(audit.includes(evidence.find(x=>x.name==='update').trace))
  identity.close()
  await test('identity offline','employees',503)
  writeFileSync(join(target,'fr02-evidence.json'),JSON.stringify({time:new Date(),jarSha256:createHash('sha256').update(readFileSync(jar)).digest('hex'),before,after,audit,evidence},null,2))
  console.log('PASS',evidence.length)
  }
}finally{
  identity.close()
  await stop(app)
  if(db&&db.exitCode===null){try{sql('SHUTDOWN');await Promise.race([once(db,'exit'),sleep(3000)])}catch{}}
  await stop(db);closeSync(fd)
  if(dirname(realpathSync(dir))===temp&&basename(dir).startsWith('personnel-check-'))rmSync(dir,{recursive:true,force:true,maxRetries:4})
}
