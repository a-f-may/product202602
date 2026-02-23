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
