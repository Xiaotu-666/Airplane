import vue from '@vitejs/plugin-vue'
export default {
  plugins:[vue()],
  server:{host:'127.0.0.1',proxy:{'/api':process.env.CABIN_GATEWAY || 'http://127.0.0.1:8080'}}
}
