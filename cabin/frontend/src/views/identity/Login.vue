<script setup lang="ts">
import { ref } from 'vue'
import { errorText, login, type User } from '../../common/session'

const emit = defineEmits<{ loggedIn: [user: User] }>()
const username = ref('')
const password = ref('')
const busy = ref(false)
const error = ref('')

async function submit() {
  if (busy.value) return
  error.value = ''
  if (!username.value.trim() || !password.value) {
    error.value = '请输入账号和密码'
    return
  }
  busy.value = true
  try {
    const user = await login(username.value.trim(), password.value)
    password.value = ''
    emit('loggedIn', user)
  } catch (e) {
    error.value = errorText(e)
  } finally {
    busy.value = false
  }
}
</script>

<template>
  <div class="login-page">
    <img class="login-bg" src="/login-bg.jpg" alt="" aria-hidden="true" />
    <div class="login-shade" aria-hidden="true"></div>

    <div class="login-brand">
      <span class="brand-mark" aria-hidden="true">
        <svg viewBox="0 0 64 64" width="30" height="30"><path fill="#fff" d="M8 33 56 8 40 56 29 37 8 33Zm24 4 10-19-21 13 11 6Z"/></svg>
      </span>
      <strong>云岚航空</strong>
    </div>

    <p class="login-quote">以数据记录每一份付出，<br />让每一次飞行都有迹可循。</p>

    <section class="login-card" aria-label="账号登录">
      <h1>账号登录</h1>
      <form @submit.prevent="submit" novalidate>
        <input
          v-model.trim="username"
          class="login-input"
          name="username"
          type="text"
          autocomplete="username"
          maxlength="100"
          placeholder="请输入账号"
          aria-label="账号"
        />
        <input
          v-model="password"
          class="login-input"
          name="password"
          type="password"
          autocomplete="current-password"
          maxlength="200"
          placeholder="请输入密码"
          aria-label="密码"
        />
        <p v-if="error" class="login-error" role="alert">{{ error }}</p>
        <button class="login-submit" type="submit" :disabled="busy">{{ busy ? '登录中…' : '登录' }}</button>
      </form>
    </section>
  </div>
</template>

<style scoped>
.login-page {
  position: relative;
  isolation: isolate;
  min-height: 100vh;
  min-height: 100dvh;
  display: flex;
  align-items: center;
  justify-content: flex-end;
  padding: 96px clamp(28px, 8vw, 136px) 64px;
  box-sizing: border-box;
  overflow: hidden;
  background: #0a2444;
}
.login-bg {
  position: absolute;
  inset: 0;
  z-index: -2;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center;
  user-select: none;
  pointer-events: none;
}
.login-shade {
  position: absolute;
  inset: 0;
  z-index: -1;
  background:
    linear-gradient(90deg, rgba(4, 21, 43, .6) 0%, rgba(4, 21, 43, .3) 30%, rgba(4, 21, 43, .03) 62%),
    linear-gradient(180deg, rgba(3, 18, 38, .26) 0%, transparent 28%, transparent 72%, rgba(3, 18, 38, .22) 100%);
  pointer-events: none;
}
.login-brand {
  position: absolute;
  top: 38px;
  left: clamp(26px, 5vw, 76px);
  display: flex;
  align-items: center;
  gap: 13px;
  color: #fff;
  text-shadow: 0 2px 14px rgba(2, 18, 38, .35);
}
.brand-mark {
  width: 46px;
  height: 46px;
  display: grid;
  place-items: center;
  border-radius: 13px;
  background: rgba(255, 255, 255, .16);
  border: 1px solid rgba(255, 255, 255, .34);
  backdrop-filter: blur(7px);
  box-shadow: 0 8px 24px rgba(3, 21, 43, .18);
}
.login-brand strong {
  font-size: 25px;
  font-weight: 600;
  letter-spacing: 4px;
}
.login-quote {
  position: absolute;
  left: clamp(26px, 5vw, 76px);
  bottom: 62px;
  margin: 0;
  color: rgba(255, 255, 255, .94);
  font-size: clamp(18px, 1.9vw, 27px);
  font-weight: 400;
  line-height: 1.8;
  letter-spacing: 1.5px;
  text-shadow: 0 2px 16px rgba(2, 18, 38, .45);
}
.login-quote::before {
  content: "";
  display: block;
  width: 32px;
  height: 2px;
  margin-bottom: 15px;
  border-radius: 1px;
  background: #f0c36a;
}
.login-card {
  width: min(410px, 100%);
  box-sizing: border-box;
  padding: 38px 40px 40px;
  border-radius: 8px;
  background: #fff;
  box-shadow: 0 24px 70px rgba(3, 21, 45, .28);
}
.login-card h1 {
  margin: 0 0 32px;
  padding-bottom: 18px;
  text-align: center;
  color: #173a5e;
  font-size: 22px;
  font-weight: 600;
  letter-spacing: 2px;
  position: relative;
}
.login-card h1::after {
  content: "";
  position: absolute;
  left: 50%;
  bottom: 0;
  width: 36px;
  height: 3px;
  border-radius: 2px;
  background: #237ccf;
  transform: translateX(-50%);
}
.login-input {
  display: block;
  width: 100%;
  height: 50px;
  box-sizing: border-box;
  padding: 0 16px;
  border: 1px solid #d7dee8;
  border-radius: 5px;
  background: #fff;
  color: #172b45;
  font: inherit;
  font-size: 15px;
  outline: none;
  transition: border-color .15s ease, box-shadow .15s ease;
}
.login-input + .login-input { margin-top: 16px; }
.login-input::placeholder { color: #a5b1c0; }
.login-input:focus {
  border-color: #2f8fe6;
  box-shadow: 0 0 0 3px rgba(47, 143, 230, .13);
}
.login-error {
  margin: 12px 0 0;
  padding: 9px 11px;
  border-radius: 5px;
  background: #fff0ec;
  color: #a12e25;
  font-size: 12.5px;
  line-height: 1.65;
  overflow-wrap: anywhere;
}
.login-submit {
  display: block;
  width: 100%;
  height: 50px;
  margin-top: 24px;
  border: none;
  border-radius: 5px;
  background: linear-gradient(135deg, #2488dd, #1465b3);
  color: #fff;
  font: inherit;
  font-size: 16px;
  font-weight: 600;
  letter-spacing: 5px;
  cursor: pointer;
  transition: filter .15s ease, transform .1s ease;
}
.login-submit:hover:not(:disabled) { filter: brightness(1.06); }
.login-submit:active:not(:disabled) { transform: translateY(1px); }
.login-submit:focus-visible { outline: 3px solid rgba(47, 143, 230, .35); outline-offset: 2px; }
.login-submit:disabled { opacity: .68; cursor: wait; }
@media (max-width: 760px) {
  .login-page {
    justify-content: center;
    align-items: center;
    padding: 110px 22px 44px;
  }
  .login-bg { object-position: 60% center; }
  .login-shade { background: linear-gradient(180deg, rgba(4, 21, 43, .38), rgba(4, 21, 43, .2) 45%, rgba(4, 21, 43, .32)); }
  .login-brand { top: 27px; left: 24px; }
  .login-brand strong { font-size: 22px; }
  .brand-mark { width: 40px; height: 40px; border-radius: 11px; }
  .login-quote { left: 24px; bottom: 30px; font-size: 17px; line-height: 1.75; letter-spacing: 1px; }
  .login-quote::before { width: 24px; margin-bottom: 10px; }
  .login-card { padding: 31px 26px 33px; }
  .login-card h1 { margin-bottom: 26px; }
}
</style>
