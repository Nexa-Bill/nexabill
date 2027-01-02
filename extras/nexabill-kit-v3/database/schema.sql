CREATE TABLE IF NOT EXISTS tenant_subscriptions (
    tenant_id           UUID PRIMARY KEY,
    branch_code         VARCHAR(40) NOT NULL,
    trial_started_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    trial_ends_at       TIMESTAMPTZ NOT NULL,
    plan_code           VARCHAR(20) NOT NULL DEFAULT 'free_trial_1m'
                        CHECK (plan_code IN ('free_trial_1m', 'plan_1y', 'plan_2y', 'plan_3y', 'plan_4y', 'plan_5y')),
    paid_until          TIMESTAMPTZ,
    status              VARCHAR(20) NOT NULL DEFAULT 'trial'
                        CHECK (status IN ('trial', 'active', 'expired', 'suspended')),
    ads_enabled         BOOLEAN NOT NULL DEFAULT true,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS tenant_settings (
    tenant_id                   UUID PRIMARY KEY REFERENCES tenant_subscriptions(tenant_id),
    company_name                VARCHAR(150) NOT NULL DEFAULT 'OUTLOOK MOBILE PHONES LLC',
    currency_code               CHAR(3) NOT NULL DEFAULT 'AED',
    decimal_places              SMALLINT NOT NULL DEFAULT 2,
    tax_reg_no                  VARCHAR(50),
    enable_passcode             BOOLEAN NOT NULL DEFAULT false,
    stop_sale_on_negative_stock BOOLEAN NOT NULL DEFAULT false,
    auto_backup_enabled         BOOLEAN NOT NULL DEFAULT true,
    auto_backup_interval_days   SMALLINT NOT NULL DEFAULT 1,
    last_backup_at              TIMESTAMPTZ,
    print_theme_regular         VARCHAR(40) NOT NULL DEFAULT 'bilingual_en_ar',
    print_paper_size            VARCHAR(10) NOT NULL DEFAULT 'A5',
    print_orientation           VARCHAR(15) NOT NULL DEFAULT 'portrait',
    alternate_language          VARCHAR(20) NOT NULL DEFAULT 'Arabic',
    thermal_paper_width         VARCHAR(10) NOT NULL DEFAULT '80mm',
    show_company_logo           BOOLEAN NOT NULL DEFAULT true,
    show_trn_on_bill            BOOLEAN NOT NULL DEFAULT true,
    msg_send_to_party           BOOLEAN NOT NULL DEFAULT true,
    msg_copy_to_self            BOOLEAN NOT NULL DEFAULT false,
    msg_include_balance         BOOLEAN NOT NULL DEFAULT false,
    msg_include_web_link        BOOLEAN NOT NULL DEFAULT true,
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS tenant_devices (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL REFERENCES tenant_subscriptions(tenant_id),
    user_id             UUID NOT NULL,
    device_id           VARCHAR(100) NOT NULL,
    device_name         VARCHAR(100) NOT NULL,
    platform            VARCHAR(20) NOT NULL CHECK (platform IN ('android', 'windows', 'macos', 'web', 'ios')),
    role                VARCHAR(20) NOT NULL DEFAULT 'cashier' CHECK (role IN ('owner', 'manager', 'cashier', 'technician')),
    can_view_cost       BOOLEAN NOT NULL DEFAULT false,
    last_synced_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    is_active           BOOLEAN NOT NULL DEFAULT true,
    UNIQUE (tenant_id, device_id)
);

CREATE TABLE IF NOT EXISTS subscription_payments (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL REFERENCES tenant_subscriptions(tenant_id),
    payment_ref         VARCHAR(100) UNIQUE NOT NULL,
    provider            VARCHAR(30) NOT NULL,
    plan_code           VARCHAR(20) NOT NULL
                        CHECK (plan_code IN ('plan_1y', 'plan_2y', 'plan_3y', 'plan_4y', 'plan_5y')),
    years_added         SMALLINT NOT NULL CHECK (years_added BETWEEN 1 AND 5),
    amount_paid         NUMERIC(12,2) NOT NULL CHECK (amount_paid >= 0),
    currency_code       CHAR(3) NOT NULL,
    verified_by_server  BOOLEAN NOT NULL DEFAULT false,
    previous_paid_until TIMESTAMPTZ,
    new_paid_until      TIMESTAMPTZ NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION verify_and_renew_subscription(
    p_tenant_id UUID,
    p_payment_ref VARCHAR,
    p_provider VARCHAR,
    p_plan_code VARCHAR,
    p_amount_paid NUMERIC,
    p_currency_code CHAR(3)
) RETURNS TABLE (
    status VARCHAR,
    plan_code VARCHAR,
    paid_until TIMESTAMPTZ,
    ads_enabled BOOLEAN
) LANGUAGE plpgsql AS $$
DECLARE
    v_years INT;
    v_current_paid_until TIMESTAMPTZ;
    v_base_date TIMESTAMPTZ;
    v_next_expiry TIMESTAMPTZ;
BEGIN
    v_years := CASE p_plan_code
        WHEN 'plan_1y' THEN 1
        WHEN 'plan_2y' THEN 2
        WHEN 'plan_3y' THEN 3
        WHEN 'plan_4y' THEN 4
        WHEN 'plan_5y' THEN 5
        ELSE 0
    END;

    IF v_years < 1 OR v_years > 5 THEN
        RAISE EXCEPTION 'Invalid plan_code: %. Allowed: 1 to 5 years only.', p_plan_code;
    END IF;

    IF EXISTS (SELECT 1 FROM subscription_payments WHERE payment_ref = p_payment_ref) THEN
        RETURN QUERY
        SELECT t.status, t.plan_code, t.paid_until, t.ads_enabled
        FROM tenant_subscriptions t
        WHERE t.tenant_id = p_tenant_id;
        RETURN;
    END IF;

    SELECT t.paid_until INTO v_current_paid_until
    FROM tenant_subscriptions t
    WHERE t.tenant_id = p_tenant_id
    FOR UPDATE;

    v_base_date := GREATEST(COALESCE(v_current_paid_until, now()), now());
    v_next_expiry := v_base_date + make_interval(years => v_years);

    INSERT INTO subscription_payments (
        tenant_id, payment_ref, provider, plan_code, years_added,
        amount_paid, currency_code, verified_by_server,
        previous_paid_until, new_paid_until
    ) VALUES (
        p_tenant_id, p_payment_ref, p_provider, p_plan_code, v_years,
        p_amount_paid, p_currency_code, true,
        v_current_paid_until, v_next_expiry
    );

    UPDATE tenant_subscriptions
    SET plan_code = p_plan_code,
        paid_until = v_next_expiry,
        status = 'active',
        ads_enabled = false,
        updated_at = now()
    WHERE tenant_id = p_tenant_id;

    RETURN QUERY
    SELECT t.status, t.plan_code, t.paid_until, t.ads_enabled
    FROM tenant_subscriptions t
    WHERE t.tenant_id = p_tenant_id;
END;
$$;
