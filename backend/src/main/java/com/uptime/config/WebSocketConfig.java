package com.uptime.config;

import com.uptime.security.CustomUserDetails;
import com.uptime.security.JwtTokenProvider;
import io.jsonwebtoken.Claims;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.lang.NonNull;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.config.ChannelRegistration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.web.socket.config.annotation.EnableWebSocketMessageBroker;
import org.springframework.web.socket.config.annotation.StompEndpointRegistry;
import org.springframework.web.socket.config.annotation.WebSocketMessageBrokerConfigurer;

import java.util.Arrays;
import java.util.List;

@Configuration
@org.springframework.context.annotation.Profile("!test")
@EnableWebSocketMessageBroker
@RequiredArgsConstructor
@Slf4j
public class WebSocketConfig implements WebSocketMessageBrokerConfigurer {

    private final JwtTokenProvider jwtTokenProvider;

    @Value("${uptime.cors.allowed-origins:http://localhost:3000,http://localhost:3001,http://localhost:3002}")
    private String allowedOrigins;

    @Override
    public void configureMessageBroker(@NonNull MessageBrokerRegistry config) {
        config.enableSimpleBroker("/topic", "/queue");
        config.setApplicationDestinationPrefixes("/app");
    }

    @Override
    public void registerStompEndpoints(@NonNull StompEndpointRegistry registry) {
        String[] origins = Arrays.stream(allowedOrigins.split(","))
                .map(String::trim)
                .filter(s -> !s.isBlank())
                .toArray(String[]::new);
        registry.addEndpoint("/ws")
                .setAllowedOriginPatterns(origins.length > 0 ? origins : new String[]{"http://localhost:3000"})
                .withSockJS();
    }

    @Override
    public void configureClientInboundChannel(@NonNull ChannelRegistration registration) {
        registration.interceptors(new ChannelInterceptor() {
            @Override
            public Message<?> preSend(@NonNull Message<?> message, @NonNull MessageChannel channel) {
                StompHeaderAccessor accessor = MessageHeaderAccessor.getAccessor(message, StompHeaderAccessor.class);
                if (accessor != null && StompCommand.CONNECT.equals(accessor.getCommand())) {
                    String authHeader = accessor.getFirstNativeHeader("Authorization");
                    if (authHeader == null || !authHeader.startsWith("Bearer ")) {
                        log.warn("[WS SECURITY] Rejected STOMP CONNECT without Bearer token");
                        throw new IllegalArgumentException("Missing Authorization Bearer token for WebSocket connection");
                    }
                    String token = authHeader.substring(7).trim();
                    try {
                        Claims claims = jwtTokenProvider.validateAndParseClaims(token);
                        String tokenType = claims.get("type", String.class);
                        if ("TEMP_2FA".equals(tokenType)) {
                            throw new IllegalArgumentException("TEMP_2FA token cannot establish WebSocket session");
                        }
                        Long userId = Long.parseLong(claims.getSubject());
                        String role = claims.get("role", String.class);
                        String industry = claims.get("industry", String.class);
                        @SuppressWarnings("unchecked")
                        List<String> permissions = (List<String>) claims.get("permissions", List.class);

                        CustomUserDetails userDetails = CustomUserDetails.builder()
                                .id(userId)
                                .subject(claims.getSubject())
                                .role(role)
                                .industry(industry)
                                .tokenType(tokenType)
                                .permissions(permissions)
                                .build();
                        UsernamePasswordAuthenticationToken auth = new UsernamePasswordAuthenticationToken(
                                userDetails, null, userDetails.getAuthorities());
                        accessor.setUser(auth);
                    } catch (Exception ex) {
                        log.warn("[WS SECURITY] Rejected invalid WebSocket JWT: {}", ex.getMessage());
                        throw new IllegalArgumentException("Invalid or expired WebSocket JWT", ex);
                    }
                }
                return message;
            }
        });
    }
}
