package com.vonblog.model.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

@Entity
@Table(name = "activities")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Activity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(columnDefinition = "TEXT")
    private String content;

    /** 逗号分隔的图片URL列表 */
    @Column(columnDefinition = "TEXT")
    private String images;

    @Column(length = 50)
    private String location;

    @Column(length = 20)
    @Builder.Default
    private String mood = "happy";

    @Column(nullable = false)
    @Builder.Default
    private Boolean published = true;

    @CreationTimestamp
    private LocalDateTime createdAt;
}
