package com.vonblog.controller;

import com.vonblog.common.PageResult;
import com.vonblog.common.Result;
import com.vonblog.model.entity.Article;
import com.vonblog.service.ArticleService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/articles")
@RequiredArgsConstructor
public class ArticleController {

    private final ArticleService articleService;

    /**
     * 获取所有已发布文章（排除日记）
     */
    @GetMapping
    public Result<PageResult<Article>> list(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return Result.ok(articleService.getPublishedArticles(page, size));
    }

    /**
     * 按栏目获取文章
     */
    @GetMapping("/category/{category}")
    public Result<PageResult<Article>> listByCategory(
            @PathVariable String category,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        Article.Category cat = Article.Category.valueOf(category.toUpperCase());
        // 日记栏目不允许公开访问
        if (cat == Article.Category.DIARY) {
            return Result.forbidden("无权访问");
        }
        return Result.ok(articleService.getByCategory(cat, page, size));
    }

    /**
     * 获取文章详情
     */
    @GetMapping("/{id}")
    public Result<Article> getById(@PathVariable Long id) {
        Article article = articleService.getById(id);
        // 日记不公开
        if (article.getCategory() == Article.Category.DIARY) {
            return Result.forbidden("无权访问");
        }
        return Result.ok(article);
    }

    /**
     * 搜索文章
     */
    @GetMapping("/search")
    public Result<PageResult<Article>> search(
            @RequestParam String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return Result.ok(articleService.search(keyword, page, size));
    }

    /**
     * 置顶文章
     */
    @GetMapping("/pinned")
    public Result<List<Article>> pinned() {
        return Result.ok(articleService.getPinnedArticles());
    }

    /**
     * 按标签获取文章
     */
    @GetMapping("/tag/{tag}")
    public Result<PageResult<Article>> listByTag(
            @PathVariable String tag,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return Result.ok(articleService.getByTag(tag, page, size));
    }

    /**
     * 获取所有标签
     */
    @GetMapping("/tags")
    public Result<List<String>> allTags() {
        return Result.ok(articleService.getAllTags());
    }

    /**
     * 点赞
     */
    @PostMapping("/{id}/like")
    public Result<Void> like(@PathVariable Long id) {
        articleService.like(id);
        return Result.ok();
    }
}
