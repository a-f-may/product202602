import { createRouter, createWebHistory } from 'vue-router'
import LoginPage from '../pages/LoginPage.vue'
import CallbackPage from '../pages/CallbackPage.vue'
import QuestionsPage from '../pages/QuestionsPage.vue'
import QuestionDetailPage from '../pages/QuestionDetailPage.vue'
import UserProfilePage from '../pages/UserProfilePage.vue'
const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', name: 'home', component: QuestionsPage },
    { path: '/login', name: 'login', component: LoginPage },
    { path: '/auth/callback', name: 'callback', component: CallbackPage },
    { path: '/questions', name: 'questions', component: QuestionsPage },
    { path: '/questions/:id', name: 'question-detail', component: QuestionDetailPage },
    { path: '/profile', name: 'profile', component: UserProfilePage },
  ],
})

export default router
