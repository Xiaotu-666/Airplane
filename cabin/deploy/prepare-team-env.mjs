import { randomBytes } from 'node:crypto'
import { writeFileSync } from 'node:fs'
import { resolve } from 'node:path'

const keys = [
  'MYSQL_ROOT_PASSWORD', 'IDENTITY_DB_PASSWORD', 'IDENTITY_BOOTSTRAP_PASSWORD',
  'PERSONNEL_DB_PASSWORD', 'PERSONNEL_MIGRATION_PASSWORD', 'EVENT_DB_PASSWORD',
  'PERFORMANCE_DB_PASSWORD', 'PERFORMANCE_MIGRATION_PASSWORD', 'WORKFLOW_DB_PASSWORD',
  'CABIN_TOKEN_GATEWAY', 'CABIN_TOKEN_PERSONNEL', 'CABIN_TOKEN_EVENT', 'CABIN_TOKEN_PERFORMANCE',
  'CABIN_TOKEN_WORKFLOW', 'CABIN_GATEWAY_INTERNAL_SECRET', 'PERFORMANCE_OPERATOR_PASSWORD',
]

const file = resolve(process.argv[2] || '.env.team.local')
const content = keys.map(key => key + '=' + randomBytes(24).toString('hex')).join('\n') + '\n'
try {
  writeFileSync(file, content, { flag: 'wx', mode: 0o600 })
  console.log('已生成本地集成环境配置 ' + file)
} catch (error) {
  if (error.code !== 'EEXIST') throw error
  console.log('使用现有集成环境配置 ' + file)
}
