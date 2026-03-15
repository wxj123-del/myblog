package com.vonblog.controller;

import com.vonblog.common.Result;
import com.vonblog.model.dto.ChangePasswordRequest;
import com.vonblog.model.dto.UpdateProfileRequest;
import com.vonblog.model.vo.UserVO;
import com.vonblog.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/user")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    /**
     * 获取当前用户信息
     */
    @GetMapping("/profile")
    public Result<UserVO> getProfile(Authentication authentication) {
        Long userId = (Long) authentication.getCredentials();
        return Result.ok(userService.getProfile(userId));
    }

    /**
     * 更新个人资料
     */
    @PutMapping("/profile")
    public Result<UserVO> updateProfile(
            Authentication authentication,
            @Valid @RequestBody UpdateProfileRequest request) {
        Long userId = (Long) authentication.getCredentials();
        try {
            return Result.ok(userService.updateProfile(userId, request));
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }

    /**
     * 修改密码
     */
    @PutMapping("/password")
    public Result<Void> changePassword(
            Authentication authentication,
            @Valid @RequestBody ChangePasswordRequest request) {
        Long userId = (Long) authentication.getCredentials();
        try {
            userService.changePassword(userId, request);
            return Result.ok();
        } catch (RuntimeException e) {
            return Result.error(400, e.getMessage());
        }
    }
}
