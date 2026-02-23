-- ============================================
-- 問題管理テーブル DDL (MySQL)
-- 既存テーブルがあっても再作成できるよう DROP 付き
-- ============================================

-- FK 依存の逆順で DROP
DROP TABLE IF EXISTS user_progress;
DROP TABLE IF EXISTS question_group_tags;
DROP TABLE IF EXISTS question_tags;
DROP TABLE IF EXISTS questions;
DROP TABLE IF EXISTS question_groups;
DROP TABLE IF EXISTS tags;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

-- カテゴリ (例: OAuth2, Spring Security, Vue.js)
CREATE TABLE categories (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    parent_id  BIGINT       NULL,
    sort_order INT          NOT NULL DEFAULT 0,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (parent_id) REFERENCES categories(id),
    UNIQUE KEY uk_categories_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 問題グループ
CREATE TABLE question_groups (
    id          BIGINT       NOT NULL AUTO_INCREMENT,
    title       VARCHAR(255) NOT NULL,
    description TEXT         NULL,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 問題
CREATE TABLE questions (
    id            BIGINT        NOT NULL AUTO_INCREMENT,
    category_id   BIGINT        NOT NULL,
    group_id      BIGINT        NULL,
    title         VARCHAR(255)  NOT NULL,
    body_md       TEXT          NOT NULL COMMENT '問題文 (Markdown)',
    answer_md     TEXT          NOT NULL COMMENT '回答 (Markdown)',
    difficulty    TINYINT       NOT NULL DEFAULT 1 COMMENT '1:易 2:普 3:難',
    is_published  BOOLEAN       NOT NULL DEFAULT FALSE,
    sort_order    INT           NOT NULL DEFAULT 0,
    created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (group_id)    REFERENCES question_groups(id),
    INDEX idx_questions_category (category_id),
    INDEX idx_questions_group (group_id),
    INDEX idx_questions_difficulty (difficulty)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- タグ (例: JWT, CORS, RestClient)
CREATE TABLE tags (
    id   BIGINT       NOT NULL AUTO_INCREMENT,
    name VARCHAR(50)  NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_tags_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 問題 × タグ (多対多)
CREATE TABLE question_tags (
    question_id BIGINT NOT NULL,
    tag_id      BIGINT NOT NULL,
    PRIMARY KEY (question_id, tag_id),
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id)      REFERENCES tags(id)      ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 問題グループ × タグ (多対多)
CREATE TABLE question_group_tags (
    group_id BIGINT NOT NULL,
    tag_id   BIGINT NOT NULL,
    PRIMARY KEY (group_id, tag_id),
    FOREIGN KEY (group_id) REFERENCES question_groups(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id)   REFERENCES tags(id)             ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ユーザー (Google OAuth2 で認証済みのユーザー)
CREATE TABLE users (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    google_sub VARCHAR(255) NOT NULL COMMENT 'Google の sub (一意識別子)',
    email      VARCHAR(255) NOT NULL,
    name       VARCHAR(255) NOT NULL,
    picture    VARCHAR(512) NULL,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_users_google_sub (google_sub)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 学習進捗 (問題ごとの正解/不正解の記録)
CREATE TABLE user_progress (
    id          BIGINT    NOT NULL AUTO_INCREMENT,
    user_id     BIGINT    NOT NULL,
    question_id BIGINT    NOT NULL,
    is_correct  BOOLEAN   NOT NULL COMMENT 'TRUE:正解 FALSE:不正解',
    answered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id)     REFERENCES users(id)     ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE,
    INDEX idx_progress_user (user_id),
    INDEX idx_progress_user_question (user_id, question_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
