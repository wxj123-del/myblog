package com.vonblog.service;

import com.vonblog.model.dto.ChangePasswordRequest;
import com.vonblog.model.dto.LoginRequest;
import com.vonblog.model.dto.RegisterRequest;
import com.vonblog.model.dto.UpdateProfileRequest;
import com.vonblog.model.vo.LoginVO;
import com.vonblog.model.vo.UserVO;

public interface UserService {

    LoginVO register(RegisterRequest request);
    LoginVO login(LoginRequest request);
    UserVO getProfile(Long userId);
    UserVO updateProfile(Long userId, UpdateProfileRequest request);
    void changePassword(Long userId, ChangePasswordRequest request);
    boolean checkUsername(String username);
    boolean checkEmail(String email);
}
