<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { exchangeCode, saveAuth, verifyAndConsumeState } from '../services/auth'

const router = useRouter()
const error = ref('')

onMounted(async () => {
  const params = new URLSearchParams(window.location.search)
  const code = params.get('code')
  const state = params.get('state')

  if (!verifyAndConsumeState(state)) {
    error.value = 'エラーが発生しました'
    return
  }

  if (!code) {
    error.value = '認証に失敗しました。'
    return
  }

  try {
    const auth = await exchangeCode(code)
    saveAuth(auth)
    router.replace({ name: 'home' })
  } catch (e) {
    error.value = e instanceof Error ? e.message : '認証に失敗しました'
  }
})
</script>

<template>
  <div class="callback-page">
    <p v-if="!error">認証中...</p>
    <div v-else>
      <p style="color: red;">{{ error }}</p>
      <router-link to="/login">ログインに戻る</router-link>
    </div>
  </div>
</template>

<style scoped>
.callback-page {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 80vh;
}
</style>
