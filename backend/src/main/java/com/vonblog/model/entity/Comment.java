package com.vonblog.model.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

@Entity
@Table(name = "comments")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Comment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String content;

    /**
     * 登录用户ID（可选，游客评论为null）
     */
    private Long userId;

    /**
     * 昵称（游客手填，登录用户自动填充）
     */
    @Column(nullable = false, length = 50)
    private String nickname;

    @Column(length = 100)
    private String email;

    @Column(length = 500)
    private String avatar;

    /**
     * 关联文章ID，留言板时为 null
     */
    private Long articleId;

    /**
     * 是否是留言板留言
     */
    @Column(nullable = false)
    @Builder.Default
    private Boolean isGuestbook = false;

    /**
     * 父评论ID，用于回复功能
     */
    private Long parentId;

    /**
     * 被回复人昵称
     */
    @Column(length = 50)
    private String replyToNickname;

    @Column(length = 50)
    private String ip;

    @Column(nullable = false)
    @Builder.Default
    private Boolean approved = true;

    @CreationTimestamp
    private LocalDateTime createdAt;
}
