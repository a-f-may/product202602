<script setup lang="ts">
import { onMounted, ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { fetchGroups, fetchTags, getUser, type QuestionGroup, type Tag } from '../services/auth'

const router = useRouter()
const user = ref(getUser())
const groups = ref<QuestionGroup[]>([])
const tags = ref<Tag[]>([])
const selectedTagId = ref<number | null>(null)
const error = ref('')
const loading = ref(true)

const searchTerm = ref('')

const filteredGroups = computed(() => {
  return groups.value.filter((g) => {
    return (
      searchTerm.value === '' ||
      g.title.toLowerCase().includes(searchTerm.value.toLowerCase())
    )
  })
})

function openGroup(group: QuestionGroup) {
  if (group.firstQuestionId != null) {
    router.push({ name: 'question-detail', params: { id: group.firstQuestionId } })
  }
}

async function selectTag(tagId: number | null) {
  selectedTagId.value = tagId
  loading.value = true
  error.value = ''
  try {
    groups.value = await fetchGroups(tagId ?? undefined)
  } catch (e) {
    error.value = e instanceof Error ? e.message : 'グループ一覧の取得に失敗しました'
  } finally {
    loading.value = false
  }
}

onMounted(async () => {
  try {
    const [g, t] = await Promise.all([fetchGroups(), fetchTags()])
    groups.value = g
    tags.value = t
  } catch (e) {
    error.value = e instanceof Error ? e.message : 'グループ一覧の取得に失敗しました'
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <div class="page">
    <!-- Header -->
    <header class="sticky-header">
      <div class="header-inner">
        <div class="header-left">
          <svg class="header-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="16 18 22 12 16 6" />
            <polyline points="8 6 2 12 8 18" />
          </svg>
          <h1 class="header-title">問題集</h1>
        </div>
        <div class="header-right">
          <button class="avatar-btn" @click="router.push({ name: 'profile' })" title="ユーザー情報">
            <img v-if="user?.picture" :src="user.picture" alt="avatar" class="header-avatar" />
            <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="22" height="22" class="default-avatar-icon">
              <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" />
              <circle cx="12" cy="7" r="4" />
            </svg>
          </button>
        </div>
      </div>
    </header>

    <!-- Main -->
    <main class="main">
      <div class="summary">
        <h2>問題グループ</h2>
        <p v-if="!loading && !error" class="count">{{ filteredGroups.length }}件のグループが見つかりました</p>
      </div>

      <!-- Tag Pills -->
      <div class="tag-pills">
        <button
          :class="['tag-pill', { active: selectedTagId === null }]"
          @click="selectTag(null)"
        >
          All
        </button>
        <button
          v-for="tag in tags"
          :key="tag.id"
          :class="['tag-pill', { active: selectedTagId === tag.id }]"
          @click="selectTag(tag.id)"
        >
          {{ tag.name }}
        </button>
      </div>

      <!-- Search -->
      <div class="filter-bar">
        <div class="search-wrapper">
          <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18">
            <circle cx="11" cy="11" r="8" />
            <line x1="21" y1="21" x2="16.65" y2="16.65" />
          </svg>
          <input
            v-model="searchTerm"
            type="text"
            placeholder="グループを検索..."
            class="search-input"
          />
        </div>
      </div>

      <!-- Loading / Error -->
      <div v-if="loading" class="status">読み込み中...</div>
      <div v-else-if="error" class="status error">{{ error }}</div>

      <!-- Group Cards -->
      <div v-else-if="filteredGroups.length" class="card-grid">
        <div v-for="g in filteredGroups" :key="g.id" class="card" @click="openGroup(g)">
          <h3 class="card-title">{{ g.title }}</h3>
          <p v-if="g.description" class="card-body">{{ g.description }}</p>
          <div v-if="g.tags?.length" class="card-tags">
            <span v-for="tag in g.tags" :key="tag.id" class="card-tag">{{ tag.name }}</span>
          </div>
          <div class="card-footer">
            <span class="question-count">{{ g.questionCount }}問</span>
          </div>
        </div>
      </div>

      <div v-else class="status">条件に一致するグループがありません。</div>
    </main>
  </div>
</template>

<style scoped>
/* ---- Base ---- */
.page {
  min-height: 100vh;
  background: #f8f9fa;
}

/* ---- Sticky Header ---- */
.sticky-header {
  position: sticky;
  top: 0;
  z-index: 10;
  background: #fff;
  border-bottom: 1px solid #e2e8f0;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.06);
}

.header-inner {
  max-width: 1120px;
  margin: 0 auto;
  padding: 0.875rem 1.5rem;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 0.75rem;
}

.header-icon {
  width: 28px;
  height: 28px;
  color: #4f6ef7;
}

.header-title {
  font-size: 1.375rem;
  font-weight: 700;
  margin: 0;
  color: #1a202c;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 1rem;
}

/* ---- Avatar Button ---- */
.avatar-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 36px;
  height: 36px;
  padding: 0;
  border: 2px solid #e2e8f0;
  border-radius: 50%;
  background: #f7fafc;
  cursor: pointer;
  overflow: hidden;
  transition: border-color 0.15s, box-shadow 0.15s;
}

.avatar-btn:hover {
  border-color: #4f6ef7;
  box-shadow: 0 0 0 3px rgba(79, 110, 247, 0.1);
}

.header-avatar {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.default-avatar-icon {
  color: #a0aec0;
}

/* ---- Main ---- */
.main {
  max-width: 1120px;
  margin: 0 auto;
  padding: 2rem 1.5rem;
}

.summary {
  margin-bottom: 1.25rem;
}

.summary h2 {
  font-size: 1.25rem;
  font-weight: 600;
  margin: 0 0 0.25rem;
  color: #1a202c;
}

.count {
  margin: 0;
  font-size: 0.875rem;
  color: #718096;
}

/* ---- Tag Pills ---- */
.tag-pills {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
  margin-bottom: 1.25rem;
}

.tag-pill {
  padding: 0.375rem 0.875rem;
  font-size: 0.8125rem;
  font-weight: 500;
  border: 1px solid #e2e8f0;
  border-radius: 9999px;
  background: #fff;
  color: #4a5568;
  cursor: pointer;
  transition: all 0.15s;
  white-space: nowrap;
}

.tag-pill:hover {
  border-color: #4f6ef7;
  color: #4f6ef7;
}

.tag-pill.active {
  background: #4f6ef7;
  border-color: #4f6ef7;
  color: #fff;
}

/* ---- Filter Bar ---- */
.filter-bar {
  display: flex;
  gap: 0.75rem;
  margin-bottom: 1.5rem;
}

.search-wrapper {
  position: relative;
  flex: 1;
}

.search-icon {
  position: absolute;
  left: 12px;
  top: 50%;
  transform: translateY(-50%);
  color: #a0aec0;
  pointer-events: none;
}

.search-input {
  width: 100%;
  padding: 0.625rem 0.75rem 0.625rem 2.5rem;
  font-size: 0.875rem;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  background: #fff;
  outline: none;
  transition: border-color 0.15s;
  box-sizing: border-box;
}

.search-input:focus {
  border-color: #4f6ef7;
  box-shadow: 0 0 0 3px rgba(79, 110, 247, 0.1);
}

/* ---- Status ---- */
.status {
  text-align: center;
  padding: 3rem 1rem;
  color: #718096;
  font-size: 0.95rem;
}

.status.error {
  color: #e53e3e;
}

/* ---- Card Grid ---- */
.card-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
  gap: 1rem;
}

.card {
  background: #fff;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  padding: 1.25rem;
  transition: box-shadow 0.15s, transform 0.15s;
  cursor: pointer;
}

.card:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
  transform: translateY(-2px);
}

.card-title {
  font-size: 1.125rem;
  font-weight: 600;
  margin: 0 0 0.5rem;
  color: #1a202c;
}

.card-body {
  font-size: 0.85rem;
  color: #718096;
  margin: 0 0 1rem;
  line-height: 1.5;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.card-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 0.375rem;
  margin-bottom: 0.75rem;
}

.card-tag {
  padding: 0.125rem 0.5rem;
  font-size: 0.6875rem;
  font-weight: 500;
  border-radius: 4px;
  background: #edf2f7;
  color: #4a5568;
}

.card-footer {
  display: flex;
  justify-content: flex-end;
}

.question-count {
  font-size: 0.8rem;
  font-weight: 600;
  color: #4f6ef7;
}

/* ---- Responsive ---- */
@media (max-width: 640px) {
  .filter-bar {
    flex-direction: column;
  }

  .card-grid {
    grid-template-columns: 1fr;
  }

  .header-inner {
    flex-direction: column;
    gap: 0.75rem;
    align-items: flex-start;
  }
}
</style>
