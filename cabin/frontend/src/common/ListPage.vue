<script setup lang="ts" generic="T">
import { computed } from 'vue'

const props = defineProps<{ items: T[]; loading?: boolean }>()
const requestedPage = defineModel<number>('page', { default: 1 })
const pageSize = 20
const lastPage = computed(() => Math.max(1, Math.ceil(props.items.length / pageSize)))
const page = computed(() => Math.min(lastPage.value, requestedPage.value))
const visible = computed(() => props.items.slice((page.value - 1) * pageSize, page.value * pageSize))
</script>

<template>
  <slot :items="visible" />
  <div v-if="items.length" class="list-pager">
    <span>共 {{ items.length }} 条 · 第 {{ page }} / {{ lastPage }} 页</span>
    <div>
      <button type="button" class="aw-btn small" :disabled="loading || page === 1" @click="requestedPage = page - 1">上一页</button>
      <button type="button" class="aw-btn small" :disabled="loading || page === lastPage" @click="requestedPage = page + 1">下一页</button>
    </div>
  </div>
</template>

<style scoped>
.list-pager, .list-pager > div { display: flex; align-items: center; flex-wrap: wrap; gap: 8px; }
.list-pager { justify-content: space-between; margin-top: 12px; font-size: 13px; }
</style>
