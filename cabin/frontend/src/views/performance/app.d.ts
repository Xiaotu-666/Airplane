export interface PerformanceClient {
  workspaceRole: string | null
  request(path: string, params?: Record<string, string | number>, body?: object, key?: string): Promise<unknown>
  exportResults(filters: Record<string, string>): Promise<void>
}

export function mountPerformance(root: HTMLElement | ShadowRoot, client: PerformanceClient, initialView?: 'dashboard' | 'results'): () => void
