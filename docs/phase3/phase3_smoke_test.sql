-- Phase III smoke test aligned with docs/phase2/oracle_phase2_schema.sql.
-- Run after the Phase II schema and Phase III implementation.
-- All fixture data is rolled back.

SET SERVEROUTPUT ON

DECLARE
    l_dataset_id source_dataset.dataset_id%TYPE;
    l_batch_id import_batch.batch_id%TYPE;
    l_admin1_id admin_1.admin_1_id%TYPE;
    l_crop_id crop.crop_id%TYPE;
    l_indicator_id indicator.indicator_id%TYPE;
    l_season_id season.season_id%TYPE;
    l_season_year_id season_year.season_year_id%TYPE;
    l_statistic_id agg_crop_statistic.statistic_id%TYPE;
    l_correction_id data_correction_request.correction_id%TYPE;
    l_loaded import_batch.loaded_rows%TYPE;
    l_rejected import_batch.rejected_rows%TYPE;
    l_issue_count NUMBER;
    l_completeness NUMBER;
    l_yield NUMBER;
    l_error_raised BOOLEAN := FALSE;
    l_guard_raised BOOLEAN := FALSE;
BEGIN
    SAVEPOINT phase3_smoke_test;

    INSERT INTO source_dataset (
        dataset_code, dataset_name, source_url
    ) VALUES (
        'PHASE3_TEST_' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3'),
        'Phase 3 smoke test fixture',
        'https://example.invalid/phase3-smoke-test'
    ) RETURNING dataset_id INTO l_dataset_id;

    INSERT INTO import_batch (
        dataset_id, batch_code, file_name, import_status
    ) VALUES (
        l_dataset_id, 'PHASE3_TEST', 'phase3_smoke_test.csv', 'STAGED'
    ) RETURNING batch_id INTO l_batch_id;

    INSERT INTO admin_1 (admin_1_name)
    VALUES ('PHASE3 TEST ADMIN')
    RETURNING admin_1_id INTO l_admin1_id;

    INSERT INTO admin_area (
        fnid, geographic_unit_name, legacy_admin_1_id
    ) VALUES (
        'PHASE3_TEST_AREA', 'PHASE3 TEST AREA', l_admin1_id
    );

    INSERT INTO crop (crop_code, crop_name)
    VALUES ('PHASE3_TEST_CROP', 'Phase 3 Test Crop')
    RETURNING crop_id INTO l_crop_id;

    INSERT INTO indicator (
        indicator_code, indicator_name, allowed_unit, unit_name
    ) VALUES (
        'PHASE3_TEST_IND', 'Phase 3 Test Indicator', 'ha', 'hectare'
    ) RETURNING indicator_id INTO l_indicator_id;

    INSERT INTO season (season_name)
    VALUES ('Season T')
    RETURNING season_id INTO l_season_id;

    INSERT INTO season_year (
        season_id, observation_year, season_year_label
    ) VALUES (
        l_season_id, 2020, 'Season T 2020'
    ) RETURNING season_year_id INTO l_season_year_id;

    INSERT INTO stage_crop_observation (
        batch_id, source_record_id, fnid, product_name, crop_code,
        geographic_unit_name, indicator_name, indicator_code, unit_code,
        season_name, season_year, source_status, value_raw
    ) VALUES (
        l_batch_id, 'TEST-001', 'PHASE3_TEST_AREA',
        'Phase 3 Test Crop', 'PHASE3_TEST_CROP',
        'PHASE3 TEST AREA', 'Phase 3 Test Indicator',
        'PHASE3_TEST_IND', 'ha', 'Season T', 'Season T 2020',
        'Collected', '125.5'
    );

    INSERT INTO stage_crop_observation (
        batch_id, source_record_id, fnid, product_name, crop_code,
        geographic_unit_name, indicator_name, indicator_code, unit_code,
        season_name, season_year, source_status, value_raw
    ) VALUES (
        l_batch_id, 'TEST-002', 'PHASE3_TEST_AREA',
        'Phase 3 Test Crop', 'PHASE3_TEST_CROP',
        'PHASE3 TEST AREA', 'Phase 3 Test Indicator',
        'PHASE3_TEST_IND', 'ha', 'Season T', 'Season T 2020',
        'Not Collected', NULL
    );

    INSERT INTO stage_crop_observation (
        batch_id, source_record_id, fnid, product_name, crop_code,
        geographic_unit_name, indicator_name, indicator_code, unit_code,
        season_name, season_year, source_status, value_raw
    ) VALUES (
        l_batch_id, 'TEST-003', 'PHASE3_TEST_AREA',
        'Phase 3 Test Crop', 'PHASE3_TEST_CROP',
        'PHASE3 TEST AREA', 'Phase 3 Test Indicator',
        'PHASE3_TEST_IND', 't', 'Season T', 'Season T 2020',
        'Collected', '140'
    );

    pkg_harvest_benchmark.p_validate_stage(l_batch_id);

    SELECT loaded_rows, rejected_rows
    INTO l_loaded, l_rejected
    FROM import_batch
    WHERE batch_id = l_batch_id;

    IF l_loaded <> 1 OR l_rejected <> 2 THEN
        RAISE_APPLICATION_ERROR(-20990,
            'Validation counts did not match expected results.');
    END IF;

    SELECT COUNT(*)
    INTO l_issue_count
    FROM data_quality_issue q
    JOIN stage_crop_observation s
      ON s.stage_row_id = q.stage_row_id
    WHERE s.batch_id = l_batch_id;

    IF l_issue_count <> 2 THEN
        RAISE_APPLICATION_ERROR(-20991,
            'Expected a missing-value issue and an invalid-unit issue.');
    END IF;

    pkg_harvest_benchmark.p_refresh_quality_summary(
        l_crop_id, l_indicator_id, 2020
    );

    l_completeness :=
        pkg_harvest_benchmark.f_completeness_pct(
            l_crop_id, l_indicator_id, 2020
        );

    IF l_completeness <> 33.33 THEN
        RAISE_APPLICATION_ERROR(-20992,
            'Completeness percentage was not 33.33.');
    END IF;

    l_yield := pkg_harvest_benchmark.f_safe_yield(50, 100, 'ha', 't');
    IF l_yield <> 2 THEN
        RAISE_APPLICATION_ERROR(-20994,
            'Safe yield calculation returned an unexpected value.');
    END IF;

    BEGIN
        l_yield := pkg_harvest_benchmark.f_safe_yield(50, 100, 'acres', 't');
    EXCEPTION
        WHEN pkg_harvest_benchmark.e_invalid_unit THEN
            l_error_raised := TRUE;
    END;
    IF NOT l_error_raised THEN
        RAISE_APPLICATION_ERROR(-20995,
            'Safe yield did not reject incompatible units.');
    END IF;

    SELECT statistic_id
    INTO l_statistic_id
    FROM agg_crop_statistic
    WHERE batch_id = l_batch_id
      AND source_record_id = 'TEST-001';

    pkg_harvest_benchmark.p_submit_correction(
        l_statistic_id,
        130,
        'Smoke test correction request',
        'Test evidence',
        l_correction_id
    );

    l_error_raised := FALSE;
    BEGIN
        pkg_harvest_benchmark.p_review_correction(
            l_correction_id, 'APPROVED'
        );
    EXCEPTION
        WHEN pkg_harvest_benchmark.e_unauthorized_reviewer THEN
            l_error_raised := TRUE;
    END;
    IF NOT l_error_raised THEN
        RAISE_APPLICATION_ERROR(-20996,
            'Requester was able to approve their own correction.');
    END IF;

    l_error_raised := FALSE;
    BEGIN
        pkg_harvest_benchmark.p_apply_approved_correction(l_correction_id);
    EXCEPTION
        WHEN pkg_harvest_benchmark.e_correction_not_approved THEN
            l_error_raised := TRUE;
    END;
    IF NOT l_error_raised THEN
        RAISE_APPLICATION_ERROR(-20997,
            'Unapproved correction was applied.');
    END IF;

    BEGIN
        UPDATE agg_crop_statistic
        SET numeric_value = 126
        WHERE statistic_id = l_statistic_id;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20020 THEN
                l_guard_raised := TRUE;
            ELSE
                RAISE;
            END IF;
    END;
    IF NOT l_guard_raised THEN
        RAISE_APPLICATION_ERROR(-20998,
            'Direct update to curated fact data was not blocked.');
    END IF;

    ROLLBACK TO phase3_smoke_test;
    DBMS_OUTPUT.PUT_LINE('Phase III smoke tests passed.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase3_smoke_test;
        RAISE;
END;
/
