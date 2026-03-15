package com.vonblog.service.impl;

import com.vonblog.common.PageResult;
import com.vonblog.model.entity.Article;
import com.vonblog.repository.ArticleRepository;
import com.vonblog.repository.CommentRepository;
import com.vonblog.service.ArticleService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ArticleServiceImpl implements ArticleService {

    private final ArticleRepository articleRepository;
    private final CommentRepository commentRepository;

    private void fillCommentCount(Article article) {
        article.setCommentCount(commentRepository.countByArticleIdAndApprovedTrue(article.getId()));
    }

    private void fillCommentCounts(java.util.List<Article> articles) {
        articles.forEach(this::fillCommentCount);
    }

    @Override
    public PageResult<Article> getPublishedArticles(int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        var result = PageResult.of(articleRepository.findByPublishedTrueAndCategoryNot(Article.Category.DIARY, pageable));
        fillCommentCounts(result.getRecords());
        return result;
    }

    @Override
    public PageResult<Article> getByCategory(Article.Category category, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        var result = PageResult.of(articleRepository.findByCategoryAndPublishedTrue(category, pageable));
        fillCommentCounts(result.getRecords());
        return result;
    }

    @Override
    @Transactional
    public Article getById(Long id) {
        Article article = articleRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("文章不存在"));
        articleRepository.incrementViewCount(id);
        fillCommentCount(article);
        return article;
    }

    @Override
    public PageResult<Article> search(String keyword, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        var result = PageResult.of(articleRepository.searchPublished(keyword, pageable));
        fillCommentCounts(result.getRecords());
        return result;
    }

    @Override
    public List<Article> getPinnedArticles() {
        return articleRepository.findByPinnedTrueAndPublishedTrueAndCategoryNotOrderByUpdatedAtDesc(Article.Category.DIARY);
    }

    @Override
    public PageResult<Article> getByTag(String tag, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        var result = PageResult.of(articleRepository.findByTagAndPublished(tag, pageable));
        fillCommentCounts(result.getRecords());
        return result;
    }

    @Override
    public List<String> getAllTags() {
        List<String> rawTags = articleRepository.findAllPublishedTags();
        return rawTags.stream()
                .flatMap(t -> Arrays.stream(t.split(",")))
                .map(String::trim)
                .filter(t -> !t.isEmpty())
                .distinct()
                .sorted()
                .collect(Collectors.toList());
    }

    @Override
    public Article create(Article article) {
        return articleRepository.save(article);
    }

    @Override
    public Article update(Long id, Article article) {
        Article existing = articleRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("文章不存在"));
        existing.setTitle(article.getTitle());
        existing.setContent(article.getContent());
        existing.setSummary(article.getSummary());
        existing.setCoverImage(article.getCoverImage());
        existing.setCategory(article.getCategory());
        existing.setTags(article.getTags());
        return articleRepository.save(existing);
    }

    @Override
    public void delete(Long id) {
        articleRepository.deleteById(id);
    }

    @Override
    public PageResult<Article> adminGetAll(Article.Category category, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        if (category != null) {
            return PageResult.of(articleRepository.findByCategory(category, pageable));
        }
        return PageResult.of(articleRepository.findAll(pageable));
    }

    @Override
    @Transactional
    public void togglePublish(Long id) {
        Article article = articleRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("文章不存在"));
        article.setPublished(!article.getPublished());
        articleRepository.save(article);
    }

    @Override
    @Transactional
    public void togglePin(Long id) {
        Article article = articleRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("文章不存在"));
        article.setPinned(!article.getPinned());
        articleRepository.save(article);
    }

    @Override
    @Transactional
    public void incrementView(Long id) {
        articleRepository.incrementViewCount(id);
    }

    @Override
    @Transactional
    public void like(Long id) {
        articleRepository.incrementLikeCount(id);
    }
}
