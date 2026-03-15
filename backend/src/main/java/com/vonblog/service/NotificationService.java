package com.vonblog.service;

import com.vonblog.model.entity.Comment;

public interface NotificationService {
    void notifyNewComment(Comment comment);
    void notifyReply(Comment reply, Comment parent);
}
