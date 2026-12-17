# Phase V - PL/SQL Design Answers

## 1. Business problems

Procedures create and update crop observations. Functions calculate averages, validate values and look up yield rankings. This logic belongs in the database to keep every application on the same rules.

## 2. Data type and size changes

Subprogram parameters use `%TYPE` and table values use `%TYPE` where practical. SQL should avoid fixed positional result assumptions.

## 3. Changing values

Maximum temperature, minimum yield and allowed year ranges use constants or configuration tables rather than hidden application values.

## 4. Oracle errors

Subprograms handle `NO_DATA_FOUND`, `TOO_MANY_ROWS`, `DUP_VAL_ON_INDEX`, `NO_DATA_FOUND` and a project-specific `e_invalid_observation`. Invalid user input is converted to `raise_application_error(-209xx, ...)`.

## 5. Transactions

Procedures do not commit. The calling program controls `COMMIT`, `ROLLBACK` and `SAVEPOINT`.

## 6. Window functions

The analytics rank crops by average yield, compare one year with the previous year and calculate running yield totals.

## 7. Compilation

Run `SHOW ERRORS` and query `user_errors` after each package.

## 8. Naming

Prefixes `pr_`, `fn_`, `pkg_`, `e_`, `p_`, `v_` identify procedures, functions, packages, exceptions, parameters and variables consistently.

