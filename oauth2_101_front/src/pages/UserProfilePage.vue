<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { getUser, getToken, fetchMe, logout, redirectToGoogle } from '../services/auth'

const router = useRouter()
const user = ref(getUser())
const authenticated = ref(!!getToken())
const apiUser = ref<{ sub: string; email: string; name: string } | null>(null)
const error = ref('')

onMounted(async () => {
  if (!authenticated.value) return
  try {
    apiUser.value = await fetchMe()
  } catch (e) {
    // トークン期限切れ → ログアウトして再認証を促す
    if (e instanceof Error && e.message.includes('401')) {
      logout()
      authenticated.value = false
      user.value = null
      error.value = 'セッションが期限切れです。再度ログインしてください。'
    } else {
      error.value = e instanceof Error ? e.message : 'API呼び出しに失敗しました'
    }
  }
})

function handleLogout() {
  logout()
  router.replace({ name: 'home' })
}
</script>

<template>
  <div class="profile-page">
    <div class="profile-header">
      <button class="btn-back" @click="router.push({ name: 'home' })">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
          <polyline points="15 18 9 12 15 6" />
        </svg>
        問題一覧に戻る
      </button>
      <h1>ユーザー情報</h1>
    </div>

    <div v-if="user" class="user-card">
      <img v-if="user.picture" :src="user.picture" alt="avatar" class="avatar" />
      <div>
        <p class="user-name">{{ user.name }}</p>
        <p class="user-email">{{ user.email }}</p>
      </div>
    </div>

    <div v-if="apiUser" class="api-result">
      <h2>GET /api/user/me の結果</h2>
      <pre>{{ JSON.stringify(apiUser, null, 2) }}</pre>
    </div>

    <p v-if="error" class="error-text">{{ error }}</p>

    <div v-if="!authenticated" class="login-prompt">
      <p>ログインすると、ユーザー情報の確認ができます。</p>
      <button class="btn-primary" @click="redirectToGoogle">Googleでログイン</button>
    </div>

    <div v-if="authenticated" class="actions">
      <button class="btn-danger" @click="handleLogout">ログアウト</button>
    </div>
  </div>
</template>

<style scoped>
.profile-page {
  max-width: 600px;
  margin: 0 auto;
  padding: 2rem;
}

.profile-header {
  margin-bottom: 1.5rem;
}

.profile-header h1 {
  font-size: 1.375rem;
  font-weight: 700;
  color: #1a202c;
  margin: 1rem 0 0;
}

.btn-back {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  padding: 0.3rem 0.6rem;
  font-size: 0.75rem;
  border: 1px solid #e2e8f0;
  border-radius: 6px;
  background: #fff;
  color: #718096;
  cursor: pointer;
  transition: all 0.15s;
}

.btn-back:hover {
  background: #f7fafc;
  color: #4a5568;
}

.user-card {
  display: flex;
  align-items: center;
  gap: 1rem;
  padding: 1rem;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  margin-bottom: 1rem;
}

.avatar {
  width: 64px;
  height: 64px;
  border-radius: 50%;
}

.user-name {
  font-weight: 600;
  color: #1a202c;
  margin: 0 0 0.25rem;
}

.user-email {
  color: #718096;
  font-size: 0.875rem;
  margin: 0;
}

.api-result {
  margin: 1rem 0;
  padding: 1rem;
  background: #f7fafc;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
}

.api-result h2 {
  font-size: 0.875rem;
  font-weight: 600;
  color: #4a5568;
  margin: 0 0 0.5rem;
}

.api-result pre {
  text-align: left;
  font-size: 0.8125rem;
  margin: 0;
}

.error-text {
  color: #e53e3e;
}

.login-prompt {
  padding: 1.5rem;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  text-align: center;
  margin-bottom: 1rem;
}

.login-prompt p {
  color: #718096;
  margin: 0 0 1rem;
}

.btn-primary {
  padding: 0.5rem 1.25rem;
  font-size: 0.875rem;
  border: none;
  border-radius: 8px;
  background: #4f6ef7;
  color: #fff;
  cursor: pointer;
  transition: background 0.15s;
}

.btn-primary:hover {
  background: #3b5de7;
}

.actions {
  margin-top: 1rem;
}

.btn-danger {
  padding: 0.5rem 1.25rem;
  font-size: 0.875rem;
  border: 1px solid #fed7d7;
  border-radius: 8px;
  background: #fff;
  color: #e53e3e;
  cursor: pointer;
  transition: all 0.15s;
}

.btn-danger:hover {
  background: #fff5f5;
}
</style>
