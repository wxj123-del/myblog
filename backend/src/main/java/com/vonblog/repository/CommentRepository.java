package com.vonblog.repository;

import com.vonblog.model.entity.Comment;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CommentRepository extends JpaRepository<Comment, Long> {

    // 文章评论
    Page<Comment> findByArticleIdAndApprovedTrueAndParentIdIsNull(Long articleId, Pageable pageable);

    // 留言板
    Page<Comment> findByIsGuestbookTrueAndApprovedTrueAndParentIdIsNull(Pageable pageable);

    // 子回复
    List<Comment> findByParentIdAndApprovedTrueOrderByCreatedAtAsc(Long parentId);

    // 按文章统计评论数
    Long countByArticleIdAndApprovedTrue(Long articleId);

    // 留言板总数
    Long countByIsGuestbookTrueAndApprovedTrue();
}
