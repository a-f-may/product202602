# 課題1-1：Google OAuth2ログイン機能

## 基本情報

**課題レベル**: 初級
**想定時間**: 2-3時間
**前提知識**: 
- Javaの基礎
- Spring Bootの基本的な使い方
- Gitの基本操作

---

## 課題内容

### 要件

以下の機能を持つSpring Bootアプリケーションを作成してください：

1. **Googleアカウントでログインできる**
   - ユーザーがGoogleアカウントで認証できる機能

2. **ログイン後、ユーザー情報を表示**
   - ログイン成功後、ユーザーの名前とメールアドレスを画面に表示

3. **ログアウト機能**
   - ログアウトボタン/リンクを設置
   - ログアウト後、ログイン前の画面に戻る

---

### 成果物

以下をすべて提出してください：

1. **GitHubリポジトリ**
   - ソースコードを公開リポジトリにpush
   - リポジトリURLを提出

2. **README.md**
   - プロジェクトの説明
   - 環境構築手順
   - 起動方法
   - 使い方

3. **動作確認のスクリーンショット**
   - ログイン前の画面
   - ログイン後の画面（名前とメールアドレスが表示されている）

---

## 評価基準（100点満点）

### 1. 実際に動くか（40点）

#### 1-1. 基本機能（25点）
- [ ] **5点** - ローカル環境でアプリケーションが起動する
- [ ] **5点** - トップページに「Googleでログイン」ボタンまたはリンクが表示される
- [ ] **5点** - ボタンをクリックするとGoogleの認証画面にリダイレクトされる
- [ ] **5点** - Google認証後、アプリケーションに戻ってくる
- [ ] **5点** - ログイン後のページにユーザーの名前とメールアドレスが表示される

#### 1-2. ログアウト機能（10点）
- [ ] **5点** - ログアウトボタン/リンクが存在する
- [ ] **5点** - ログアウト後、ログイン前の画面に戻る

#### 1-3. エラーがない（5点）
- [ ] **3点** - コンソールに致命的なエラーが出ていない
- [ ] **2点** - ブラウザのコンソールにエラーが出ていない

---

### 2. コミット履歴が適切か（30点）

#### 2-1. コミット回数（10点）
- [ ] **10点** - 5回以上のコミットがある
- [ ] **5点** - 3-4回のコミットがある
- [ ] **0点** - 1-2回のコミット（一気にコミットしている）

#### 2-2. コミットの段階性（10点）

以下のような段階的なコミットがあるか：
- [ ] **2点** - プロジェクト初期化（Spring Initializr等）
- [ ] **2点** - 依存関係の追加
- [ ] **2点** - 設定ファイル（application.yml等）の追加/変更
- [ ] **2点** - コード実装（Controller、Config等）
- [ ] **2点** - 動作確認後の調整・修正

#### 2-3. コミットメッセージの質（10点）
- [ ] **10点** - 各コミットメッセージが具体的
  - 良い例：「Add Google OAuth2 configuration」「Fix redirect URI issue」
- [ ] **5点** - メッセージがあるが曖昧
  - 例：「update」「fix」「add file」
- [ ] **0点** - メッセージがない、または無意味
  - 例：「aaa」「test」「.」

---

### 3. 環境変数でシークレットを管理しているか（30点）

#### 3-1. Client Secret の管理（15点）
- [ ] **15点** - Client Secret が環境変数で管理されている
  - application.ymlで `${GOOGLE_CLIENT_SECRET}` のような形式
  - または application.properties で `${GOOGLE_CLIENT_SECRET}`
- [ ] **0点** - Client Secret がハードコードされている

#### 3-2. .gitignore の設定（10点）
- [ ] **10点** - `.gitignore` に以下が含まれている：
  - `application-local.yml` または `application-local.properties`（もし使用している場合）
  - `.env`（もし使用している場合）
  - その他の秘密情報を含むファイル
- [ ] **5点** - `.gitignore` はあるがSpring Boot用の設定が不完全
- [ ] **0点** - `.gitignore` がない、または秘密情報がコミットされている

#### 3-3. Git履歴のクリーンさ（5点）
- [ ] **5点** - Git履歴にClient Secretが一度も含まれていない
- [ ] **0点** - 過去のコミットにClient Secretが含まれている
  - 注意：後で削除しても履歴に残ります

---

## ボーナスポイント（最大+30点）

### ボーナス1：README.md の充実度（+10点）

以下の情報が含まれているか：
- [ ] **2点** - プロジェクトの概要説明
- [ ] **2点** - 必要な環境（Java バージョン、Maven/Gradleなど）
- [ ] **2点** - Google Developer Console での設定手順
- [ ] **2点** - 環境変数の設定方法
- [ ] **2点** - アプリケーションの起動方法

### ボーナス2：スクリーンショット（+5点）
- [ ] **2点** - ログイン前の画面
- [ ] **2点** - ログイン後の画面（名前とメールが表示されている）
- [ ] **1点** - その他参考になる画面

### ボーナス3：コードの品質（+10点）
- [ ] **3点** - 適切なパッケージ構成（controller, config等）
- [ ] **3点** - 不要なコード・コメントアウトがない
- [ ] **2点** - クラス名・メソッド名が適切
- [ ] **2点** - コードに最低限のコメントがある

