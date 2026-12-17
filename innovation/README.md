# Agriculture Harvesting Streamlit Innovation

This innovation is a live dashboard connected to an Oracle PDB. It reads Oracle views and calls bind-variable parameterized SQL. It does not bypass Oracle procedures or triggers.

## Features

- Live row counts and average yield
- Yield ranking by crop
- Year-over-year yield comparison
- Area and crop filters
- Read-only Oracle connection

## Setup

1. Install Python 3.11 or later.
2. Create a virtual environment.
3. Install dependencies:
   `pip install streamlit pandas oracledb`
4. Set environment variables for the PDB connection.
5. Run:
   `streamlit run innovation/app.py`

## Oracle Connection Variables

- `ORACLE_USER`
- `ORACLE_PASSWORD`
- `ORACLE_DSN`

Never commit real passwords.
