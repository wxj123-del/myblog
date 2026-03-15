package com.vonblog.service;

import com.vonblog.common.PageResult;
import com.vonblog.model.entity.Comment;

import java.util.List;
import java.util.Map;

public interface CommentService {

    // 文章评论
    PageResult<Map<String, Object>> getArticleComments(Long articleId, int page, int size);

    // 留言板
    PageResult<Map<String, Object>> getGuestbookComments(int page, int size);

    // 发表评论/留言
    Comment createComment(Comment comment);

    // 回复评论
    Comment replyComment(Long parentId, Comment comment);

    // 管理
    void deleteComment(Long id);
    Long getArticleCommentCount(Long articleId);
}
