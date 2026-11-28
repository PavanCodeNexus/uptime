package com.uptime.modules.notification.controller;

import com.uptime.common.response.ApiResponse;
import com.uptime.modules.notification.entity.NotificationRecord;
import com.uptime.modules.notification.repository.NotificationRecordRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/notifications")
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationRecordRepository notificationRepository;

    @GetMapping
    public ResponseEntity<ApiResponse<List<NotificationRecord>>> listNotifications() {
        return ResponseEntity.ok(ApiResponse.success(notificationRepository.findAllByOrderByCreatedAtDesc()));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<NotificationRecord>> createNotification(@RequestBody Map<String, Object> body) {
        NotificationRecord saved = notificationRepository.save(NotificationRecord.builder()
                .title(String.valueOf(body.getOrDefault("title", "UPTIME Alert")))
                .message(String.valueOf(body.getOrDefault("message", "")))
                .category(String.valueOf(body.getOrDefault("category", "SYSTEM")).toUpperCase())
                .build());
        return ResponseEntity.ok(ApiResponse.success(saved));
    }

    @PutMapping("/{id}/read")
    public ResponseEntity<ApiResponse<Map<String, Object>>> markRead(@PathVariable Long id) {
        notificationRepository.findById(id).ifPresent(n -> {
            n.setIsRead(true);
            notificationRepository.save(n);
        });
        return ResponseEntity.ok(ApiResponse.success(Map.of("id", id, "isRead", true)));
    }

    @PutMapping("/read-all")
    public ResponseEntity<ApiResponse<Map<String, Object>>> markAllRead() {
        List<NotificationRecord> all = notificationRepository.findAll();
        all.forEach(n -> n.setIsRead(true));
        notificationRepository.saveAll(all);
        return ResponseEntity.ok(ApiResponse.success(Map.of("markedAllRead", true, "updatedCount", all.size())));
    }
}
