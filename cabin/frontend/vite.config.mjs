import vue from '@vitejs/plugin-vue'
export default {
  plugins:[vue()],
  build:{rollupOptions:{input:{personnel:'index.html',memberD:'member-d.html'}}},
  server:{host:'127.0.0.1',proxy:{'/api':process.env.CABIN_GATEWAY || process.env.CABIN_GATEWAY_URL || 'http://127.0.0.1:8080'}}
}
