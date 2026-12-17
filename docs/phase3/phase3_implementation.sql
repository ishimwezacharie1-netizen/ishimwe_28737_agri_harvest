-- Phase III implementation aligned with the Phase II HarvestStat schema.
-- Run after docs/phase2/oracle_phase2_schema.sql.

CREATE TABLE authorized_reviewer (
    reviewer_username VARCHAR2(100) PRIMARY KEY,
    is_active CHAR(1) DEFAULT 'Y' NOT NULL
        CHECK (is_active IN ('Y', 'N')),
    added_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE quality_summary (
    crop_id NUMBER NOT NULL,
    indicator_id NUMBER NOT NULL,
    observation_year NUMBER NOT NULL,
    total_observations NUMBER NOT NULL,
    populated_observations NUMBER NOT NULL,
    completeness_pct NUMBER(5,2) NOT NULL,
    refreshed_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_quality_summary PRIMARY KEY (
        crop_id, indicator_id, observation_year
    ),
    CONSTRAINT fk_quality_summary_crop
        FOREIGN KEY (crop_id) REFERENCES crop(crop_id),
    CONSTRAINT fk_quality_summary_indicator
        FOREIGN KEY (indicator_id) REFERENCES indicator(indicator_id),
    CONSTRAINT ck_quality_summary_counts CHECK (
        total_observations >= 0
        AND populated_observations >= 0
        AND populated_observations <= total_observations
    ),
    CONSTRAINT ck_quality_summary_pct
        CHECK (completeness_pct BETWEEN 0 AND 100)
);

CREATE UNIQUE INDEX uq_crop_name_normalized
    ON crop (UPPER(TRIM(crop_name)));
CREATE UNIQUE INDEX uq_indicator_name_normalized
    ON indicator (UPPER(TRIM(indicator_name)));

CREATE OR REPLACE PACKAGE pkg_harvest_benchmark AS
    e_invalid_unit EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_invalid_unit, -20001);
    e_correction_not_found EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_correction_not_found, -20002);
    e_correction_not_approved EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_correction_not_approved, -20003);
    e_unauthorized_reviewer EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_unauthorized_reviewer, -20004);

    PROCEDURE p_validate_stage(p_batch_id IN NUMBER);
    PROCEDURE p_refresh_quality_summary(
        p_crop_id IN NUMBER DEFAULT NULL,
        p_indicator_id IN NUMBER DEFAULT NULL,
        p_year_number IN NUMBER DEFAULT NULL
    );
    PROCEDURE p_submit_correction(
        p_statistic_id IN NUMBER,
        p_proposed_value IN NUMBER,
        p_reason IN VARCHAR2,
        p_evidence IN VARCHAR2 DEFAULT NULL,
        p_correction_id OUT NUMBER
    );
    PROCEDURE p_review_correction(
        p_correction_id IN NUMBER,
        p_decision IN VARCHAR2
    );
    PROCEDURE p_apply_approved_correction(p_correction_id IN NUMBER);
    FUNCTION f_completeness_pct(
        p_crop_id IN NUMBER DEFAULT NULL,
        p_indicator_id IN NUMBER DEFAULT NULL,
        p_year_number IN NUMBER DEFAULT NULL
    ) RETURN NUMBER;
    FUNCTION f_safe_yield(
        p_area_value IN NUMBER,
        p_quantity_value IN NUMBER,
        p_area_unit IN VARCHAR2,
        p_quantity_unit IN VARCHAR2
    ) RETURN NUMBER;

    FUNCTION f_fact_dml_allowed RETURN BOOLEAN;
    FUNCTION f_correction_apply_allowed RETURN BOOLEAN;
    FUNCTION f_current_correction_id RETURN NUMBER;
END pkg_harvest_benchmark;
/

