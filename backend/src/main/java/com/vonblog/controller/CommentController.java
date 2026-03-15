package com.vonblog.controller;

import com.vonblog.common.PageResult;
import com.vonblog.common.Result;
import com.vonblog.model.entity.Comment;
import com.vonblog.service.CommentService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequiredArgsConstructor
public class CommentController {

    private final CommentService commentService;

    /**
     * 获取文章评论
     */
    @GetMapping("/api/comments/article/{articleId}")
    public Result<PageResult<Map<String, Object>>> getArticleComments(
            @PathVariable Long articleId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return Result.ok(commentService.getArticleComments(articleId, page, size));
    }

    /**
     * 获取留言板
     */
    @GetMapping("/api/guestbook")
    public Result<PageResult<Map<String, Object>>> getGuestbook(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return Result.ok(commentService.getGuestbookComments(page, size));
    }

    /**
     * 发表文章评论
     */
    @PostMapping("/api/comments/article/{articleId}")
    public Result<Comment> addArticleComment(
            @PathVariable Long articleId,
            @RequestBody Comment comment) {
        comment.setArticleId(articleId);
        comment.setIsGuestbook(false);
        return Result.ok(commentService.createComment(comment));
    }

    /**
     * 发表留言
     */
    @PostMapping("/api/guestbook")
    public Result<Comment> addGuestbookComment(@RequestBody Comment comment) {
        comment.setIsGuestbook(true);
        comment.setArticleId(null);
        return Result.ok(commentService.createComment(comment));
    }

    /**
     * 回复评论
     */
    @PostMapping("/api/comments/{parentId}/reply")
    public Result<Comment> reply(
            @PathVariable Long parentId,
            @RequestBody Comment comment) {
        return Result.ok(commentService.replyComment(parentId, comment));
    }
}
