package com.uptime.modules.notification.repository;

import com.uptime.modules.notification.entity.NotificationRecord;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface NotificationRecordRepository extends JpaRepository<NotificationRecord, Long> {
    List<NotificationRecord> findAllByOrderByCreatedAtDesc();
}
