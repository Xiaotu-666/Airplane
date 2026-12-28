import {readFileSync,existsSync} from 'node:fs'
import {randomUUID} from 'node:crypto'
import assert from 'node:assert/strict'
const env=Object.fromEntries(readFileSync(new URL('../.env',import.meta.url),'utf8').trim().split(/\r?\n/).map(s=>s.split('=')))
const web='http://127.0.0.1',gateway=web+':8080'
async function probe(origin,path,status,token){
  const trace=randomUUID()
  const headers={'X-Trace-Id':trace,'X-Role':'SYSTEM_ADMIN','X-Team-Id':'TEAM-02-01'}
  if(token)headers.Authorization=token
  const r=await fetch(origin+path,{headers,signal:AbortSignal.timeout(12000)})
  assert.equal(r.status,status,path+' returned '+r.status)
  if(path.startsWith('/api/'))assert.equal(r.headers.get('x-trace-id'),trace)
  console.log(status,path,path.startsWith('/api/')?trace:'')
  return r
}
await probe(web,'/',200)
await probe(gateway,'/actuator/health/readiness',200)
await probe(gateway,'/internal/v1/personnel-audits',404)
await probe(web,'/api/v1/employees',401)
const t='Bearer '+env.DEMO_TEAM
const list=await (await probe(web,'/api/v1/employees?page_size=100',200,t)).json()
assert.ok(list.items.length && list.items.every(r=>r.team_id==='TEAM-01-01'))
await probe(web,'/api/v1/employees?team_id=TEAM-02-01',403,t)
const self=await (await probe(web,'/api/v1/employees',200,'Bearer '+env.DEMO_SELF)).json()
assert.equal(self.total,1)
assert.equal(self.items[0].employee_id,'SIM-E0001')
await probe(web,'/api/v1/assignments',200,t)
await probe(web,'/api/v1/attendance?period_id=2025-03',200,t)
if(existsSync(new URL('./target/performance.jar',import.meta.url))){
  await probe(web,'/api/v1/calculations/UNKNOWN',401)
}
console.log('PASS: local deployment, gateway, trace, scopes and internal route isolation')
