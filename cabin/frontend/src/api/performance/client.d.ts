import type { PerformanceClient } from '../../views/performance/app.js'

export function createPerformanceClient(options?: {
  workspaceRole?: string | null
  accessToken?: () => string | null
}): PerformanceClient
