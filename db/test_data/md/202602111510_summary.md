# Vue.js (SPA) + Spring Boot (API) Google OAuth2 認証 実装まとめ

## 1. 全体フロー

```
SPA (Vue.js)                    Spring Boot API                         Google
    |                               |                                     |
    | 1. POST /api/auth/google      |                                     |
    |  { "code": "xxxx" }           |                                     |
    | -----------------------------> |                                     |
    |                               |                                     |
    |                    SecurityConfig @Order(1)                          |
    |                    /api/auth/** は permitAll()                       |
    |                    JWT なしで通過                                     |
    |                               |                                     |
    |                    AuthController                                    |
    |                    POST /api/auth/google                             |
    |                               |                                     |
    |                    GoogleAuthService                                 |
    |                               |  2. code + client_secret            |
    |                               | ----------------------------------> |
    |                               |  POST googleapis/token              |
    |                               | <---------------------------------- |
    |                               |  GoogleTokenResponse                |
    |                               |  (access_token, id_token)           |
    |                               |                                     |
    |                               |  3. access_token                    |
    |                               | ----------------------------------> |
    |                               |  GET googleapis/userinfo            |
    |                               | <---------------------------------- |
    |                               |  GoogleUserInfo                     |
    |                               |  (sub, email, name, picture)        |
    |                               |                                     |
    |                    JwtService                                        |
    |                    4. GoogleUserInfo の情報を                         |
    |                    クレームに詰めて自前 JWT 生成                      |
    |                    JwtConfig の JwtEncoder(HS256鍵)                  |
    |                               |                                     |
    |  5. AuthResponse              |                                     |
    |  { token, email, name,        |                                     |
    |    picture }                  |                                     |
    | <----------------------------- |                                     |
    |                               |                                     |
    |  6. GET /api/user/me          |                                     |
    |  Authorization: Bearer <jwt>  |                                     |
    | -----------------------------> |                                     |
    |                               |                                     |
    |                    SecurityConfig @Order(2)                          |
    |                    oauth2ResourceServer が                           |
    |                    Bearer JWT を検証                                  |
    |                    JwtConfig の JwtDecoder(同じ鍵)                   |
    |                               |                                     |
    |                    UserController                                    |
    |                    7. JWT のクレームから                               |
    |                    sub, email, name を返却                            |
    |                               |                                     |
    |  8. { sub, email, name }      |                                     |
    | <----------------------------- |                                     |
```

## 2. モジュール構成と役割

```
com.oauth2_101.oauth2_101
├── config/
│   ├── SecurityConfig.java   ... どのリクエストを通すか・止めるかの門番
│   └── JwtConfig.java        ... JWT の「鍵」を管理する金庫
├── controller/
│   ├── AuthController.java   ... フローの司令塔（認証の入口）
│   └── UserController.java   ... 認証済みユーザー向けの窓口
├── service/
│   ├── GoogleAuthService.java ... Google との通信係
│   └── JwtService.java       ... 自前 JWT の発行係
└── dto/
    ├── AuthRequest.java       ... SPA → API のリクエスト形式
    ├── AuthResponse.java      ... API → SPA のレスポンス形式
    ├── GoogleTokenResponse.java ... Google → API のトークン形式
    └── GoogleUserInfo.java    ... Google → API のユーザー情報形式
```

| モジュール | なぜ必要か |
|-----------|----------|
| SecurityConfig @Order(1) | `/api/auth/**` を JWT 検証なしで通すため。これがないと認証前のリクエストが全部 401 になる |
| SecurityConfig @Order(2) | それ以外のエンドポイントで Bearer JWT を自動検証するため。JwtDecoder を使って署名と有効期限をチェック |
| JwtConfig | JWT の署名・検証に使う同じ鍵を JwtEncoder と JwtDecoder の両方に提供するため。鍵が一致しないと生成した JWT を検証できない |
| GoogleAuthService | API サーバーだけが持つ client_secret を使って Google と安全に通信するため。SPA には秘密鍵を置けないのでここで行う |
| JwtService | Google のトークンをそのまま使わず、自前の JWT を発行するため。有効期限やクレームを自分で制御できる |
| AuthController | フロー全体をつなぐ司令塔。Google 通信 → JWT 発行 → レスポンス返却を1つのエンドポイントでまとめる |
| UserController | JWT が正しく機能していることを確認できる保護エンドポイント |
| DTO 4種 | SPA↔API、API↔Google 間のデータ形式を定義。JSON のフィールド名と Java のフィールド名を @JsonProperty でマッピング |

