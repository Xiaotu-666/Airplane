export type Row = Record<string, any>
let token = ''

export function setToken(value: string) { token = value }

export class RequestError extends Error {
  constructor(readonly data:Row, readonly status:number) {
    super([data.message || '请求失败', data.code || status, data.traceId].filter(Boolean).join(' · '))
  }
}

export async function request<T = Row>(path: string, method = 'GET', body?: object, key?: string): Promise<T> {
  const headers: Record<string, string> = {}
  if (token) headers.Authorization = 'Bearer ' + token
  if (method !== 'GET') headers['Idempotency-Key'] = key || crypto.randomUUID()
  if (body && !(body instanceof FormData)) headers['Content-Type'] = 'application/json'
  const response = await fetch('/api/v1' + path, {
    method, headers, body: body instanceof FormData ? body : body ? JSON.stringify(body) : undefined
  })
  if (response.status === 204) return undefined as T
  const data = await response.json().catch(() => ({}))
  if (!response.ok) throw new RequestError(data,response.status)
  return data as T
}

export async function download(path: string) {
  const response = await fetch(path, { headers: { Authorization: 'Bearer ' + token } })
  if (!response.ok) throw new Error('导出下载失败')
  const url = URL.createObjectURL(await response.blob())
  const link = document.createElement('a')
  link.href = url; link.download = 'events.csv'; link.click()
  URL.revokeObjectURL(url)
}
