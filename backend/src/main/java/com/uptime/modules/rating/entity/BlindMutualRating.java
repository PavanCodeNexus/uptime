package com.uptime.modules.rating.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.Instant;

@Entity
@Table(name = "uptime_blind_mutual_ratings")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BlindMutualRating {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "job_id", nullable = false, unique = true)
    private Long jobId;

    @Builder.Default
    @Column(name = "owner_submitted", nullable = false)
    private Boolean ownerSubmitted = false;

    @Builder.Default
    @Column(name = "tech_submitted", nullable = false)
    private Boolean techSubmitted = false;

    @Column(name = "owner_stars")
    private Integer ownerStars;

    @Column(name = "tech_stars")
    private Integer techStars;

    @Column(name = "site_safety_tags", length = 500)
    private String siteSafetyTags;

    @Builder.Default
    @Column(name = "is_revealed", nullable = false)
    private Boolean isRevealed = false;

    @Column(name = "owner_submitted_at")
    private Instant ownerSubmittedAt;

    @Column(name = "tech_submitted_at")
    private Instant techSubmittedAt;

    @Column(name = "revealed_at")
    private Instant revealedAt;
}
