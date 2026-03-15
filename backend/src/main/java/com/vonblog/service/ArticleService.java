package com.vonblog.service;

import com.vonblog.common.PageResult;
import com.vonblog.model.entity.Article;

import java.util.List;

public interface ArticleService {

    // 公开接口
    PageResult<Article> getPublishedArticles(int page, int size);
    PageResult<Article> getByCategory(Article.Category category, int page, int size);
    Article getById(Long id);
    PageResult<Article> search(String keyword, int page, int size);
    List<Article> getPinnedArticles();
    PageResult<Article> getByTag(String tag, int page, int size);
    List<String> getAllTags();

    // 管理接口
    Article create(Article article);
    Article update(Long id, Article article);
    void delete(Long id);
    PageResult<Article> adminGetAll(Article.Category category, int page, int size);
    void togglePublish(Long id);
    void togglePin(Long id);

    // 互动
    void incrementView(Long id);
    void like(Long id);
}
