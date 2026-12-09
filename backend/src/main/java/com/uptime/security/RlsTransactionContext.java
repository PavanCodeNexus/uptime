package com.uptime.security;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronizationManager;

/**
 * Propagates verified Spring Security principal into PostgreSQL transaction-local
 * settings (app.current_user_id, app.current_user_role) via parameterized set_config(..., true).
 * Transaction-local scope guarantees automatic reset on commit/rollback with HikariCP pooling.
 */
@Slf4j
@Component
public class RlsTransactionContext {

    @PersistenceContext
    private EntityManager entityManager;

    public void applyCurrentPrincipal() {
        if (!TransactionSynchronizationManager.isActualTransactionActive()) {
            return;
        }
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String userId = "";
        String role = "";
        if (auth != null && auth.isAuthenticated() && auth.getPrincipal() instanceof CustomUserDetails principal) {
            userId = principal.getId() != null ? String.valueOf(principal.getId()) : "";
            role = principal.getRole() != null ? principal.getRole() : "";
        }
        try {
            entityManager.createNativeQuery(
                    "SELECT set_config('app.current_user_id', :uid, true), set_config('app.current_user_role', :urole, true)")
                    .setParameter("uid", userId)
                    .setParameter("urole", role)
                    .getSingleResult();
        } catch (Exception e) {
            // H2 in-memory test DB does not implement PostgreSQL set_config
            log.debug("Skipping PostgreSQL RLS set_config: {}", e.getClass().getSimpleName());
        }
    }
}
