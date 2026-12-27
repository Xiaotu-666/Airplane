import { chromium } from './target/ui-test/node_modules/playwright-core/index.mjs'
import {spawn} from 'node:child_process'
import {fileURLToPath} from 'node:url'
import {once} from 'node:events'
import assert from 'node:assert/strict'
const root=fileURLToPath(new URL('.',import.meta.url))
const child=spawn(process.execPath,['verify.mjs','--demo'],{cwd:root,windowsHide:true,stdio:['pipe','pipe','inherit']})
const done=once(child,'exit')
let browser
try{
  let text=''
  await new Promise((resolve,reject)=>{
    child.stdout.on('data',chunk=>{
      text+=chunk
      if(text.includes('复制上方'))resolve()
    })
    child.once('exit',()=>reject(Error('演示服务启动失败')))
  })
  const url=text.match(/http:\/\/127\.0\.0\.1:\d+\//)[0]
  browser=await chromium.launch({channel:'msedge',headless:true})
  const page=await browser.newPage({viewport:{width:1440,height:900}})
  page.setDefaultTimeout(10000)
  page.on('pageerror',e=>console.error(e.message))
  const click=name=>page.getByRole('button',{name,exact:true}).click()
  const login=async role=>{
    await page.goto(url)
    await page.locator('[type=password]').fill(text.match(new RegExp(role+' ([a-f0-9-]+)'))[1])
    await click('进入人员管理')
    await page.locator('tbody tr').first().waitFor()
  }
  await login('admin')
  await page.getByText(/共 240 人/).waitFor()
  await page.screenshot({path:root+'/target/fr02-admin.png'})
  await click('下一页')
  await page.getByText(/第 2 页/).waitFor()
  await page.locator('main').getByLabel('员工编号',{exact:true}).fill('SIM-E0001')
  await click('查询')
  await page.getByText(/共 1 人/).waitFor()
  await click('编辑')
  const dialog=page.locator('dialog')
  await dialog.getByLabel('状态').selectOption('INACTIVE')
  await click('保存')
  await page.locator('td').getByText('停用').waitFor()
  await click('＋ 新增组织')
  await dialog.getByLabel('组织编号').fill('UI-TEAM')
  await dialog.getByLabel('组织名称').fill('页面测试乘务队')
  await dialog.getByLabel('上级组织').selectOption('BASE-01')
  await click('保存')
  await page.getByRole('button',{name:'页面测试乘务队'}).waitFor()
  await click('＋ 新增员工')
  await dialog.getByLabel('员工编号').fill('UI-001')
  await dialog.getByLabel('姓名').fill('页面测试员')
  await dialog.getByLabel(/^基地/).selectOption('BASE-01')
  await dialog.getByLabel(/^乘务队/).selectOption('UI-TEAM')
  await dialog.getByLabel('资格').selectOption('CREW')
  await dialog.getByLabel('入职日期').fill('2025-01-01')
  await click('保存')
  await page.getByText('页面测试员').waitFor()
  await login('self')
  assert.equal(await page.locator('tbody tr').count(),1)
  assert.equal(await page.getByRole('button',{name:'编辑'}).count(),0)
  await page.screenshot({path:root+'/target/fr02-self.png'})
  console.log('PASS UI: admin, page, query, edit, create org, create employee, self')
}finally{
  if(browser)await browser.close()
  child.stdin.end('\n')
  assert.equal((await done)[0],0)
}
