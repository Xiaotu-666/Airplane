import {createServer} from 'vite'
import {fileURLToPath} from 'node:url'
export async function demo(api,tokens){
  const server=await createServer({
    root:fileURLToPath(new URL('.',import.meta.url)),
    server:{host:'127.0.0.1',port:0,proxy:{'/api':api}}
  })
  await server.listen()
  const url=server.resolvedUrls.local[0]
  console.log('独立演示库 · 仅限本机，退出后销毁。打开',url)
  for(const [role,token] of tokens) console.log(role,token)
  console.log('复制上方临时令牌到页面，按回车结束并清理。')
  await new Promise(resolve=>{
    process.stdin.once('data',resolve)
    process.once('SIGINT',resolve)
  })
  process.stdin.pause()
  await server.close()
}
