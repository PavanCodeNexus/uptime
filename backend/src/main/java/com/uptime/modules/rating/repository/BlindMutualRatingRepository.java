package com.uptime.modules.rating.repository;

import com.uptime.modules.rating.entity.BlindMutualRating;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface BlindMutualRatingRepository extends JpaRepository<BlindMutualRating, Long> {
    Optional<BlindMutualRating> findByJobId(Long jobId);
}