## 3. エンドポイント

| Method | Path | 認証 | 説明 |
|--------|------|------|------|
| POST | `/api/auth/google` | 不要 | SPA から認可コードを受け取り、JWT を返却 |
| GET | `/api/user/me` | Bearer JWT 必要 | JWT のクレームからユーザー情報を返却 |

## 4. 技術スタック

- Spring Boot 4.0.2 / Spring Security 7.0.2
- Java 17
- Maven
- JWT: Nimbus JOSE (spring-boot-starter-oauth2-resource-server 経由)
- HTTP Client: RestClient (Spring Framework 7.0.3)

## 5. 全ソースコード

### pom.xml (主要依存関係)

```xml
<dependencies>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-security</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-webmvc</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-oauth2-client</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
    </dependency>
</dependencies>
```

### application.yml

```yaml
spring:
  application:
    name: oauth2_101
  security:
    oauth2:
      client:
        registration:
          google:
            client-id: ${GOOGLE_CLIENT_ID}
            client-secret: ${GOOGLE_CLIENT_SECRET}

google:
  redirect-uri: ${GOOGLE_REDIRECT_URI:http://localhost:5173/auth/callback}

jwt:
  secret: ${JWT_SECRET:this-is-a-default-secret-key-for-dev-only-32chars!}
  expiration-ms: 3600000
```

### SecurityConfig.java

```java
package com.oauth2_101.oauth2_101.config;

import java.util.List;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    @Order(1)
    public SecurityFilterChain authFilterChain(HttpSecurity http) throws Exception {
        http
                .securityMatchers(matchers -> matchers.requestMatchers("/api/auth/**"))
                .cors(cors -> cors.configurationSource(corsConfigurationSource()))
                .csrf(csrf -> csrf.disable())
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth.anyRequest().permitAll());

        return http.build();
    }

    @Bean
    @Order(2)
    public SecurityFilterChain apiFilterChain(HttpSecurity http) throws Exception {
        http
                .cors(cors -> cors.configurationSource(corsConfigurationSource()))
                .csrf(csrf -> csrf.disable())
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
                .oauth2ResourceServer(oauth2 -> oauth2.jwt(jwt -> {}))
                .formLogin(form -> form.disable())
                .httpBasic(basic -> basic.disable());

        return http.build();
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOrigins(List.of("http://localhost:5173"));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(List.of("*"));
        config.setAllowCredentials(true);
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return source;
    }
}
```

### JwtConfig.java

```java
package com.oauth2_101.oauth2_101.config;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;

@Configuration
public class JwtConfig {

    @Value("${jwt.secret}")
    private String jwtSecret;

    @Bean
    public JwtEncoder jwtEncoder() {
        SecretKey key = new SecretKeySpec(jwtSecret.getBytes(), "HmacSHA256");
        return new NimbusJwtEncoder(new ImmutableSecret<>(key));
    }

    @Bean
    public JwtDecoder jwtDecoder() {
        SecretKey key = new SecretKeySpec(jwtSecret.getBytes(), "HmacSHA256");
        return NimbusJwtDecoder.withSecretKey(key).build();
    }
}
```

### AuthController.java

```java
package com.oauth2_101.oauth2_101.controller;

import com.oauth2_101.oauth2_101.dto.AuthRequest;
import com.oauth2_101.oauth2_101.dto.AuthResponse;
import com.oauth2_101.oauth2_101.dto.GoogleTokenResponse;
import com.oauth2_101.oauth2_101.dto.GoogleUserInfo;
import com.oauth2_101.oauth2_101.service.GoogleAuthService;
import com.oauth2_101.oauth2_101.service.JwtService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final GoogleAuthService googleAuthService;
    private final JwtService jwtService;

    public AuthController(GoogleAuthService googleAuthService, JwtService jwtService) {
        this.googleAuthService = googleAuthService;
        this.jwtService = jwtService;
    }

    @PostMapping("/google")
    public ResponseEntity<AuthResponse> authenticateWithGoogle(@RequestBody AuthRequest request) {
        // 1. 認可コードを Google のトークンに交換
        GoogleTokenResponse tokenResponse = googleAuthService.exchangeCodeForTokens(request.code());

        // 2. Google からユーザー情報を取得
        GoogleUserInfo userInfo = googleAuthService.getUserInfo(tokenResponse.accessToken());

        // 3. 自前の JWT を生成
        String jwt = jwtService.generateToken(userInfo.sub(), userInfo.email(), userInfo.name());

        // 4. JWT とユーザー情報を返却
        return ResponseEntity.ok(new AuthResponse(jwt, userInfo.email(), userInfo.name(), userInfo.picture()));
    }
}
```

