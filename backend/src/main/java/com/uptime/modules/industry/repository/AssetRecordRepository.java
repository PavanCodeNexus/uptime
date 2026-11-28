package com.uptime.modules.industry.repository;

import com.uptime.modules.industry.entity.AssetRecord;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AssetRecordRepository extends JpaRepository<AssetRecord, Long> {
    List<AssetRecord> findByIndustryIgnoreCaseOrderByCreatedAtDesc(String industry);
}
