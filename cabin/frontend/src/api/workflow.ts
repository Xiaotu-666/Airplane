import { api } from '../common/session'

export interface PageResult<T> {
  items: T[]
  page: number
  page_size: number
  total: number
}

export interface Publication {
  publication_id: string
  period_id: string
  scope_type: 'ALL' | 'BASE' | string
  scope_id: string
  result_version: number
  version_id: string
  status: 'PUBLICIZED' | 'FINALIZED' | 'SUPERSEDED' | string
  start_at: string
  end_at: string
  approved_by: string
  version: number
  appeal_open: boolean
}

export interface PreReview {
  version_id: string
  round_no: number
  team_id: string
  reviewer_id: string
  decision: 'APPROVE' | 'REJECT' | string
  comment: string
  decided_at: string
  trace_id: string
}

export interface ReviewState {
  version_id: string
  period_id: string
  scope_type: string
  scope_id: string
  business_version: number
  calc_status: string
  created_at: string | null
  status: string
  version: number
  round_no: number
  teams: string[]
  pre_reviews: PreReview[]
  approved_teams: string[]
  pending_teams: string[]
  submitted_by: string | null
  final_reviewer_id: string | null
  final_comment: string | null
  final_decided_at: string | null
  stale: boolean
  derived: boolean
  publication: Publication | null
  available_actions: string[]
  history?: ReviewAction[]
}

export interface ReviewAction {
  action_id: string
  version_id: string
  round_no: number
  step: string
  team_id: string | null
  actor_id: string
  actor_role: string
  decision: string | null
  comment: string | null
  before_status: string
  after_status: string
  before_version: number
  after_version: number
  occurred_at: string
  trace_id: string
}

export const REVIEW_STATUS: Record<string, string> = {
  CALCULATED: '待预审 / 已退回',
  PRE_REVIEWED: '待部门终审',
  APPROVED: '待公示',
  PUBLICIZED: '公示中',
  FINALIZED: '已归档',
  SUPERSEDED: '已被新版本替代',
  STALE: '来源已过期',
}

export const PUBLICATION_STATUS: Record<string, string> = {
  PUBLICIZED: '公示中',
  FINALIZED: '已归档',
  SUPERSEDED: '已被替代',
}

export const ACTION_LABELS: Record<string, string> = {
  PRE_REVIEW: '队级预审',
  FINAL_REVIEW: '部门终审',
  PUBLISH: '发布公示',
  FINALIZE: '归档',
  SUPERSEDE: '被新版本替代',
}

export function listReviews(params: Record<string, string | number> = {}) {
  const q = new URLSearchParams()
  for (const [k, v] of Object.entries(params)) if (v !== '' && v !== undefined && v !== null) q.set(k, String(v))
  return api<PageResult<ReviewState>>('/reviews' + (q.toString() ? '?' + q : ''))
}

export function allReviews(params: Record<string, string | number> = {}) {
  return collectPages((page) => listReviews({ ...params, page, page_size: 20 }))
}

export function getReview(versionId: string) {
  return api<ReviewState>('/reviews/' + encodeURIComponent(versionId))
}

export function preReview(
  versionId: string,
  decision: 'APPROVE' | 'REJECT',
  comment: string,
  expectedVersion: number,
  idem: string,
) {
  return api<{ resource_id: string; status: string; version: number; round_no: number }>(
    '/reviews/' + encodeURIComponent(versionId) + '/pre-review',
    { method: 'POST', idem, body: { decision, comment, expected_version: expectedVersion } },
  )
}

export function finalReview(
  versionId: string,
  decision: 'APPROVE' | 'REJECT',
  comment: string,
  expectedVersion: number,
  idem: string,
) {
  return api<{ resource_id: string; status: string; version: number; round_no: number }>(
    '/reviews/' + encodeURIComponent(versionId) + '/final-review',
    { method: 'POST', idem, body: { decision, comment, expected_version: expectedVersion } },
  )
}

export function listPublications(params: Record<string, string | number> = {}) {
  const q = new URLSearchParams()
  for (const [k, v] of Object.entries(params)) if (v !== '' && v !== undefined && v !== null) q.set(k, String(v))
  return api<PageResult<Publication>>('/publications' + (q.toString() ? '?' + q : ''))
}

export function allPublications(params: Record<string, string | number> = {}) {
  return collectPages((page) => listPublications({ ...params, page, page_size: 20 }))
}

async function collectPages<T>(readPage: (page: number) => Promise<PageResult<T>>): Promise<T[]> {
  const items: T[] = []
  for (let page = 1; ; page++) {
    const result = await readPage(page)
    items.push(...result.items)
    if (result.items.length < result.page_size || items.length >= result.total) return items
  }
}

export function publish(input: {
  period_id: string
  scope_type: string
  scope_id: string
  version_id: string
  start_at: string
  expected_version: number
}, idem: string) {
  return api<Publication>('/publications', { method: 'POST', idem, body: input })
}

export function finalizePublication(publicationId: string, expectedVersion: number, idem: string, comment = '') {
  return api<{ resource_id: string; status: string; version: number }>(
    '/publications/' + encodeURIComponent(publicationId) + '/finalize',
    { method: 'POST', idem, body: { expected_version: expectedVersion, comment } },
  )
}