### ボーナス4：問題意識（+5点）
- [ ] **5点** - README.mdまたは別ドキュメントに以下が記載されている：
  - 「困ったこと」
  - 「学んだこと」
  - 「次に改善したいこと」

---

## 合格ライン

- **60点以上**：合格（基本的な理解がある）
- **70点以上**：良好（実務で使えるレベル）
- **80点以上**：優秀（しっかり理解している）
- **90点以上**：excellent（ベストプラクティスを理解）

---

## 評価の根拠

### 評価ポイント1：実際に動くか
**根拠となる基準：**
- OAuth2.0 RFC 6749 仕様
- Spring Security OAuth2 公式ドキュメント
- Google OAuth2 実装ガイド
- プロダクション環境での最低要件

### 評価ポイント2：コミット履歴
**根拠となる基準：**
- Git Best Practices
- Conventional Commits 規約
- 実務での採用基準
- ポートフォリオ評価の観点

### 評価ポイント3：環境変数管理
**根拠となる基準：**
- OAuth2.0 セキュリティベストプラクティス
- OWASP Top 10
- The Twelve-Factor App
- Spring Boot公式ドキュメント
- CIS Benchmarks

詳細は別紙「評価基準の根拠」を参照してください。

---

## 提出方法

### 1. GitHubリポジトリの準備
```bash
# リポジトリ作成
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/your-username/oauth2-google-login.git
git push -u origin main
```

### 2. 提出内容
以下の情報を提出してください：
- GitHubリポジトリのURL
- （オプション）デプロイしたアプリのURL

### 3. 提出期限
課題開始から1週間以内を推奨

---

## ヒント

### Google Developer Console の設定

1. https://console.developers.google.com/ にアクセス
2. 新しいプロジェクトを作成
3. 「APIとサービス」→「認証情報」
4. 「認証情報を作成」→「OAuth クライアント ID」
5. アプリケーションの種類：「ウェブ アプリケーション」
6. 承認済みのリダイレクトURI：
   - `http://localhost:8080/login/oauth2/code/google`

### Spring Boot の依存関係
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-oauth2-client</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

### 環境変数の設定例（Mac/Linux）
```bash
export GOOGLE_CLIENT_ID="your-client-id"
export GOOGLE_CLIENT_SECRET="your-client-secret"
```

### 環境変数の設定例（Windows）
```cmd
set GOOGLE_CLIENT_ID=your-client-id
set GOOGLE_CLIENT_SECRET=your-client-secret
```

---

## よくある質問（FAQ）

### Q1: Google Developer Consoleの設定が分かりません
A: 公式ドキュメントを参照してください：
https://developers.google.com/identity/protocols/oauth2

### Q2: redirect_uri_mismatch エラーが出ます
A: Google Developer Consoleに登録したredirect_uriと、アプリケーションで使用しているredirect_uriが一致しているか確認してください。

### Q3: Client Secretを間違えてコミットしてしまいました
A: 以下の手順で対処してください：
1. Google Developer ConsoleでClient Secretを再生成
2. Git履歴から削除（`git filter-branch`または`BFG Repo-Cleaner`）
3. 新しいClient Secretで再設定

### Q4: 想定時間内に終わりません
A: 完璧を目指さず、まず動くものを作ることを優先してください。改善は後からできます。

---

## 参考資料

### 必読
- [Spring Security OAuth2 Login](https://docs.spring.io/spring-security/reference/servlet/oauth2/login/core.html)
- [Google OAuth2 Documentation](https://developers.google.com/identity/protocols/oauth2)
- [OAuth 2.0 RFC 6749](https://datatracker.ietf.org/doc/html/rfc6749)

### 推奨
- [The Twelve-Factor App](https://12factor.net/)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Git Best Practices](https://git-scm.com/book/en/v2)

---

## 注意事項

### セキュリティ
- Client SecretをGitHubに絶対にコミットしないでください
- 公開リポジトリに機密情報を含めないでください
- HTTPSを使用してください（本番環境では必須）

### 学習のポイント
- 完璧を目指さず、まず動かすことを優先
- エラーが出たら、ログを読む習慣をつける
- 困ったことや学んだことを記録する

### AI利用について
- ChatGPT等のAIツールの利用は認めますが：
  - コードをそのままコピペするのではなく、理解してから使う
  - 自分の言葉でREADMEを書く
  - コミット履歴は自然な流れにする
- 面接では「このコードはなぜこう書いたのか」を説明できる必要があります

---

## 課題完了後

### 自己評価
上記の評価基準に従って自己採点してください

### 改善
60点未満の項目があれば改善してください

### 次のステップ
- 課題1-2：複数プロバイダー対応
- 課題1-3：エラーハンドリング
- または、より高度な課題に挑戦

---

## 質問・サポート

課題について質問がある場合は：
1. まず公式ドキュメントを確認
2. Stack Overflowで検索
3. それでも解決しない場合は質問してください

---

**作成日**: 2025年2月6日
**課題ID**: OAuth2-101
**バージョン**: 1.0