import { spawn, spawnSync } from 'node:child_process'
import { randomBytes } from 'node:crypto'
import { closeSync, existsSync, mkdirSync, mkdtempSync, openSync, realpathSync, rmSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:net'
import { isAbsolute, join, relative } from 'node:path'
import { fileURLToPath } from 'node:url'
import { setTimeout as delay } from 'node:timers/promises'

if (process.platform !== 'win32') throw new Error('此脚本适用于 Windows 上的本地 JDK 和 MySQL。')
if (!process.env.JAVA_HOME) throw new Error('请先将 JAVA_HOME 指向 JDK 21。')

const cabin = fileURLToPath(new URL('../', import.meta.url))
const java = join(process.env.JAVA_HOME, 'bin', 'java.exe')
const mysqlBin = process.env.CABIN_MYSQL_BIN || join(process.env.ProgramFiles, 'MySQL', 'MySQL Server 8.4', 'bin')
const mysql = join(mysqlBin, 'mysql.exe')
const mysqld = join(mysqlBin, 'mysqld.exe')
const frontend = join(cabin, 'frontend', 'dist')
const seed = fileURLToPath(new URL('../../航空客舱项目_最终发放版/02_数据包/01_业务数据/', import.meta.url))
const smoke = process.argv.includes('--smoke')
const jars = {
  identity: 'services/identity/target/identity.jar',
  personnel: 'services/personnel/target/personnel-service.jar',
  event: 'services/event/target/event-0.1.0-SNAPSHOT.jar',
  performance: 'services/performance/target/performance.jar',
  workflow: 'services/workflow/target/workflow-0.1.0-SNAPSHOT.jar',
  gateway: 'gateway/target/gateway.jar',
}
for (const file of [java, mysql, mysqld, join(frontend, 'index.html'), ...Object.values(jars).map(file => join(cabin, file))]) {
  if (!existsSync(file)) throw new Error('缺少启动文件 ' + file)
}
const javaVersion = spawnSync(java, ['-version'], { encoding:'utf8', windowsHide:true })
const major = Number((javaVersion.stderr || javaVersion.stdout || '').match(/version "(\d+)/)?.[1])
if (javaVersion.status !== 0 || !Number.isInteger(major) || major < 21) {
  throw new Error('终端 JAVA_HOME 需要指向 JDK 21 或更高版本。')
}

const target = join(cabin, 'target')
mkdirSync(target, { recursive: true })
const run = mkdtempSync(join(target, 'team-local-'))
const logs = mkdtempSync(join(target, 'team-local-logs-'))
const relativeRun = relative(realpathSync(target), realpathSync(run))
if (!relativeRun || relativeRun.startsWith('..') || isAbsolute(relativeRun)) throw new Error('本地运行目录超出项目 target')
const secret = () => randomBytes(24).toString('hex')
const password = secret()
const rootPassword = secret()
const children = []
let drive
let stopping = false
let mysqlArgs
let closeApp
const signal = new Promise(resolve => { closeApp = resolve })
for (const name of ['SIGINT','SIGTERM']) process.once(name, () => { stopping = true; closeApp() })

function openPort() {
  return new Promise((resolve, reject) => {
    const server = createServer()
    server.once('error', reject)
    server.listen(0, '127.0.0.1', () => {
      const port = server.address().port
      server.close(() => resolve(port))
    })
  })
}

function start(file, args, env, logName) {
  const log = openSync(join(logs, logName + '.log'), 'w')
  try {
    const child = spawn(file, args, { env, cwd: cabin, stdio: ['ignore',log,log], windowsHide: true })
    const finished = new Promise(resolve => {
      child.once('exit', resolve)
      child.once('error', error => resolve(error.message))
    })
    children.push({child, finished, logName})
    return finished
  } finally {
    closeSync(log)
  }
}

async function ready(probe, finished, service) {
  const waits = async () => {
    for (let i = 0; i < 160 && !stopping; i++) {
      if (await probe()) return
      await delay(400)
    }
    if (!stopping) throw new Error(service + ' 就绪超时。日志目录 ' + logs)
  }
  await Promise.race([waits(), finished.then(code => {
    if (!stopping) throw new Error(service + ' 提前退出 ' + code + '。日志目录 ' + logs)
  })])
}

try {
  for (const letter of 'XYZWVUTSRQP') {
    const candidate = letter + ':'
    if (!existsSync(candidate + '\\') && spawnSync('subst.exe', [candidate, run], {windowsHide:true}).status === 0) {
      drive = candidate
      break
    }
  }
  if (!drive) throw new Error('没有可用盘符供临时 MySQL 数据目录使用。')
  const database = drive + '\\mysql'
  const port = await openPort()
  const server = ['--no-defaults','--datadir='+database,'--log-error='+drive+'\\mysql-error.log']
  const initialize = spawnSync(mysqld, [...server,'--initialize-insecure'], {windowsHide:true, timeout:60000})
  if (initialize.status !== 0) throw new Error('临时 MySQL 初始化失败。')

  const env = {
    ...process.env, CABIN_BIND:'127.0.0.1', SERVER_ADDRESS:'127.0.0.1', PERFORMANCE_BIND_ADDRESS:'127.0.0.1',
    PERFORMANCE_REMOTE_SOURCES:'true', PERFORMANCE_LIVE_INDICATORS:'true',
    CABIN_FRONTEND_DIR:frontend, IDENTITY_SEED_DIR:seed, EVENT_SEED_DIR:seed, WORKFLOW_SEED_DIR:'',
    IDENTITY_BOOTSTRAP_PASSWORD:password, PERFORMANCE_OPERATOR_PASSWORD:secret(), CABIN_GATEWAY_INTERNAL_SECRET:secret(),
  }
  const init = ["ALTER USER 'root'@'localhost' IDENTIFIED BY '" + rootPassword + "';"]
  const credentials = {}
  for (const service of Object.keys(jars)) {
    const name = service.toUpperCase()
    env['CABIN_TOKEN_' + name] = secret()
    if (service === 'gateway') continue
    const schema = service + '_db'
    const user = service + '_app'
    const key = secret()
    init.push('CREATE DATABASE '+schema+' CHARACTER SET utf8mb4;')
    init.push("CREATE USER '"+user+"'@'localhost' IDENTIFIED BY '"+key+"';")
    init.push("GRANT ALL ON "+schema+".* TO '"+user+"'@'localhost';")
    env[name+'_DB_USER'] = env[name+'_MIGRATION_USER'] = user
    env[name+'_DB_PASSWORD'] = env[name+'_MIGRATION_PASSWORD'] = key
    env[name+'_DB_URL'] = 'jdbc:mysql://127.0.0.1:'+port+'/'+schema+'?sslMode=DISABLED&allowPublicKeyRetrieval=true&connectionTimeZone=UTC&forceConnectionTimeZoneToSession=true'
    credentials[service] = {user, key, schema}
  }
  const bootstrap = drive + '\\initialize.sql'
  writeFileSync(bootstrap, init.join('\n'))
  const db = start(mysqld, [...server,'--bind-address=127.0.0.1','--port='+port,'--mysqlx=0','--skip-log-bin','--init-file='+bootstrap], process.env, 'mysql')
  const identity = credentials.identity
  mysqlArgs = ['--no-defaults','--protocol=TCP','-h','127.0.0.1','-P',String(port),'--get-server-public-key']
  await ready(() => spawnSync(mysql, [...mysqlArgs,'-u',identity.user,identity.schema,'-e','SELECT 1'],
    {env:{...process.env,MYSQL_PWD:identity.key},windowsHide:true,timeout:3500}).status === 0, db, 'MySQL')
  rmSync(bootstrap, { force:true })

  const ports = {}
  for (const service of Object.keys(jars)) {
    ports[service] = service === 'gateway' ? Number(process.env.CABIN_HOST_PORT || 8080) : await openPort()
    if (!Number.isInteger(ports[service]) || ports[service] < 1024 || ports[service] > 65535) throw new Error('网关端口无效。')
    env[service.toUpperCase()+'_URL'] = 'http://127.0.0.1:' + ports[service]
  }
  env.PERSONNEL_IDENTITY_URL = env.IDENTITY_URL + '/internal/v1/session'
  const services = Object.entries(jars).map(([name, jar]) => {
    const process = start(java, ['-Xms64m','-Xmx384m','-Duser.timezone=UTC','-jar',join(cabin,jar)],
      {...env, SERVER_PORT:String(ports[name])}, name)
    return { name, process }
  })
  await Promise.all(services.map(({name,process}) => ready(async () => {
    try {
      return (await fetch(env[name.toUpperCase()+'_URL']+'/actuator/health/readiness', {signal:AbortSignal.timeout(1500)})).ok
    } catch {
      return false
    }
  }, process, name)))
  if (smoke && !stopping) {
    let bearer
    await ready(async () => {
      const reply = await fetch(env.GATEWAY_URL+'/api/v1/auth/login', {
        method:'POST', headers:{'Content-Type':'application/json'}, signal:AbortSignal.timeout(3000),
        body:JSON.stringify({username:'sim_dept_reviewer',password}),
      })
      if (reply.status === 503) return false
      if (!reply.ok) throw new Error('模拟账号登录失败，HTTP ' + reply.status)
      bearer = (await reply.json()).access_token
      return Boolean(bearer)
    }, services.find(service => service.name==='gateway').process, '网关登录')
    await ready(async () => {
      const reply = await fetch(env.GATEWAY_URL+'/api/v1/publications', {
        headers:{Authorization:'Bearer '+bearer}, signal:AbortSignal.timeout(3000),
      })
      return reply.ok
    }, services.find(service => service.name==='workflow').process, '流程路由')
    console.log('本地工作台、统一登录及流程路由通过')
  } else if (!stopping) {
    const credentialsFile = join(run, 'bootstrap-password.txt')
    writeFileSync(credentialsFile, password+'\n', { flag:'wx' })
    console.log('客舱工作台 ' + env.GATEWAY_URL)
    console.log('模拟账号 sim_dept_reviewer 或 sim_emp_0001，初始密码见 ' + credentialsFile)
    await Promise.race([signal,...children.map(({ finished, logName }) => finished.then(code => {
      if (!stopping) throw new Error(logName + ' 已退出 ' + code)
    }))])
  }
} finally {
  stopping = true
  const applications = children.filter(({logName}) => logName !== 'mysql').toReversed()
  for (const {child} of applications) if (child.exitCode === null && !child.killed) child.kill()
  await Promise.race([Promise.all(applications.map(({finished}) => finished)),delay(5000)])
  const database = children.find(({logName}) => logName === 'mysql')
  if (database?.child.exitCode === null) {
    if (mysqlArgs) {
      spawnSync(join(mysqlBin,'mysqladmin.exe'),[...mysqlArgs,'-u','root','shutdown'], {
        env:{...process.env,MYSQL_PWD:rootPassword}, windowsHide:true, timeout:12000,
      })
    }
    await Promise.race([database.finished,delay(4500)])
    if (database.child.exitCode === null) database.child.kill()
    await Promise.race([database.finished,delay(4500)])
  }
  if (drive) spawnSync('subst.exe',[drive,'/D'],{windowsHide:true})
  if (existsSync(run) && relative(realpathSync(target),realpathSync(run)) === relativeRun) {
    rmSync(join(run,'initialize.sql'),{force:true})
    rmSync(join(run,'bootstrap-password.txt'),{force:true})
    try {
      rmSync(run,{recursive:true,force:true,maxRetries:8,retryDelay:350})
    } catch (error) {
      if (!['EPERM','EBUSY'].includes(error.code)) throw error
      console.warn('Windows 仍锁定临时数据库目录 ' + run)
    }
  }
}
