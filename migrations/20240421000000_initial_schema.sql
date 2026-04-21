-- 1. Standards & Frameworks (ISO27001, SOC2, PCI-DSS, NIST, etc.)
CREATE TABLE IF NOT EXISTS standards (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    short_code      VARCHAR(20) UNIQUE NOT NULL,
    version         VARCHAR(20),
    description     TEXT,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Assets (Servers, Apps, Cloud Resources, etc.)
CREATE TABLE IF NOT EXISTS assets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(255) NOT NULL,
    asset_type      VARCHAR(50) NOT NULL,
    ip_address      INET,
    hostname        VARCHAR(255),
    location        VARCHAR(100),
    owner           UUID,
    criticality     SMALLINT CHECK (criticality BETWEEN 1 AND 5),
    tags            TEXT[] DEFAULT '{}',
    metadata        JSONB,
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Vulnerabilities
CREATE TABLE IF NOT EXISTS vulnerabilities (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    asset_id            UUID NOT NULL REFERENCES assets(id) ON DELETE CASCADE,
    scan_id             UUID,
    title               TEXT NOT NULL,
    description         TEXT,
    cve_id              VARCHAR(50),
    cvss_score          DECIMAL(3,1),
    severity            VARCHAR(20) CHECK (severity IN ('CRITICAL','HIGH','MEDIUM','LOW','INFO')),
    status              VARCHAR(30) DEFAULT 'Open' 
                        CHECK (status IN ('Open','In_Progress','Remediated','Verified','Closed','False_Positive')),
    detected_at         TIMESTAMPTZ DEFAULT NOW(),
    due_date            TIMESTAMPTZ,
    raw_data            JSONB,
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Vulnerability History
CREATE TABLE IF NOT EXISTS vuln_history (
    id                  BIGSERIAL PRIMARY KEY,
    vulnerability_id    UUID NOT NULL REFERENCES vulnerabilities(id) ON DELETE CASCADE,
    status_from         VARCHAR(30),
    status_to           VARCHAR(30),
    changed_by          UUID,
    comment             TEXT,
    changed_at          TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Remediation Tasks
CREATE TABLE IF NOT EXISTS remediation_tasks (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    vulnerability_id    UUID NOT NULL REFERENCES vulnerabilities(id) ON DELETE CASCADE,
    assigned_to         UUID,
    priority            SMALLINT,
    sla_days            INTEGER,
    planned_fix_date    TIMESTAMPTZ,
    actual_fix_date     TIMESTAMPTZ,
    verification_date   TIMESTAMPTZ,
    status              VARCHAR(30) DEFAULT 'Pending',
    created_at          TIMESTAMPTZ DEFAULT NOW()
);

-- 6. Compliance Mapping
CREATE TABLE IF NOT EXISTS compliance_mappings (
    id                  SERIAL PRIMARY KEY,
    vulnerability_id    UUID NOT NULL REFERENCES vulnerabilities(id) ON DELETE CASCADE,
    standard_id         INTEGER NOT NULL REFERENCES standards(id) ON DELETE CASCADE,
    control_id          VARCHAR(50) NOT NULL,
    control_name        TEXT,
    mapping_strength    VARCHAR(20),
    evidence_required   BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Scans
CREATE TABLE IF NOT EXISTS scans (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scanner_type        VARCHAR(50),
    started_at          TIMESTAMPTZ,
    completed_at        TIMESTAMPTZ,
    status              VARCHAR(20),
    findings_count      INTEGER,
    created_at          TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_vuln_asset ON vulnerabilities(asset_id);
CREATE INDEX IF NOT EXISTS idx_vuln_status ON vulnerabilities(status);
CREATE INDEX IF NOT EXISTS idx_vuln_cve ON vulnerabilities(cve_id);
CREATE INDEX IF NOT EXISTS idx_history_vuln ON vuln_history(vulnerability_id);
CREATE INDEX IF NOT EXISTS idx_compliance_vuln ON compliance_mappings(vulnerability_id);
