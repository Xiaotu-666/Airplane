<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { session } from '../../common/session'
import { createPerformanceClient } from '../../api/performance/client.js'
import { mountPerformance } from './app.js'
import stylesheet from './style.css?inline'

const host = ref<HTMLDivElement>()
let dispose: (() => void) | undefined

onMounted(() => {
  if (!host.value) return
  const root = host.value.attachShadow({ mode: 'open' })
  const style = document.createElement('style')
  style.textContent = stylesheet + `
    :host { display:block; min-width:0; background:transparent; font:inherit; }
    .performance-tools { display:flex; flex-wrap:wrap; align-items:center; gap:0 12px; padding-bottom:9px; margin-bottom:20px; border-bottom:1px solid var(--line); }
    .performance-tools nav { flex:1; flex-direction:row; gap:5px; overflow:auto; }
    .performance-tools nav button { width:auto; padding:7px 11px; min-height:36px; color:var(--muted); }
    .performance-tools nav .active { background:#e8f1fc; color:var(--blue); box-shadow:none; }
    .performance-tools nav button:hover { background:#f0f5fc; color:var(--blue); }
    .performance-tools #refresh { flex:none; }
    #content { padding:0; max-width:none; }
    @media(max-width:600px) {
      .performance-tools { margin-bottom:15px; }
      .performance-tools nav button { padding-inline:8px; gap:4px; }
      .performance-tools nav button svg { display:none; }
      .controls { width:100%; }
      .controls select { min-width:0; flex:1 1 8rem; }
      .trend .point { display:none; }
    }
  `
  const content = document.createElement('div')
  content.innerHTML = `
    <div class="performance-tools">
      <nav aria-label="绩效功能"></nav>
      <div id="refresh"></div>
    </div>
    <section id="content" aria-live="polite"><p class="loading">正在读取核算版本…</p></section>
    <dialog id="modal"></dialog>
    <div id="toast" role="status" hidden></div>
  `
  root.append(style, content)
  const role = session.user?.role_code || ''
  dispose = mountPerformance(root, createPerformanceClient({
    workspaceRole: role,
    accessToken: () => session.token || null,
  }), role === 'EMPLOYEE' ? 'results' : 'dashboard')
})

onBeforeUnmount(() => dispose?.())
</script>

<template>
  <div ref="host" class="performance-workspace" />
</template>
