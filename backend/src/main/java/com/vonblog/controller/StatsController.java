package com.vonblog.controller;

import com.vonblog.common.Result;
import com.vonblog.model.entity.Article;
import com.vonblog.repository.ArticleRepository;
import com.vonblog.repository.CommentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/stats")
@RequiredArgsConstructor
public class StatsController {

    private final ArticleRepository articleRepository;
    private final CommentRepository commentRepository;

    @GetMapping
    public Result<Map<String, Object>> getStats() {
        // 已发布文章数（排除日记）
        long articleCount = articleRepository.findByPublishedTrueAndCategoryNot(
                Article.Category.DIARY,
                org.springframework.data.domain.Pageable.unpaged()
        ).getTotalElements();

        // 总浏览量
        long totalViews = articleRepository.findAll().stream()
                .mapToLong(a -> a.getViewCount() != null ? a.getViewCount() : 0)
                .sum();

        // 总评论数（含留言）
        long commentCount = commentRepository.count();

        Map<String, Object> stats = new HashMap<>();
        stats.put("articles", articleCount);
        stats.put("views", totalViews);
        stats.put("comments", commentCount);
        return Result.ok(stats);
    }
}
