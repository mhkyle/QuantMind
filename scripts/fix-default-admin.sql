-- Fix or create default admin account for local development.
-- Login target: tenant_id=default, username=admin, password=admin123

\c quantmind

BEGIN;

DO $$
DECLARE
    v_hash CONSTANT TEXT := '$2b$12$Y/5tEyFpk/fA1CaNCT6zruCkHerwwFlQ7u.sLYLLaisPjaGY7Bz5.';
    v_exists BOOLEAN := FALSE;
    v_user_id TEXT;
BEGIN
    SELECT EXISTS(
        SELECT 1
        FROM users
        WHERE tenant_id = 'default' AND username = 'admin'
    ) INTO v_exists;

    IF v_exists THEN
        UPDATE users
        SET
            password_hash = v_hash,
            is_active = TRUE,
            is_locked = FALSE,
            is_deleted = FALSE,
            is_admin = TRUE,
            is_verified = TRUE,
            tenant_id = 'default',
            updated_at = CURRENT_TIMESTAMP
        WHERE tenant_id = 'default' AND username = 'admin';

        RAISE NOTICE 'Updated existing admin account (tenant=default).';
    ELSE
        v_user_id := 'U' || LPAD((COALESCE((SELECT MAX(id) FROM users), 0) + 1)::TEXT, 8, '0');

        INSERT INTO users (
            user_id,
            tenant_id,
            username,
            email,
            password_hash,
            is_active,
            is_verified,
            is_admin,
            is_locked,
            login_count,
            is_deleted,
            created_at,
            updated_at
        ) VALUES (
            v_user_id,
            'default',
            'admin',
            'admin@quantmind.local',
            v_hash,
            TRUE,
            TRUE,
            TRUE,
            FALSE,
            0,
            FALSE,
            CURRENT_TIMESTAMP,
            CURRENT_TIMESTAMP
        );

        RAISE NOTICE 'Inserted default admin account (tenant=default).';
    END IF;
END
$$;

COMMIT;

SELECT
    id,
    user_id,
    tenant_id,
    username,
    is_active,
    is_admin,
    is_deleted
FROM users
WHERE tenant_id = 'default' AND username = 'admin';
