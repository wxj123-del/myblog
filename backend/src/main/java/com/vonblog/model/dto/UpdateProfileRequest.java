package com.vonblog.model.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class UpdateProfileRequest {

    @Size(max = 30, message = "昵称最长 30 个字符")
    private String nickname;

    @Email(message = "邮箱格式不正确")
    private String email;

    @Size(max = 500, message = "头像 URL 过长")
    private String avatar;

    @Size(max = 200, message = "简介最长 200 个字符")
    private String bio;
}
