-- ============================================
-- テストデータ INSERT (MySQL)
-- 実行前提: questions_ddl.sql でテーブル作成済み
-- 既存データがあっても再投入できるよう DELETE 付き
-- ============================================

-- FK チェックを一時無効化して全テーブルをクリア
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE user_progress;
TRUNCATE TABLE question_group_tags;
TRUNCATE TABLE question_tags;
TRUNCATE TABLE questions;
TRUNCATE TABLE question_groups;
TRUNCATE TABLE tags;
TRUNCATE TABLE categories;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS = 1;

-- --------------------------------------------
-- categories（親カテゴリ → 子カテゴリの順で INSERT）
-- parent_id は自己参照FK のため親を先に入れる
-- --------------------------------------------
INSERT INTO categories (id, name, parent_id, sort_order) VALUES
(1, 'OAuth2',          NULL, 1),
(2, 'Spring Security', NULL, 2),
(3, 'Vue.js',          NULL, 3),
(4, 'JWT',             NULL, 4),
(5, '認可コードフロー', 1,   1),
(6, 'セキュリティ対策', 1,   2),
(7, 'Spring Boot連携', 2,   1),
(8, 'Java基礎',        NULL, 5);

-- --------------------------------------------
-- tags
-- --------------------------------------------
INSERT INTO tags (id, name) VALUES
(1,  'OAuth2'),
(2,  'Google'),
(3,  'JWT'),
(4,  'CORS'),
(5,  'RestClient'),
(6,  'PKCE'),
(7,  'state'),
(8,  'CSRF'),
(9,  'Spring Boot'),
(10, 'SPA'),
(11, 'redirect_uri'),
(12, 'client_secret'),
(13, 'nonce'),
(14, 'HTTP/2'),
(15, 'SecurityFilterChain'),
(16, 'Java'),
(17, 'OOP'),
(18, 'Collection'),
(19, 'Stream API'),
(20, '例外処理'),
(21, 'マルチスレッド'),
(22, 'ジェネリクス'),
(23, 'record'),
(24, 'Optional');

-- --------------------------------------------
-- question_groups
-- --------------------------------------------
INSERT INTO question_groups (id, title, description) VALUES
(1, 'Spring + OIDC', 'Spring Boot で Google OAuth2 認証を実装する過程で学ぶ問題集'),
(2, 'Java 基礎',     'Java の基本文法・OOP・コレクション・例外処理などを学ぶ問題集');

-- --------------------------------------------
-- questions
-- difficulty: 1=易, 2=普, 3=難
-- is_published: TRUE=公開, FALSE=下書き
-- group_id: 問題グループ
-- sort_order: グループ内の表示順
-- --------------------------------------------
INSERT INTO questions (id, category_id, group_id, title, body_md, answer_md, difficulty, is_published, sort_order) VALUES
(1,  5, 1, '認可コードフローの全体像',           'OAuth2 認可コードフローの登場人物と通信の流れを説明してください。',           '省略', 2, TRUE,  1),
(2,  2, 1, 'SecurityFilterChainの分離',          '@Order(1) と @Order(2) で FilterChain を分ける理由を説明してください。',     '省略', 2, TRUE,  2),
(3,  6, 1, 'state パラメータの役割',              'OAuth2 の state パラメータがない場合に可能になる攻撃を説明してください。',    '省略', 2, TRUE,  3),
(4,  6, 1, 'client_secret の管理',               'client_secret を SPA に埋め込んではいけない理由を説明してください。',        '省略', 1, TRUE,  4),
(5,  4, 1, '自前JWTを発行する理由',              'Google の access_token を使わず自前 JWT を発行する理由を2つ挙げてください。', '省略', 2, TRUE,  5),
(6,  7, 1, 'RestClient の Connection reset',     'RestClient で Connection reset が起きる原因と対策を説明してください。',      '省略', 3, TRUE,  6),
(7,  2, 1, 'CORS の設定',                        'SPA + API 構成で CORS 設定が必要な理由を説明してください。',                 '省略', 1, TRUE,  7),
(8,  5, 1, 'redirect_uri 不一致エラー',           'redirect_uri_mismatch エラーの原因と、完全一致が要求される理由は？',         '省略', 1, TRUE,  8),
(9,  6, 1, 'PKCE の要否',                        'PKCE が防ぐ攻撃と、client_secret がある場合の優先度を説明してください。',    '省略', 3, TRUE,  9),
(10, 6, 1, 'nonce パラメータの要否',              'Authorization Code Flow で nonce が OPTIONAL な理由を説明してください。',     '省略', 2, TRUE,  10),
(11, 3, 1, 'Vue Router のナビゲーションガード',   'ログイン済みかどうかでルートを制御する方法を説明してください。',              '省略', 2, FALSE, 11),
(12, 4, 1, 'JWT の有効期限切れハンドリング',       'JWT 期限切れ時に SPA 側でどう対処すべきか説明してください。',                '省略', 2, FALSE, 12),
(13, 8, 2, 'クラスとオブジェクトの違い',           'Java における「クラス」と「オブジェクト（インスタンス）」の違いを説明してください。',                                       '省略', 1, TRUE,  1),
(14, 8, 2, 'インターフェースと抽象クラスの使い分け', 'interface と abstract class はそれぞれどんな場面で使うべきか、違いと使い分けを説明してください。',                          '省略', 2, TRUE,  2),
(15, 8, 2, 'equals と hashCode の契約',            'equals() をオーバーライドするとき hashCode() も一緒にオーバーライドしなければならない理由を説明してください。',             '省略', 2, TRUE,  3),
(16, 8, 2, 'チェック例外と非チェック例外',           'checked exception と unchecked exception の違い、およびそれぞれの使いどころを説明してください。',                          '省略', 1, TRUE,  4),
(17, 8, 2, 'List / Set / Map の特徴',              'List, Set, Map の違いと、代表的な実装クラス（ArrayList, HashSet, HashMap など）の特徴を説明してください。',                  '省略', 1, TRUE,  5),
(18, 8, 2, 'Stream API の基本操作',                'Stream の filter, map, collect を使って「リストから偶数だけ抽出して2倍にした新しいリストを作る」コードを書いてください。',     '省略', 2, TRUE,  6),
(19, 8, 2, 'Optional の正しい使い方',              'Optional を戻り値に使う理由と、get() を直接呼ぶべきでない理由を説明してください。',                                         '省略', 2, TRUE,  7),
(20, 8, 2, 'ジェネリクスの型安全',                 'ジェネリクスが無い場合に起こる ClassCastException の問題と、ジェネリクスによる解決を説明してください。',                      '省略', 2, TRUE,  8),
(21, 8, 2, 'record クラスの特徴',                  'Java 16 で正式導入された record の特徴と、通常のクラスとの違いを説明してください。',                                        '省略', 1, TRUE,  9),
(22, 8, 2, 'スレッドセーフとsynchronized',          '複数スレッドから共有変数にアクセスすると何が起こるか、synchronized でどう防ぐかを説明してください。',                         '省略', 3, TRUE,  10);

