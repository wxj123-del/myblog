package com.vonblog.controller;

import com.vonblog.common.Result;
import com.vonblog.model.dto.LoginRequest;
import com.vonblog.model.dto.RegisterRequest;
import com.vonblog.model.vo.LoginVO;
import com.vonblog.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserService userService;

    /**
     * 用户注册
     */
    @PostMapping("/register")
    public Result<LoginVO> register(@Valid @RequestBody RegisterRequest request) {
        try {
            LoginVO loginVO = userService.register(request);
            return Result.ok(loginVO);
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }

    /**
     * 用户登录（支持用户名/邮箱）
     */
    @PostMapping("/login")
    public Result<LoginVO> login(@Valid @RequestBody LoginRequest request) {
        try {
            LoginVO loginVO = userService.login(request);
            return Result.ok(loginVO);
        } catch (RuntimeException e) {
            return Result.unauthorized(e.getMessage());
        }
    }

    /**
     * 检查用户名是否可用
     */
    @GetMapping("/check-username")
    public Result<Boolean> checkUsername(@RequestParam String username) {
        return Result.ok(userService.checkUsername(username));
    }

    /**
     * 检查邮箱是否可用
     */
    @GetMapping("/check-email")
    public Result<Boolean> checkEmail(@RequestParam String email) {
        return Result.ok(userService.checkEmail(email));
    }
}
