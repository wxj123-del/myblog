package com.vonblog.controller;

import com.vonblog.common.PageResult;
import com.vonblog.common.Result;
import com.vonblog.model.entity.Article;
import com.vonblog.service.ArticleService;
import com.vonblog.service.CommentService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
public class AdminController {

    private final ArticleService articleService;
    private final CommentService commentService;

    /**
     * 管理员获取所有文章（含日记）
     */
    @GetMapping("/articles")
    public Result<PageResult<Article>> listAll(
            @RequestParam(required = false) String category,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        Article.Category cat = category != null ? Article.Category.valueOf(category.toUpperCase()) : null;
        return Result.ok(articleService.adminGetAll(cat, page, size));
    }

    /**
     * 创建文章
     */
    @PostMapping("/articles")
    public Result<Article> create(@RequestBody Article article) {
        return Result.ok(articleService.create(article));
    }

    /**
     * 更新文章
     */
    @PutMapping("/articles/{id}")
    public Result<Article> update(@PathVariable Long id, @RequestBody Article article) {
        return Result.ok(articleService.update(id, article));
    }

    /**
     * 删除文章
     */
    @DeleteMapping("/articles/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        articleService.delete(id);
        return Result.ok();
    }

    /**
     * 切换发布状态
     */
    @PutMapping("/articles/{id}/toggle-publish")
    public Result<Void> togglePublish(@PathVariable Long id) {
        articleService.togglePublish(id);
        return Result.ok();
    }

    /**
     * 切换置顶状态
     */
    @PutMapping("/articles/{id}/toggle-pin")
    public Result<Void> togglePin(@PathVariable Long id) {
        articleService.togglePin(id);
        return Result.ok();
    }

    /**
     * 删除评论
     */
    @DeleteMapping("/comments/{id}")
    public Result<Void> deleteComment(@PathVariable Long id) {
        commentService.deleteComment(id);
        return Result.ok();
    }
}
