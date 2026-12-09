-- V23: Enable RLS on all public application tables and define transaction-local identity policies.
-- Relies on parameterized set_config('app.current_user_id', ..., true) & set_config('app.current_user_role', ..., true).

CREATE OR REPLACE FUNCTION public.app_user_id() RETURNS BIGINT
LANGUAGE sql STABLE AS $$
    SELECT NULLIF(current_setting('app.current_user_id', true), '')::BIGINT;
$$;

CREATE OR REPLACE FUNCTION public.app_user_role() RETURNS TEXT
LANGUAGE sql STABLE AS $$
    SELECT COALESCE(current_setting('app.current_user_role', true), '');
$$;

CREATE OR REPLACE FUNCTION public.app_is_admin() RETURNS BOOLEAN
LANGUAGE sql STABLE AS $$
    SELECT public.app_user_role() IN ('ADMIN', 'SUPER_ADMIN', 'OPS_ADMIN', 'FINANCE_ADMIN');
$$;

-- Enable RLS on all public tables except Flyway & PostGIS system metadata
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN
        SELECT c.relname
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relkind = 'r'
          AND c.relname NOT IN ('flyway_schema_history', 'spatial_ref_sys')
    LOOP
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', r.relname);
    END LOOP;
END $$;

-- Core Identity & Auth
CREATE POLICY users_self_or_admin_select ON public.users
    FOR SELECT USING (id = public.app_user_id() OR public.app_is_admin());
CREATE POLICY users_self_update ON public.users
    FOR UPDATE USING (id = public.app_user_id() OR public.app_is_admin())
    WITH CHECK (id = public.app_user_id() OR public.app_is_admin());

CREATE POLICY refresh_tokens_self ON public.refresh_tokens
    FOR ALL USING (user_id = public.app_user_id() OR public.app_is_admin())
    WITH CHECK (user_id = public.app_user_id() OR public.app_is_admin());

CREATE POLICY user_sessions_self ON public.user_sessions
    FOR ALL USING (user_id = public.app_user_id() OR public.app_is_admin())
    WITH CHECK (user_id = public.app_user_id() OR public.app_is_admin());

CREATE POLICY notifications_recipient ON public.notifications
    FOR ALL USING (recipient_id = public.app_user_id() OR public.app_is_admin())
    WITH CHECK (recipient_id = public.app_user_id() OR public.app_is_admin());

-- Technicians & Sensitive KYC/Bank Tables
CREATE POLICY technicians_self_or_admin ON public.technicians
    FOR ALL USING (user_id = public.app_user_id() OR public.app_is_admin())
    WITH CHECK (user_id = public.app_user_id() OR public.app_is_admin());

CREATE POLICY tech_docs_self_or_admin ON public.technician_documents
    FOR ALL USING (
        EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    )
    WITH CHECK (
        EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    );

CREATE POLICY tech_bank_self_or_admin ON public.technician_bank_accounts
    FOR ALL USING (
        EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    )
    WITH CHECK (
        EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    );

-- Jobs, Negotiations, Disputes & Ratings
CREATE POLICY jobs_participant_select ON public.jobs
    FOR SELECT USING (
        owner_id = public.app_user_id()
        OR EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    );
CREATE POLICY jobs_owner_insert ON public.jobs
    FOR INSERT WITH CHECK (owner_id = public.app_user_id() OR public.app_is_admin());
CREATE POLICY jobs_participant_update ON public.jobs
    FOR UPDATE USING (
        owner_id = public.app_user_id()
        OR EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    )
    WITH CHECK (
        owner_id = public.app_user_id()
        OR EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    );

CREATE POLICY transactions_participant ON public.transactions
    FOR ALL USING (
        owner_id = public.app_user_id()
        OR EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    )
    WITH CHECK (
        owner_id = public.app_user_id()
        OR public.app_is_admin()
    );

CREATE POLICY invoices_participant ON public.invoices
    FOR SELECT USING (
        owner_id = public.app_user_id()
        OR EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    );

CREATE POLICY blind_ratings_participant ON public.blind_mutual_ratings
    FOR ALL USING (
        owner_id = public.app_user_id()
        OR EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    )
    WITH CHECK (
        owner_id = public.app_user_id()
        OR EXISTS (SELECT 1 FROM public.technicians t WHERE t.id = technician_id AND t.user_id = public.app_user_id())
        OR public.app_is_admin()
    );

-- Admin Tables
CREATE POLICY admin_roles_admin_only ON public.admin_roles
    FOR ALL USING (public.app_is_admin()) WITH CHECK (public.app_is_admin());
CREATE POLICY admin_users_admin_only ON public.admin_users
    FOR ALL USING (public.app_is_admin()) WITH CHECK (public.app_is_admin());