### UserController.java

```java
package com.oauth2_101.oauth2_101.controller;

import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/user")
public class UserController {

    @GetMapping("/me")
    public ResponseEntity<Map<String, Object>> getCurrentUser(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(Map.of(
                "sub", jwt.getSubject(),
                "email", jwt.getClaimAsString("email"),
                "name", jwt.getClaimAsString("name")
        ));
    }
}
```

### GoogleAuthService.java

```java
package com.oauth2_101.oauth2_101.service;

import com.oauth2_101.oauth2_101.dto.GoogleTokenResponse;
import com.oauth2_101.oauth2_101.dto.GoogleUserInfo;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestClient;

@Service
public class GoogleAuthService {

    @Value("${spring.security.oauth2.client.registration.google.client-id}")
    private String clientId;

    @Value("${spring.security.oauth2.client.registration.google.client-secret}")
    private String clientSecret;

    @Value("${google.redirect-uri}")
    private String redirectUri;

    private final RestClient restClient = RestClient.create();

    public GoogleTokenResponse exchangeCodeForTokens(String authorizationCode) {
        MultiValueMap<String, String> params = new LinkedMultiValueMap<>();
        params.add("code", authorizationCode);
        params.add("client_id", clientId);
        params.add("client_secret", clientSecret);
        params.add("redirect_uri", redirectUri);
        params.add("grant_type", "authorization_code");

        return restClient.post()
                .uri("https://oauth2.googleapis.com/token")
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(params)
                .retrieve()
                .body(GoogleTokenResponse.class);
    }

    public GoogleUserInfo getUserInfo(String accessToken) {
        return restClient.get()
                .uri("https://www.googleapis.com/oauth2/v3/userinfo")
                .header("Authorization", "Bearer " + accessToken)
                .retrieve()
                .body(GoogleUserInfo.class);
    }
}
```

### JwtService.java

```java
package com.oauth2_101.oauth2_101.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Service
public class JwtService {

    private final JwtEncoder jwtEncoder;

    @Value("${jwt.expiration-ms:3600000}")
    private long expirationMs;

    public JwtService(JwtEncoder jwtEncoder) {
        this.jwtEncoder = jwtEncoder;
    }

    public String generateToken(String subject, String email, String name) {
        Instant now = Instant.now();
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer("oauth2-101")
                .subject(subject)
                .claim("email", email)
                .claim("name", name)
                .issuedAt(now)
                .expiresAt(now.plusMillis(expirationMs))
                .build();

        JwsHeader jwsHeader = JwsHeader.with(MacAlgorithm.HS256).build();
        return jwtEncoder.encode(JwtEncoderParameters.from(jwsHeader, claims)).getTokenValue();
    }
}
```

### AuthRequest.java

```java
package com.oauth2_101.oauth2_101.dto;

public record AuthRequest(String code) {
}
```

### AuthResponse.java

```java
package com.oauth2_101.oauth2_101.dto;

public record AuthResponse(
        String token,
        String email,
        String name,
        String picture
) {
}
```

### GoogleTokenResponse.java

```java
package com.oauth2_101.oauth2_101.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public record GoogleTokenResponse(
        @JsonProperty("access_token") String accessToken,
        @JsonProperty("id_token") String idToken,
        @JsonProperty("token_type") String tokenType,
        @JsonProperty("expires_in") int expiresIn,
        @JsonProperty("refresh_token") String refreshToken,
        @JsonProperty("scope") String scope
) {
}
```

### GoogleUserInfo.java

```java
package com.oauth2_101.oauth2_101.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public record GoogleUserInfo(
        String sub,
        String email,
        @JsonProperty("email_verified") boolean emailVerified,
        String name,
        String picture
) {
}
```

## 6. 実装中に発生したエラーと対処