CREATE OR REPLACE PACKAGE BODY pkg_harvest_benchmark AS
    g_allow_fact_dml BOOLEAN := FALSE;
    g_allow_correction_apply BOOLEAN := FALSE;
    g_current_correction_id NUMBER;

    FUNCTION f_fact_dml_allowed RETURN BOOLEAN IS
    BEGIN
        RETURN g_allow_fact_dml;
    END;

    FUNCTION f_correction_apply_allowed RETURN BOOLEAN IS
    BEGIN
        RETURN g_allow_correction_apply;
    END;

    FUNCTION f_current_correction_id RETURN NUMBER IS
    BEGIN
        RETURN g_current_correction_id;
    END;

    PROCEDURE log_issue(
        p_stage_row_id IN NUMBER,
        p_issue_type IN VARCHAR2,
        p_description IN VARCHAR2
    ) IS
    BEGIN
        INSERT INTO data_quality_issue (
            stage_row_id, issue_type, severity, issue_description
        ) VALUES (
            p_stage_row_id, p_issue_type, 'HIGH', p_description
        );
    END;

    PROCEDURE p_validate_stage(p_batch_id IN NUMBER) IS
        l_status import_batch.import_status%TYPE;
        l_total NUMBER := 0;
        l_accepted NUMBER := 0;
        l_rejected NUMBER := 0;
        l_dataset_id import_batch.dataset_id%TYPE;
        l_valid BOOLEAN;
        l_value NUMBER;
        l_crop_id crop.crop_id%TYPE;
        l_indicator_id indicator.indicator_id%TYPE;
        l_season_year_id season_year.season_year_id%TYPE;
        l_document_id source_document.source_document_id%TYPE;
        l_match NUMBER;
        l_year NUMBER;

        CURSOR c_stage_rows IS
            SELECT s.*
            FROM stage_crop_observation s
            WHERE s.batch_id = p_batch_id
              AND s.row_status = 'PENDING'
            ORDER BY s.stage_row_id
            FOR UPDATE OF s.row_status;
    BEGIN
        SELECT dataset_id, import_status
        INTO l_dataset_id, l_status
        FROM import_batch
        WHERE batch_id = p_batch_id;

        IF l_status <> 'STAGED' THEN
            RAISE_APPLICATION_ERROR(-20010, 'Only a STAGED batch can be validated.');
        END IF;

        FOR r IN c_stage_rows LOOP
            l_valid := TRUE;
            l_value := NULL;
            l_crop_id := NULL;
            l_indicator_id := NULL;
            l_season_year_id := NULL;
            l_document_id := NULL;
            l_year := NULL;
            l_total := l_total + 1;

            IF r.source_status IS NULL
                   OR UPPER(TRIM(r.source_status)) <> 'COLLECTED'
                   OR r.value_raw IS NULL THEN
                log_issue(r.stage_row_id, 'MISSING_VALUE',
                          'Source row is not collected or has no value.');
                l_valid := FALSE;
            ELSIF NOT REGEXP_LIKE(TRIM(r.value_raw),
                       '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$') THEN
                log_issue(r.stage_row_id, 'INVALID_VALUE',
                          'Value is not a valid decimal number.');
                l_valid := FALSE;
            ELSE
                l_value := TO_NUMBER(TRIM(r.value_raw),
                    '999999999999999999D99999999',
                    'NLS_NUMERIC_CHARACTERS=''.,''');
                IF l_value < 0 THEN
                    log_issue(r.stage_row_id, 'INVALID_VALUE',
                              'Value cannot be negative.');
                    l_valid := FALSE;
                END IF;
            END IF;

            SELECT COUNT(*)
            INTO l_match
            FROM agg_crop_statistic
            WHERE source_record_id = r.source_record_id;
            IF l_match > 0 THEN
                log_issue(r.stage_row_id, 'DUPLICATE_RECORD',
                          'Source record already exists.');
                l_valid := FALSE;
            END IF;
            IF r.source_record_id IS NULL THEN
                log_issue(r.stage_row_id, 'UNRESOLVED_KEY',
                          'Source record identifier is required.');
                l_valid := FALSE;
            END IF;

            SELECT COUNT(*), MAX(c.crop_id)
            INTO l_match, l_crop_id
            FROM crop c
            WHERE UPPER(TRIM(c.crop_code)) = UPPER(TRIM(r.crop_code))
              AND UPPER(TRIM(c.crop_name)) = UPPER(TRIM(r.product_name));
            IF l_match <> 1 THEN
                log_issue(r.stage_row_id, 'UNRESOLVED_KEY',
                          'Crop code and name do not resolve uniquely.');
                l_valid := FALSE;
            END IF;

            SELECT COUNT(*), MAX(i.indicator_id)
            INTO l_match, l_indicator_id
            FROM indicator i
            WHERE UPPER(TRIM(i.indicator_name)) = UPPER(TRIM(r.indicator_name))
              AND UPPER(TRIM(i.allowed_unit)) = UPPER(TRIM(r.unit_code));
            IF l_match <> 1 THEN
                log_issue(r.stage_row_id, 'INVALID_UNIT',
                          'Indicator and unit do not resolve uniquely.');
                l_valid := FALSE;
            END IF;

            l_year := TO_NUMBER(REGEXP_SUBSTR(r.season_year, '[0-9]{4}', 1, 1));
            SELECT COUNT(*), MAX(sy.season_year_id)
            INTO l_match, l_season_year_id
            FROM season_year sy
            JOIN season se ON se.season_id = sy.season_id
            WHERE UPPER(TRIM(se.season_name)) = UPPER(TRIM(r.season_name))
              AND sy.observation_year = l_year
              AND UPPER(TRIM(sy.season_year_label)) =
                  UPPER(TRIM(r.season_year));
            IF l_match <> 1 THEN
                log_issue(r.stage_row_id, 'INVALID_PERIOD',
                          'Season name and season year do not resolve uniquely.');
                l_valid := FALSE;
            END IF;

            SELECT COUNT(*)
            INTO l_match
            FROM admin_area
            WHERE fnid = r.fnid;
            IF l_match <> 1 THEN
                log_issue(r.stage_row_id, 'UNRESOLVED_KEY',
                          'FNID does not resolve to exactly one area.');
                l_valid := FALSE;
            END IF;

            BEGIN
                SELECT source_document_id
                INTO l_document_id
                FROM source_document
                WHERE dataset_id = l_dataset_id
                  AND source_document_code = r.source_document_code;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    l_document_id := NULL;
            END;

            IF l_valid THEN
                g_allow_fact_dml := TRUE;
                INSERT INTO agg_crop_statistic (
                    batch_id, source_document_id, fnid, crop_id, indicator_id,
                    season_year_id, source_record_id, numeric_value
                ) VALUES (
                    p_batch_id, l_document_id, r.fnid, l_crop_id,
                    l_indicator_id, l_season_year_id,
                    r.source_record_id, l_value
                );
                g_allow_fact_dml := FALSE;
                UPDATE stage_crop_observation
                SET row_status = 'ACCEPTED'
                WHERE CURRENT OF c_stage_rows;
                l_accepted := l_accepted + 1;
            ELSE
                UPDATE stage_crop_observation
                SET row_status = 'REJECTED'
                WHERE CURRENT OF c_stage_rows;
                l_rejected := l_rejected + 1;
            END IF;
        END LOOP;

        UPDATE import_batch
        SET total_rows = l_total,
            loaded_rows = l_accepted,
            rejected_rows = l_rejected,
            import_status =
                CASE
                    WHEN l_total = 0 OR l_accepted = 0 THEN 'REJECTED'
                    WHEN l_rejected = 0 THEN 'LOADED'
                    ELSE 'VALIDATED'
                END
        WHERE batch_id = p_batch_id;
        g_allow_fact_dml := FALSE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            g_allow_fact_dml := FALSE;
            RAISE_APPLICATION_ERROR(-20011, 'Import batch was not found.');
        WHEN OTHERS THEN
            g_allow_fact_dml := FALSE;
            RAISE;
    END;

    PROCEDURE p_refresh_quality_summary(
        p_crop_id IN NUMBER DEFAULT NULL,
        p_indicator_id IN NUMBER DEFAULT NULL,
        p_year_number IN NUMBER DEFAULT NULL
    ) IS
    BEGIN
        MERGE INTO quality_summary q
        USING (
            SELECT c.crop_id,
                   i.indicator_id,
                   TO_NUMBER(REGEXP_SUBSTR(s.season_year, '[0-9]{4}', 1, 1))
                       AS observation_year,
                   COUNT(*) AS total_observations,
                   SUM(CASE
                       WHEN UPPER(TRIM(s.source_status)) = 'COLLECTED'
                        AND REGEXP_LIKE(TRIM(s.value_raw),
                            '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$')
                        AND s.row_status = 'ACCEPTED'
                       THEN 1 ELSE 0
                   END) AS populated_observations
            FROM stage_crop_observation s
            JOIN crop c
              ON UPPER(TRIM(c.crop_name)) = UPPER(TRIM(s.product_name))
            JOIN indicator i
              ON UPPER(TRIM(i.indicator_name)) = UPPER(TRIM(s.indicator_name))
            WHERE (p_crop_id IS NULL OR c.crop_id = p_crop_id)
              AND (p_indicator_id IS NULL OR i.indicator_id = p_indicator_id)
              AND (p_year_number IS NULL
                   OR TO_NUMBER(REGEXP_SUBSTR(s.season_year, '[0-9]{4}', 1, 1))
                      = p_year_number)
            GROUP BY c.crop_id, i.indicator_id,
                     TO_NUMBER(REGEXP_SUBSTR(s.season_year, '[0-9]{4}', 1, 1))
            HAVING TO_NUMBER(REGEXP_SUBSTR(s.season_year, '[0-9]{4}', 1, 1))
                   IS NOT NULL
        ) src
        ON (
            q.crop_id = src.crop_id
            AND q.indicator_id = src.indicator_id
            AND q.observation_year = src.observation_year
        )
        WHEN MATCHED THEN UPDATE SET
            total_observations = src.total_observations,
            populated_observations = src.populated_observations,
            completeness_pct = ROUND(
                100 * src.populated_observations
                / NULLIF(src.total_observations, 0), 2),
            refreshed_at = SYSTIMESTAMP
        WHEN NOT MATCHED THEN INSERT (
            crop_id, indicator_id, observation_year, total_observations,
            populated_observations, completeness_pct, refreshed_at
        ) VALUES (
            src.crop_id, src.indicator_id, src.observation_year,
            src.total_observations, src.populated_observations,
            ROUND(100 * src.populated_observations
                  / NULLIF(src.total_observations, 0), 2),
            SYSTIMESTAMP
        );
    END;

    PROCEDURE p_submit_correction(
        p_statistic_id IN NUMBER,
        p_proposed_value IN NUMBER,
        p_reason IN VARCHAR2,
        p_evidence IN VARCHAR2 DEFAULT NULL,
        p_correction_id OUT NUMBER
    ) IS
        l_current_value agg_crop_statistic.numeric_value%TYPE;
        l_username VARCHAR2(100) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    BEGIN
        IF p_proposed_value IS NULL OR p_proposed_value < 0
           OR TRIM(p_reason) IS NULL THEN
            RAISE_APPLICATION_ERROR(-20012,
                'A nonnegative proposed value and reason are required.');
        END IF;
        SELECT numeric_value
        INTO l_current_value
        FROM agg_crop_statistic
        WHERE statistic_id = p_statistic_id;
        INSERT INTO data_correction_request (
            statistic_id, requested_by, original_value, proposed_value,
            reason_text, evidence_text, request_status
        ) VALUES (
            p_statistic_id, l_username, l_current_value, p_proposed_value,
            TRIM(p_reason), p_evidence, 'PENDING'
        )
        RETURNING correction_id INTO p_correction_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20013, 'Statistic for correction was not found.');
    END;

    PROCEDURE p_review_correction(
        p_correction_id IN NUMBER,
        p_decision IN VARCHAR2
    ) IS
        l_status data_correction_request.request_status%TYPE;
        l_requester data_correction_request.requested_by%TYPE;
        l_username VARCHAR2(100) := SYS_CONTEXT('USERENV', 'SESSION_USER');
        l_authorized NUMBER;
    BEGIN
        IF p_decision IS NULL
           OR UPPER(TRIM(p_decision)) NOT IN ('APPROVED', 'REJECTED') THEN
            RAISE_APPLICATION_ERROR(-20014,
                'Decision must be APPROVED or REJECTED.');
        END IF;

        SELECT request_status, requested_by
        INTO l_status, l_requester
        FROM data_correction_request
        WHERE correction_id = p_correction_id;

        IF l_status <> 'PENDING' THEN
            RAISE_APPLICATION_ERROR(-20015,
                'Only a PENDING correction can be reviewed.');
        END IF;

        SELECT COUNT(*)
        INTO l_authorized
        FROM authorized_reviewer
        WHERE UPPER(reviewer_username) = UPPER(l_username)
          AND is_active = 'Y';
        IF l_authorized = 0
           OR UPPER(l_requester) = UPPER(l_username) THEN
            RAISE_APPLICATION_ERROR(-20004,
                'Reviewer is unauthorized or is the requester.');
        END IF;

        UPDATE data_correction_request
        SET request_status = UPPER(TRIM(p_decision)),
            reviewer_user = l_username,
            reviewed_at = SYSTIMESTAMP
        WHERE correction_id = p_correction_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20002, 'Correction request was not found.');
    END;

    PROCEDURE p_apply_approved_correction(p_correction_id IN NUMBER) IS
        l_statistic_id data_correction_request.statistic_id%TYPE;
        l_proposed_value data_correction_request.proposed_value%TYPE;
        l_status data_correction_request.request_status%TYPE;
    BEGIN
        SELECT statistic_id, proposed_value, request_status
        INTO l_statistic_id, l_proposed_value, l_status
        FROM data_correction_request
        WHERE correction_id = p_correction_id;
        IF l_status <> 'APPROVED' THEN
            RAISE_APPLICATION_ERROR(-20003,
                'Correction request must be APPROVED before application.');
        END IF;

        g_current_correction_id := p_correction_id;
        g_allow_fact_dml := TRUE;
        g_allow_correction_apply := TRUE;

        UPDATE agg_crop_statistic
        SET numeric_value = l_proposed_value,
            quality_status = 'CORRECTED',
            updated_at = SYSTIMESTAMP
        WHERE statistic_id = l_statistic_id;

        UPDATE data_correction_request
        SET request_status = 'APPLIED'
        WHERE correction_id = p_correction_id;

        g_allow_fact_dml := FALSE;
        g_allow_correction_apply := FALSE;
        g_current_correction_id := NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            g_allow_fact_dml := FALSE;
            g_allow_correction_apply := FALSE;
            g_current_correction_id := NULL;
            RAISE_APPLICATION_ERROR(-20002, 'Correction request was not found.');
        WHEN OTHERS THEN
            g_allow_fact_dml := FALSE;
            g_allow_correction_apply := FALSE;
            g_current_correction_id := NULL;
            RAISE;
    END;

    FUNCTION f_completeness_pct(
        p_crop_id IN NUMBER DEFAULT NULL,
        p_indicator_id IN NUMBER DEFAULT NULL,
        p_year_number IN NUMBER DEFAULT NULL
    ) RETURN NUMBER IS
        l_total NUMBER;
        l_populated NUMBER;
    BEGIN
        SELECT COUNT(*),
               NVL(SUM(CASE
                   WHEN UPPER(TRIM(s.source_status)) = 'COLLECTED'
                    AND REGEXP_LIKE(TRIM(s.value_raw),
                        '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$')
                    AND s.row_status = 'ACCEPTED'
                   THEN 1 ELSE 0
               END), 0)
        INTO l_total, l_populated
        FROM stage_crop_observation s
        JOIN crop c
          ON UPPER(TRIM(c.crop_name)) = UPPER(TRIM(s.product_name))
        JOIN indicator i
          ON UPPER(TRIM(i.indicator_name)) = UPPER(TRIM(s.indicator_name))
        WHERE (p_crop_id IS NULL OR c.crop_id = p_crop_id)
          AND (p_indicator_id IS NULL OR i.indicator_id = p_indicator_id)
          AND (p_year_number IS NULL
               OR TO_NUMBER(REGEXP_SUBSTR(s.season_year, '[0-9]{4}', 1, 1))
                  = p_year_number);
        IF l_total = 0 THEN
            RETURN NULL;
        END IF;
        RETURN ROUND(100 * l_populated / l_total, 2);
    END;

    FUNCTION f_safe_yield(
        p_area_value IN NUMBER,
        p_quantity_value IN NUMBER,
        p_area_unit IN VARCHAR2,
        p_quantity_unit IN VARCHAR2
    ) RETURN NUMBER IS
        l_area_unit VARCHAR2(30) := LOWER(TRIM(p_area_unit));
        l_quantity_unit VARCHAR2(30) := LOWER(TRIM(p_quantity_unit));
    BEGIN
        IF l_area_unit IS NULL
           OR l_quantity_unit IS NULL
           OR l_area_unit NOT IN ('ha', 'hectare', 'hectares')
           OR l_quantity_unit NOT IN
              ('t', 'mt', 'tonne', 'tonnes', 'metric ton', 'metric tons')
        THEN
            RAISE_APPLICATION_ERROR(-20001,
                'Safe yield requires area in hectares and quantity in metric tonnes.');
        END IF;
        IF p_area_value IS NULL OR p_area_value <= 0
           OR p_quantity_value IS NULL OR p_quantity_value < 0 THEN
            RAISE_APPLICATION_ERROR(-20016,
                'Area must be positive and quantity must be nonnegative.');
        END IF;
        RETURN ROUND(p_quantity_value / p_area_value, 4);
    END;
