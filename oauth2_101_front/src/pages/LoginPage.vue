<script setup lang="ts">
import { redirectToGoogle } from '../services/auth'
</script>

<template>
  <div class="login-page">
    <h1>OAuth2 101</h1>
    <p>Google アカウントでログインしてください</p>
    <button @click="redirectToGoogle()">Google でログイン</button>
  </div>
</template>

<style scoped>
.login-page {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 80vh;
}

button {
  padding: 12px 24px;
  font-size: 1rem;
  cursor: pointer;
}
</style>