### エラー1: RestClient.Builder の Bean が見つからない
- **原因**: Spring Boot 4.x の `spring-boot-starter-webmvc` では `RestClient.Builder` が自動構成されない
- **対処**: コンストラクタインジェクションをやめて `RestClient.create()` で直接生成

### エラー2: 401 Unauthorized (認証不要のエンドポイントが拒否される)
- **原因**: Spring Security 7 の OAuth2 Resource Server フィルターが `/api/auth/**` に対しても JWT を要求
- **対処**: SecurityFilterChain を2つに分離し、`@Order(1)` で `/api/auth/**` 専用チェーン（JWT 検証なし）、`@Order(2)` でそれ以外（JWT 検証あり）を設定

### エラー3: Malformed auth code
- **原因**: URL バーからコピーした認可コードが URL エンコードされたまま（`%2F` → `/`）
- **対処**: URL デコードしてから送信、またはシングルクォートで JSON を囲む

### エラー4: JwtEncodingException - Failed to select a JWK signing key
- **原因**: `NimbusJwtEncoder` に JWS アルゴリズムが指定されていない
- **対処**: `JwsHeader.with(MacAlgorithm.HS256).build()` を追加して HS256 を明示指定

### エラー5: invalid_grant: Bad Request
- **原因**: `redirect_uri` が認可コード取得時と一致していない、またはコードの期限切れ/再利用
- **対処**: Google Developer Console の承認済みリダイレクト URI と application.yml の `google.redirect-uri` を完全一致させる

## 7. SPA 側で必要な作業

### 1. Google 認可画面へリダイレクト
```
https://accounts.google.com/o/oauth2/v2/auth
  ?client_id=YOUR_GOOGLE_CLIENT_ID
  &redirect_uri=http://localhost:5173/auth/callback
  &response_type=code
  &scope=openid email profile
```

### 2. コールバックで認可コードを API に送信
```javascript
const code = new URLSearchParams(window.location.search).get('code');

const response = await fetch('http://localhost:8080/api/auth/google', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ code })
});

const { token, email, name, picture } = await response.json();
// token を localStorage 等に保存
```

### 3. 以降のリクエストに JWT を付与
```javascript
fetch('http://localhost:8080/api/user/me', {
  headers: { 'Authorization': `Bearer ${token}` }
});
```

### 4. Google Developer Console の設定
- 承認済みリダイレクト URI に `http://localhost:5173/auth/callback` を追加

## 8. 参考仕様・ドキュメント

| ドキュメント | URL |
|---|---|
| RFC 6749 - The OAuth 2.0 Authorization Framework | https://datatracker.ietf.org/doc/html/rfc6749 |
| RFC 7636 - PKCE | https://datatracker.ietf.org/doc/html/rfc7636 |
| OpenID Connect Core 1.0 | https://openid.net/specs/openid-connect-core-1_0.html |
| OAuth 2.0 for Browser-Based Apps (ドラフト) | https://datatracker.ietf.org/doc/html/draft-ietf-oauth-browser-based-apps |
| RFC 9700 - OAuth 2.0 Security BCP | https://datatracker.ietf.org/doc/rfc9700/ |
| Google OAuth 2.0 for Web Server Applications | https://developers.google.com/identity/protocols/oauth2/web-server |

## 9. 動作確認手順
### 1. ブラウザで Google 認可画面を開く
以下の URL をブラウザに貼り付けてください（YOUR_CLIENT_ID は実際の値に置換）：
https://accounts.google.com/o/oauth2/v2/auth?client_id=YOUR_CLIENT_ID&redirect_uri=http://localhost:5173/auth/callback&response_type=code&scope=openid%20email%20profile


### 2. Google でログイン・同意
ログイン後、http://localhost:5173/auth/callback?code=XXXX にリダイレクトされます。SPA がまだないので ページは表示されませんが、URL バーの code= の値をコピーしてください。

### 3. curl で API を叩く
curl -X POST http://localhost:8080/api/auth/google \
  -H "Content-Type: application/json" \
  -d "{\"code\": \"ここにコピーしたcode\"}"
成功すると以下のような JSON が返ります：


{
  "token": "eyJhbG...",
  "email": "you@gmail.com",
  "name": "Your Name",
  "picture": "https://..."
}

### 4. JWT で保護エンドポイントを確認
返却された token を使って：
curl http://localhost:8080/api/user/me \
  -H "Authorization: Bearer eyJhbG..."
ユーザー情報が返れば認証が正しく動作しています。
