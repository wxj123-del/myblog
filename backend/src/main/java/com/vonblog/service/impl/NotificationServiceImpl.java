package com.vonblog.service.impl;

import com.vonblog.model.entity.Comment;
import com.vonblog.service.NotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

@Slf4j
@Service
@RequiredArgsConstructor
public class NotificationServiceImpl implements NotificationService {

    private final JavaMailSender mailSender;

    @Value("${spring.mail.username}")
    private String fromEmail;

    @Value("${blog.admin.email}")
    private String adminEmail;

    @Value("${blog.notification.enabled}")
    private boolean notificationEnabled;

    @Override
    @Async
    public void notifyNewComment(Comment comment) {
        if (!notificationEnabled) return;

        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setFrom(fromEmail);
            message.setTo(adminEmail);
            message.setSubject("[VON's Blog] 新评论通知");
            message.setText(String.format(
                "收到新%s：\n\n昵称：%s\n内容：%s\n时间：%s",
                comment.getIsGuestbook() ? "留言" : "评论",
                comment.getNickname(),
                comment.getContent(),
                comment.getCreatedAt()
            ));
            mailSender.send(message);
            log.info("新评论通知邮件已发送");
        } catch (Exception e) {
            log.error("发送通知邮件失败: {}", e.getMessage());
        }
    }

    @Override
    @Async
    public void notifyReply(Comment reply, Comment parent) {
        if (!notificationEnabled || parent.getEmail() == null) return;

        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setFrom(fromEmail);
            message.setTo(parent.getEmail());
            message.setSubject("[VON's Blog] 你的评论收到了回复");
            message.setText(String.format(
                "Hi %s，\n\n你的评论「%s」收到了 %s 的回复：\n\n%s\n\n— VON's Blog",
                parent.getNickname(),
                parent.getContent().length() > 50
                    ? parent.getContent().substring(0, 50) + "..."
                    : parent.getContent(),
                reply.getNickname(),
                reply.getContent()
            ));
            mailSender.send(message);
            log.info("回复通知邮件已发送至: {}", parent.getEmail());
        } catch (Exception e) {
            log.error("发送回复通知邮件失败: {}", e.getMessage());
        }
    }
}
