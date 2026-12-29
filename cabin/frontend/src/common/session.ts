import { reactive } from 'vue'

export interface User {
  user_id: string
  username: string
  employee_id: string | null
  role_code: string
  scope_type: 'ALL' | 'TEAM' | 'SELF' | string
  scope_id: string
  status?: string
  version?: number
}

const TOKEN_KEY = 'cabin.access_token'
const USER_KEY = 'cabin.user'

function storedUser(): User | null {
  try {
    const raw = sessionStorage.getItem(USER_KEY)
    return raw ? (JSON.parse(raw) as User) : null
  } catch {
    return null
  }
}

export const session = reactive<{ token: string; user: User | null; ready: boolean }>({
  token: sessionStorage.getItem(TOKEN_KEY) || '',
  user: storedUser(),
  ready: false,
})

export class ApiError extends Error {
  status: number
  code: string
  traceId: string
  details: unknown
  constructor(message: string, status: number, code = '', traceId = '', details: unknown = null) {
    super(message)
    this.name = 'ApiError'
    this.status = status
    this.code = code
    this.traceId = traceId
    this.details = details
  }
}

export interface RequestOptions {
  method?: string
  body?: unknown
  idem?: string
  token?: string | null
  timeout?: number
}

export function errorText(error: unknown): string {
  if (error instanceof ApiError) {
    return error.traceId ? `${error.message}（${error.code || error.status} · 追踪 ${error.traceId}）` : error.message
  }
  if (error instanceof Error) return error.message
  return '请求失败，请稍后重试'
}

export function newKey(): string {
  return crypto.randomUUID()
}

export async function api<T>(path: string, options: RequestOptions = {}): Promise<T> {
  const url = '/api/v1' + (path.startsWith('/') ? path : '/' + path)
  const headers: Record<string, string> = { Accept: 'application/json' }
  const token = options.token === undefined ? session.token : options.token
  if (token) headers.Authorization = 'Bearer ' + token
  const method = options.method || (options.body !== undefined ? 'POST' : 'GET')
  if (options.body !== undefined) headers['Content-Type'] = 'application/json'
  if (options.idem) headers['Idempotency-Key'] = options.idem
  let response: Response
  try {
    response = await fetch(url, {
      method,
      headers,
      body: options.body === undefined ? undefined : JSON.stringify(options.body),
      signal: AbortSignal.timeout(options.timeout ?? 20000),
      cache: 'no-store',
    })
  } catch {
    throw new ApiError('网关暂时不可用，请检查服务状态后重试', 0, 'NETWORK_UNAVAILABLE')
  }
  const text = await response.text()
  let data: any = null
  if (text) {
    try {
      data = JSON.parse(text)
    } catch {
      data = null
    }
  }
  if (!response.ok) {
    const fallback =
      response.status === 403
        ? '当前账号无权执行该操作'
        : response.status === 401
          ? '登录已失效，请重新登录'
          : response.status >= 500
            ? '服务暂时不可用，请稍后重试'
            : '请求未通过校验'
    throw new ApiError(
      data?.message || fallback,
      response.status,
      data?.code || '',
      data?.traceId || response.headers.get('X-Trace-Id') || '',
      data?.details,
    )
  }
  if (response.status === 204) return undefined as T
  return data as T
}

export function setSession(token: string, user: User) {
  session.token = token
  session.user = user
  sessionStorage.setItem(TOKEN_KEY, token)
  sessionStorage.setItem(USER_KEY, JSON.stringify(user))
}

export function clearSession() {
  session.token = ''
  session.user = null
  sessionStorage.removeItem(TOKEN_KEY)
  sessionStorage.removeItem(USER_KEY)
}

export async function login(username: string, password: string): Promise<User> {
  const result = await api<{ access_token: string; token_type: string; expires_in: number; user: User }>(
    '/auth/login',
    { method: 'POST', body: { username, password }, token: null },
  )
  setSession(result.access_token, result.user)
  return result.user
}

export async function refreshMe(): Promise<User | null> {
  if (!session.token) {
    session.ready = true
    return null
  }
  const user = await api<User>('/auth/me')
  session.user = user
  sessionStorage.setItem(USER_KEY, JSON.stringify(user))
  session.ready = true
  return user
}

export async function logout() {
  try {
    if (session.token) await api<void>('/auth/logout', { method: 'POST', idem: newKey() })
  } catch {
    // A locally cleared session is safe even if the server is already unreachable.
  } finally {
    clearSession()
  }
}

export const ROLE_LABELS: Record<string, string> = {
  SYSTEM_ADMIN: '系统管理员',
  TEAM_ASSISTANT: '队助理',
  TEAM_LEADER: '队负责人',
  DEPT_REVIEWER: '部门审核人',
  EMPLOYEE: '客舱员工',
  AUDITOR: '审计员',
}

export const ROLE_HOME: Record<string, string> = {
  SYSTEM_ADMIN: 'accounts',
  TEAM_ASSISTANT: 'home',
  TEAM_LEADER: 'approvals',
  DEPT_REVIEWER: 'approvals',
  EMPLOYEE: 'publications',
  AUDITOR: 'publications',
}

export function roleLabel(role: string | undefined | null): string {
  return role ? (ROLE_LABELS[role] || role) : ''
}

export function scopeLabel(scopeType: string | undefined | null, scopeId: string | undefined | null): string {
  if (scopeType === 'ALL') return '全公司'
  if (scopeType === 'TEAM') return `本队 · ${scopeId}`
  if (scopeType === 'SELF') return `本人 · ${scopeId}`
  return scopeId || '—'
}
