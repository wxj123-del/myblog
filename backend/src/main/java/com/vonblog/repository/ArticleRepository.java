package com.vonblog.repository;

import com.vonblog.model.entity.Article;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ArticleRepository extends JpaRepository<Article, Long> {

    // 按栏目分页查询已发布文章（排除日记）
    Page<Article> findByCategoryAndPublishedTrue(Article.Category category, Pageable pageable);

    // 查询所有已发布文章（排除日记）
    Page<Article> findByPublishedTrueAndCategoryNot(Article.Category category, Pageable pageable);

    // 搜索文章
    @Query("SELECT a FROM Article a WHERE a.published = true AND a.category <> 'DIARY' " +
           "AND (a.title LIKE %:keyword% OR a.content LIKE %:keyword%)")
    Page<Article> searchPublished(String keyword, Pageable pageable);

    // 管理员查看所有文章（含日记）
    Page<Article> findByCategory(Article.Category category, Pageable pageable);

    // 置顶文章
    List<Article> findByPinnedTrueAndPublishedTrueAndCategoryNotOrderByUpdatedAtDesc(Article.Category category);

    // 按标签模糊查询已发布文章
    @Query("SELECT a FROM Article a WHERE a.published = true AND a.category <> 'DIARY' " +
           "AND a.tags LIKE %:tag%")
    Page<Article> findByTagAndPublished(String tag, Pageable pageable);

    // 获取所有已发布文章的标签
    @Query("SELECT DISTINCT a.tags FROM Article a WHERE a.published = true AND a.category <> 'DIARY' AND a.tags IS NOT NULL AND a.tags <> ''")
    List<String> findAllPublishedTags();

    // 增加浏览量
    @Modifying
    @Query("UPDATE Article a SET a.viewCount = a.viewCount + 1 WHERE a.id = :id")
    void incrementViewCount(Long id);

    // 增加点赞
    @Modifying
    @Query("UPDATE Article a SET a.likeCount = a.likeCount + 1 WHERE a.id = :id")
    void incrementLikeCount(Long id);
}
