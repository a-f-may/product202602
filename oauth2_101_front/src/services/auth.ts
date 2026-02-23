const API_BASE = import.meta.env.VITE_API_BASE as string
const GOOGLE_CLIENT_ID = import.meta.env.VITE_GOOGLE_CLIENT_ID as string
const REDIRECT_URI = import.meta.env.VITE_REDIRECT_URI as string

export interface AuthResponse {
  token: string
  email: string
  name: string
  picture: string
}

function generateState(): string {
  const array = new Uint8Array(32)
  crypto.getRandomValues(array)
  return Array.from(array, (b) => b.toString(16).padStart(2, '0')).join('')
}

export function redirectToGoogle() {
  const state = generateState()
  sessionStorage.setItem('oauth_state', state)

  const params = new URLSearchParams({
    client_id: GOOGLE_CLIENT_ID,
    redirect_uri: REDIRECT_URI,
    response_type: 'code',
    scope: 'openid email profile',
    state,
  })
  window.location.href = `https://accounts.google.com/o/oauth2/v2/auth?${params}`
}

export function verifyAndConsumeState(returnedState: string | null): boolean {
  const saved = sessionStorage.getItem('oauth_state')
  sessionStorage.removeItem('oauth_state')
  return saved !== null && saved === returnedState
}

export async function exchangeCode(code: string): Promise<AuthResponse> {
  const res = await fetch(`${API_BASE}/api/auth/google`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ code }),
  })
  if (!res.ok) {
    throw new Error(`Auth failed: ${res.status}`)
  }
  return res.json()
}

export interface Tag {
  id: number
  name: string
}

export interface Question {
  id: number
  categoryId: number
  groupId: number | null
  title: string
  bodyMd: string
  answerMd: string
  difficulty: number
  isPublished: boolean
  sortOrder: number
  createdAt: string
  updatedAt: string
  tags: Tag[]
}

export interface QuestionGroup {
  id: number
  title: string
  description: string | null
  tags: Tag[]
  questionCount: number
  firstQuestionId: number | null
}

export async function fetchQuestion(id: number): Promise<Question> {
  const res = await fetch(`${API_BASE}/api/questions/${id}`)
  if (!res.ok) {
    throw new Error(`Fetch question failed: ${res.status}`)
  }
  return res.json()
}

export async function fetchQuestions(groupId?: number): Promise<Question[]> {
  const url = groupId != null
    ? `${API_BASE}/api/questions?groupId=${groupId}`
    : `${API_BASE}/api/questions`
  const res = await fetch(url)
  if (!res.ok) {
    throw new Error(`Fetch questions failed: ${res.status}`)
  }
  return res.json()
}

export async function fetchGroups(tagId?: number): Promise<QuestionGroup[]> {
  const url = tagId != null
    ? `${API_BASE}/api/groups?tagId=${tagId}`
    : `${API_BASE}/api/groups`
  const res = await fetch(url)
  if (!res.ok) {
    throw new Error(`Fetch groups failed: ${res.status}`)
  }
  return res.json()
}

export async function fetchTags(): Promise<Tag[]> {
  const res = await fetch(`${API_BASE}/api/tags`)
  if (!res.ok) {
    throw new Error(`Fetch tags failed: ${res.status}`)
  }
  return res.json()
}

export async function fetchMe(): Promise<{ sub: string; email: string; name: string }> {
  const token = getToken()
  const headers: Record<string, string> = {}
  if (token) headers.Authorization = `Bearer ${token}`
  const res = await fetch(`${API_BASE}/api/user/me`, { headers })
  if (!res.ok) {
    throw new Error(`Fetch user failed: ${res.status}`)
  }
  return res.json()
}

export function saveAuth(auth: AuthResponse) {
  localStorage.setItem('token', auth.token)
  localStorage.setItem('user', JSON.stringify({ email: auth.email, name: auth.name, picture: auth.picture }))
}

export function getToken(): string | null {
  return localStorage.getItem('token')
}

export function getUser(): { email: string; name: string; picture: string } | null {
  const raw = localStorage.getItem('user')
  return raw ? JSON.parse(raw) : null
}

export function isAuthenticated(): boolean {
  return getToken() !== null
}

export function logout() {
  localStorage.removeItem('token')
  localStorage.removeItem('user')
}
