package com.vonblog.service.impl;

import com.vonblog.common.PageResult;
import com.vonblog.model.entity.Comment;
import com.vonblog.repository.CommentRepository;
import com.vonblog.service.CommentService;
import com.vonblog.service.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CommentServiceImpl implements CommentService {

    private final CommentRepository commentRepository;
    private final NotificationService notificationService;

    @Override
    public PageResult<Map<String, Object>> getArticleComments(Long articleId, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<Comment> commentPage = commentRepository.findByArticleIdAndApprovedTrueAndParentIdIsNull(articleId, pageable);
        return buildCommentTree(commentPage);
    }

    @Override
    public PageResult<Map<String, Object>> getGuestbookComments(int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<Comment> commentPage = commentRepository.findByIsGuestbookTrueAndApprovedTrueAndParentIdIsNull(pageable);
        return buildCommentTree(commentPage);
    }

    @Override
    public Comment createComment(Comment comment) {
        Comment saved = commentRepository.save(comment);
        // 通知管理员
        notificationService.notifyNewComment(saved);
        return saved;
    }

    @Override
    public Comment replyComment(Long parentId, Comment comment) {
        Comment parent = commentRepository.findById(parentId)
                .orElseThrow(() -> new RuntimeException("评论不存在"));

        comment.setParentId(parentId);
        comment.setArticleId(parent.getArticleId());
        comment.setIsGuestbook(parent.getIsGuestbook());
        comment.setReplyToNickname(parent.getNickname());

        Comment saved = commentRepository.save(comment);

        // 通知被回复者
        if (parent.getEmail() != null && !parent.getEmail().isEmpty()) {
            notificationService.notifyReply(saved, parent);
        }

        return saved;
    }

    @Override
    public void deleteComment(Long id) {
        commentRepository.deleteById(id);
    }

    @Override
    public Long getArticleCommentCount(Long articleId) {
        return commentRepository.countByArticleIdAndApprovedTrue(articleId);
    }

    private PageResult<Map<String, Object>> buildCommentTree(Page<Comment> page) {
        List<Map<String, Object>> records = page.getContent().stream().map(comment -> {
            Map<String, Object> map = new HashMap<>();
            map.put("comment", comment);
            // 加载子回复
            List<Comment> replies = commentRepository
                    .findByParentIdAndApprovedTrueOrderByCreatedAtAsc(comment.getId());
            map.put("replies", replies);
            return map;
        }).collect(Collectors.toList());

        return PageResult.<Map<String, Object>>builder()
                .records(records)
                .total(page.getTotalElements())
                .page(page.getNumber())
                .size(page.getSize())
                .totalPages(page.getTotalPages())
                .build();
    }
}