-- --------------------------------------------
-- question_tags（多対多）
-- --------------------------------------------
INSERT INTO question_tags (question_id, tag_id) VALUES
(1,  1), (1,  2), (1,  5), (1, 12),
(2,  9), (2, 15),
(3,  1), (3,  7), (3,  8), (3, 10),
(4,  1), (4, 12),
(5,  3), (5,  9),
(6,  5), (6,  9), (6, 14),
(7,  4), (7,  9), (7, 10),
(8,  1), (8,  2), (8, 11),
(9,  1), (9,  6), (9,  8), (9, 12),
(10, 1), (10, 13),
(11, 10),
(12, 3), (12, 10),
(13, 16), (13, 17),
(14, 16), (14, 17),
(15, 16), (15, 17),
(16, 16), (16, 20),
(17, 16), (17, 18),
(18, 16), (18, 19),
(19, 16), (19, 24),
(20, 16), (20, 22),
(21, 16), (21, 23),
(22, 16), (22, 21);

-- --------------------------------------------
-- question_group_tags（グループ × タグ）
-- グループ1に全タグを紐づけ
-- --------------------------------------------
INSERT INTO question_group_tags (group_id, tag_id) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),
(1, 6), (1, 7), (1, 8), (1, 9), (1, 10),
(1, 11), (1, 12), (1, 13), (1, 14), (1, 15),
(2, 16), (2, 17), (2, 18), (2, 19), (2, 20),
(2, 21), (2, 22), (2, 23), (2, 24);

-- --------------------------------------------
-- users
-- google_sub: Google の sub (一意識別子)
-- picture: NULL 許容
-- --------------------------------------------
INSERT INTO users (id, google_sub, email, name, picture) VALUES
(1, '110000000000000000001', 'taro@example.com',   'テスト太郎', 'https://example.com/taro.png'),
(2, '110000000000000000002', 'hanako@example.com', 'テスト花子', NULL);

-- --------------------------------------------
-- user_progress
-- is_correct: TRUE=正解, FALSE=不正解
-- 同じ question_id に複数回答あり（リトライ）
-- --------------------------------------------
INSERT INTO user_progress (user_id, question_id, is_correct, answered_at) VALUES
(1, 1, TRUE,  '2026-02-10 10:00:00'),
(1, 2, FALSE, '2026-02-10 10:05:00'),
(1, 2, TRUE,  '2026-02-10 10:10:00'),
(1, 3, TRUE,  '2026-02-11 09:00:00'),
(1, 4, TRUE,  '2026-02-11 09:05:00'),
(1, 5, FALSE, '2026-02-11 09:10:00'),
(1, 7, TRUE,  '2026-02-12 10:00:00'),
(2, 1, TRUE,  '2026-02-13 14:00:00'),
(2, 3, FALSE, '2026-02-13 14:05:00'),
(2, 6, TRUE,  '2026-02-13 14:10:00');
