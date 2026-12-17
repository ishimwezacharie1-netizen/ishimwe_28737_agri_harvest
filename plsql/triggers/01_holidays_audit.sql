-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE TABLE holidays (
  holiday_id NUMBER GENERATED ALWAYS AS IDENTITY,
  holiday_date DATE CONSTRAINT nn_holidays_date NOT NULL,
  holiday_name VARCHAR2(100) CONSTRAINT nn_holidays_name NOT NULL,
  CONSTRAINT pk_holidays PRIMARY KEY (holiday_id),
  CONSTRAINT uq_holidays_date UNIQUE (holiday_date),
  CONSTRAINT ck_holidays_midnight CHECK (holiday_date = TRUNC(holiday_date))
) TABLESPACE agriharv_data;

CREATE TABLE audit_log (
  audit_id NUMBER GENERATED ALWAYS AS IDENTITY,
  audit_user VARCHAR2(128) CONSTRAINT nn_audit_user NOT NULL,
  action_time TIMESTAMP DEFAULT SYSTIMESTAMP CONSTRAINT nn_audit_time NOT NULL,
  table_name VARCHAR2(128) CONSTRAINT nn_audit_table NOT NULL,
  operation VARCHAR2(20) CONSTRAINT nn_audit_operation NOT NULL,
  result VARCHAR2(10) CONSTRAINT ck_audit_result CHECK (result IN ('ALLOWED','DENIED')),
  message VARCHAR2(400),
  CONSTRAINT pk_audit_log PRIMARY KEY (audit_id)
) TABLESPACE agriharv_data;

