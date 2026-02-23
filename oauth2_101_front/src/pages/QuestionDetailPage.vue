<script setup lang="ts">
import { onMounted, ref, computed, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { marked } from 'marked'
import { fetchQuestions, fetchQuestion, type Question } from '../services/auth'

type Tab = 'question' | 'answer'

const route = useRoute()
const router = useRouter()

const questions = ref<Question[]>([])
const selectedQuestion = ref<Question | null>(null)
const currentGroupId = ref<number | null>(null)
const listError = ref('')
const detailError = ref('')
const listLoading = ref(true)
const detailLoading = ref(false)
const activeTab = ref<Tab>('question')
const searchTerm = ref('')

const difficultyLabel = (d: number) => ({ 1: '初級', 2: '中級', 3: '上級' })[d] ?? '?'

const renderedContent = computed(() => {
  if (!selectedQuestion.value) return ''
  const md = activeTab.value === 'question'
    ? selectedQuestion.value.bodyMd
    : selectedQuestion.value.answerMd
  return marked(md)
})

const filteredQuestions = computed(() => {
  return questions.value.filter(
    (q) =>
      searchTerm.value === '' ||
      q.title.toLowerCase().includes(searchTerm.value.toLowerCase())
  )
})

const selectedId = computed(() => {
  const id = route.params.id
  return id ? Number(id) : null
})

function selectQuestion(id: number) {
  if (selectedId.value === id) return
  router.replace({ name: 'question-detail', params: { id } })
}

async function loadGroupQuestions(groupId: number) {
  if (currentGroupId.value === groupId) return
  currentGroupId.value = groupId
  listLoading.value = true
  listError.value = ''
  try {
    questions.value = await fetchQuestions(groupId)
  } catch (e) {
    listError.value = e instanceof Error ? e.message : '問題一覧の取得に失敗しました'
  } finally {
    listLoading.value = false
  }
}

async function loadDetail(id: number) {
  detailLoading.value = true
  detailError.value = ''
  activeTab.value = 'question'
  try {
    const q = await fetchQuestion(id)
    selectedQuestion.value = q
    if (q.groupId != null) {
      loadGroupQuestions(q.groupId)
    }
  } catch (e) {
    detailError.value = e instanceof Error ? e.message : '問題の取得に失敗しました'
    selectedQuestion.value = null
  } finally {
    detailLoading.value = false
  }
}

watch(selectedId, (id) => {
  if (id) loadDetail(id)
})

onMounted(async () => {
  if (selectedId.value) {
    loadDetail(selectedId.value)
  } else {
    listLoading.value = false
  }
})
</script>

<template>
  <div class="layout">
    <!-- Sidebar -->
    <aside class="sidebar">
      <div class="sidebar-header">
        <div class="sidebar-title-row">
          <svg class="sidebar-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="16 18 22 12 16 6" />
            <polyline points="8 6 2 12 8 18" />
          </svg>
          <h1 class="sidebar-title">問題集</h1>
        </div>
        <button class="btn-back" @click="router.push({ name: 'home' })">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
            <polyline points="15 18 9 12 15 6" />
          </svg>
          一覧に戻る
        </button>
      </div>

      <div class="sidebar-search">
        <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
          <circle cx="11" cy="11" r="8" />
          <line x1="21" y1="21" x2="16.65" y2="16.65" />
        </svg>
        <input
          v-model="searchTerm"
          type="text"
          placeholder="検索..."
          class="search-input"
        />
      </div>

      <div class="sidebar-list">
        <p v-if="listLoading" class="sidebar-status">読み込み中...</p>
        <p v-else-if="listError" class="sidebar-status error">{{ listError }}</p>
        <template v-else>
          <button
            v-for="q in filteredQuestions"
            :key="q.id"
            :class="['question-item', { active: selectedId === q.id }]"
            @click="selectQuestion(q.id)"
          >
            <div class="item-top">
              <span class="item-id">#{{ q.sortOrder }}</span>
              <span :class="['badge', 'badge-' + q.difficulty]">{{ difficultyLabel(q.difficulty) }}</span>
            </div>
            <div class="item-title">{{ q.title }}</div>
            <div v-if="q.tags?.length" class="item-tags">
              <span v-for="tag in q.tags" :key="tag.id" class="item-tag">{{ tag.name }}</span>
            </div>
          </button>
          <p v-if="!filteredQuestions.length" class="sidebar-status">一致する問題がありません</p>
        </template>
      </div>
    </aside>

    <!-- Main Content -->
    <main class="content">
      <!-- No selection -->
      <div v-if="!selectedId" class="placeholder">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" width="48" height="48" class="placeholder-icon">
          <path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2" />
          <rect x="9" y="3" width="6" height="4" rx="1" />
          <line x1="9" y1="12" x2="15" y2="12" />
          <line x1="9" y1="16" x2="13" y2="16" />
        </svg>
        <p>左の一覧から問題を選択してください</p>
      </div>

      <!-- Loading -->
      <div v-else-if="detailLoading" class="placeholder">読み込み中...</div>

      <!-- Error -->
      <div v-else-if="detailError" class="placeholder error">{{ detailError }}</div>

      <!-- Detail -->
      <template v-else-if="selectedQuestion">
        <div class="content-header">
          <h2 class="content-title">{{ selectedQuestion.title }}</h2>
          <div v-if="selectedQuestion.tags?.length" class="content-tags">
            <span v-for="tag in selectedQuestion.tags" :key="tag.id" class="content-tag">
              {{ tag.name }}
            </span>
          </div>
          <div class="tab-bar">
            <button
              :class="['tab-btn', { active: activeTab === 'question' }]"
              @click="activeTab = 'question'"
            >
              問題
            </button>
            <button
              :class="['tab-btn', { active: activeTab === 'answer' }]"
              @click="activeTab = 'answer'"
            >
              回答
            </button>
          </div>
        </div>
        <div class="content-body">
          <div class="markdown-content" v-html="renderedContent"></div>
        </div>
      </template>
    </main>
  </div>
</template>

<style scoped>
/* ---- Layout ---- */
.layout {
  display: flex;
  height: 100vh;
  background: #f8f9fa;
}

/* ---- Sidebar ---- */
.sidebar {
  width: 320px;
  min-width: 320px;
  background: #fff;
  border-right: 1px solid #e2e8f0;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.sidebar-header {
  padding: 1rem 1rem 0.75rem;
  border-bottom: 1px solid #e2e8f0;
}

.sidebar-title-row {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin-bottom: 0.5rem;
}

.sidebar-icon {
  width: 22px;
  height: 22px;
  color: #4f6ef7;
}

.sidebar-title {
  font-size: 1.125rem;
  font-weight: 700;
  margin: 0;
  color: #1a202c;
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

/* ---- Sidebar Search ---- */
.sidebar-search {
  position: relative;
  padding: 0.75rem 1rem;
}

.search-icon {
  position: absolute;
  left: 1.625rem;
  top: 50%;
  transform: translateY(-50%);
  color: #a0aec0;
  pointer-events: none;
}

.search-input {
  width: 100%;
  padding: 0.5rem 0.75rem 0.5rem 2.25rem;
  font-size: 0.8125rem;
  border: 1px solid #e2e8f0;
  border-radius: 6px;
  background: #f7fafc;
  outline: none;
  transition: border-color 0.15s;
  box-sizing: border-box;
}

.search-input:focus {
  border-color: #4f6ef7;
  background: #fff;
  box-shadow: 0 0 0 3px rgba(79, 110, 247, 0.1);
}

/* ---- Sidebar List ---- */
.sidebar-list {
  flex: 1;
  overflow-y: auto;
  padding: 0.5rem;
}

.sidebar-status {
  text-align: center;
  padding: 2rem 1rem;
  font-size: 0.8125rem;
  color: #a0aec0;
  margin: 0;
}

.sidebar-status.error {
  color: #e53e3e;
}

.question-item {
  display: block;
  width: 100%;
  text-align: left;
  padding: 0.75rem;
  margin-bottom: 2px;
  border: 1px solid transparent;
  border-radius: 8px;
  background: transparent;
  cursor: pointer;
  transition: all 0.12s;
}

.question-item:hover {
  background: #f7fafc;
}

.question-item.active {
  background: #ebf0ff;
  border-color: #4f6ef7;
}

.item-top {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 0.25rem;
}

.item-id {
  font-size: 0.7rem;
  font-weight: 600;
  color: #a0aec0;
}

.item-title {
  font-size: 0.8125rem;
  font-weight: 500;
  color: #2d3748;
  line-height: 1.4;
}

.question-item.active .item-title {
  color: #2b4acb;
}

/* ---- Item Tags ---- */
.item-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 0.25rem;
  margin-top: 0.25rem;
}

.item-tag {
  padding: 0.0625rem 0.375rem;
  font-size: 0.625rem;
  font-weight: 500;
  border-radius: 3px;
  background: #edf2f7;
  color: #718096;
}

/* ---- Badge ---- */
.badge {
  display: inline-block;
  padding: 0.125rem 0.5rem;
  font-size: 0.6875rem;
  font-weight: 600;
  border-radius: 9999px;
}

.badge-1 { background: #c6f6d5; color: #276749; }
.badge-2 { background: #fefcbf; color: #975a16; }
.badge-3 { background: #fed7d7; color: #9b2c2c; }

/* ---- Main Content ---- */
.content {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.placeholder {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  color: #a0aec0;
  font-size: 0.95rem;
  gap: 1rem;
}

.placeholder.error {
  color: #e53e3e;
}

.placeholder-icon {
  color: #cbd5e0;
}

/* ---- Content Tags ---- */
.content-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 0.375rem;
  margin-bottom: 0.75rem;
}

.content-tag {
  padding: 0.125rem 0.5rem;
  font-size: 0.75rem;
  font-weight: 500;
  border-radius: 4px;
  background: #ebf0ff;
  color: #4f6ef7;
}

/* ---- Content Header ---- */
.content-header {
  padding: 1.25rem 2rem 0;
  background: #fff;
  border-bottom: 1px solid #e2e8f0;
}

.content-title {
  font-size: 1.25rem;
  font-weight: 700;
  margin: 0 0 1rem;
  color: #1a202c;
}

.tab-bar {
  display: flex;
  gap: 0;
}

.tab-btn {
  padding: 0.625rem 1.5rem;
  font-size: 0.875rem;
  font-weight: 500;
  border: none;
  background: transparent;
  color: #718096;
  cursor: pointer;
  border-bottom: 2px solid transparent;
  transition: all 0.15s;
  margin-bottom: -1px;
}

.tab-btn:hover {
  color: #4a5568;
}

.tab-btn.active {
  color: #4f6ef7;
  border-bottom-color: #4f6ef7;
}

/* ---- Content Body ---- */
.content-body {
  flex: 1;
  overflow-y: auto;
  padding: 2rem 3rem;
}

.markdown-content {
  max-width: 720px;
  margin: 0 auto;
  font-size: 0.9375rem;
  line-height: 1.8;
  color: #2d3748;
  word-break: break-word;
}

.markdown-content :deep(h1),
.markdown-content :deep(h2),
.markdown-content :deep(h3) {
  margin: 1.5rem 0 0.75rem;
  color: #1a202c;
}

.markdown-content :deep(h1) { font-size: 1.5rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 0.5rem; }
.markdown-content :deep(h2) { font-size: 1.25rem; }
.markdown-content :deep(h3) { font-size: 1.1rem; }

.markdown-content :deep(p) {
  margin: 0.75rem 0;
}

.markdown-content :deep(code) {
  background: #edf2f7;
  padding: 0.15rem 0.4rem;
  border-radius: 4px;
  font-size: 0.85em;
  font-family: 'Consolas', 'Monaco', monospace;
}

.markdown-content :deep(pre) {
  background: #1a202c;
  color: #e2e8f0;
  padding: 1rem 1.25rem;
  border-radius: 8px;
  overflow-x: auto;
  margin: 1rem 0;
}

.markdown-content :deep(pre code) {
  background: none;
  padding: 0;
  color: inherit;
}

.markdown-content :deep(ul),
.markdown-content :deep(ol) {
  padding-left: 1.5rem;
  margin: 0.75rem 0;
}

.markdown-content :deep(li) {
  margin: 0.25rem 0;
}

.markdown-content :deep(blockquote) {
  border-left: 3px solid #4f6ef7;
  padding: 0.5rem 1rem;
  margin: 1rem 0;
  background: #f7fafc;
  color: #4a5568;
}

.markdown-content :deep(table) {
  width: 100%;
  border-collapse: collapse;
  margin: 1rem 0;
}

.markdown-content :deep(th),
.markdown-content :deep(td) {
  border: 1px solid #e2e8f0;
  padding: 0.5rem 0.75rem;
  text-align: left;
}

.markdown-content :deep(th) {
  background: #f7fafc;
  font-weight: 600;
}

.markdown-content :deep(a) {
  color: #4f6ef7;
  text-decoration: none;
}

.markdown-content :deep(a:hover) {
  text-decoration: underline;
}

.markdown-content :deep(hr) {
  border: none;
  border-top: 1px solid #e2e8f0;
  margin: 1.5rem 0;
}

/* ---- Responsive ---- */
@media (max-width: 768px) {
  .layout {
    flex-direction: column;
    height: auto;
    min-height: 100vh;
  }

  .sidebar {
    width: 100%;
    min-width: 0;
    max-height: 40vh;
    border-right: none;
    border-bottom: 1px solid #e2e8f0;
  }

  .content-header {
    padding: 1rem 1rem 0;
  }

  .content-body {
    padding: 1rem;
  }
}
</style>
