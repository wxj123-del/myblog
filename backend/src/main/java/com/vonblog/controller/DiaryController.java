package com.vonblog.controller;

import com.vonblog.common.PageResult;
import com.vonblog.common.Result;
import com.vonblog.model.entity.Article;
import com.vonblog.service.ArticleService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/diary")
@RequiredArgsConstructor
public class DiaryController {

    private final ArticleService articleService;

    /**
     * 获取日记列表（仅管理员）
     */
    @GetMapping
    public Result<PageResult<Article>> list(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return Result.ok(articleService.getByCategory(Article.Category.DIARY, page, size));
    }

    /**
     * 获取日记详情（仅管理员）
     */
    @GetMapping("/{id}")
    public Result<Article> getById(@PathVariable Long id) {
        Article article = articleService.getById(id);
        if (article.getCategory() != Article.Category.DIARY) {
            return Result.notFound("日记不存在");
        }
        return Result.ok(article);
    }
}
