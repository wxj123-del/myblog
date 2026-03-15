package com.vonblog.repository;

import com.vonblog.model.entity.Activity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ActivityRepository extends JpaRepository<Activity, Long> {
    Page<Activity> findByPublishedTrueOrderByCreatedAtDesc(Pageable pageable);
    Page<Activity> findAllByOrderByCreatedAtDesc(Pageable pageable);
}