END pkg_harvest_benchmark;
/

CREATE OR REPLACE TRIGGER trg_agg_restrict_direct_dml
BEFORE INSERT OR UPDATE OR DELETE ON agg_crop_statistic
BEGIN
    IF NOT pkg_harvest_benchmark.f_fact_dml_allowed THEN
        RAISE_APPLICATION_ERROR(-20020,
            'Use PKG_HARVEST_BENCHMARK to change curated statistics.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_agg_audit
AFTER UPDATE OF numeric_value ON agg_crop_statistic
FOR EACH ROW
BEGIN
    INSERT INTO audit_event (
        statistic_id, correction_id, old_value, new_value,
        changed_by, changed_at, change_reason
    )
    SELECT :NEW.statistic_id,
           c.correction_id,
           :OLD.numeric_value,
           :NEW.numeric_value,
           SYS_CONTEXT('USERENV', 'SESSION_USER'),
           SYSTIMESTAMP,
           DBMS_LOB.SUBSTR(c.reason_text, 255, 1)
    FROM data_correction_request c
    WHERE c.correction_id =
          pkg_harvest_benchmark.f_current_correction_id;
END;
/

CREATE OR REPLACE TRIGGER trg_corr_request_validate
BEFORE INSERT OR UPDATE ON data_correction_request
FOR EACH ROW
DECLARE
    l_username VARCHAR2(100) := SYS_CONTEXT('USERENV', 'SESSION_USER');
BEGIN
    IF INSERTING THEN
        IF UPPER(:NEW.requested_by) <> UPPER(l_username)
           OR :NEW.request_status <> 'PENDING'
           OR :NEW.proposed_value IS NULL
           OR :NEW.proposed_value < 0
           OR :NEW.reason_text IS NULL
           OR DBMS_LOB.GETLENGTH(:NEW.reason_text) = 0 THEN
            RAISE_APPLICATION_ERROR(-20021,
                'Correction requests must be valid PENDING requests.');
        END IF;
    ELSE
        IF :OLD.request_status = 'PENDING'
           AND :NEW.request_status IN ('APPROVED', 'REJECTED') THEN
            NULL;
        ELSIF :OLD.request_status = 'APPROVED'
              AND :NEW.request_status = 'APPLIED'
              AND pkg_harvest_benchmark.f_correction_apply_allowed
              AND pkg_harvest_benchmark.f_current_correction_id =
                  :OLD.correction_id THEN
            NULL;
        ELSE
            RAISE_APPLICATION_ERROR(-20024,
                'Invalid correction request status transition.');
        END IF;
    END IF;
END;
/
