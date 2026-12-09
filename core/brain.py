"""
brain.py
Database layer for FodderMap

Responsibilities:
- Create and connect to per-project SQLite brains
- Apply the schema
- Provide a clean connection with foreign keys enabled
- Handle init / force-recreate logic
"""

from pathlib import Path
import sqlite3
from datetime import datetime, timezone

# Where the schema lives
SCHEMA_PATH = Path(__file__).parent / "brain_schema.sql"

# Where all project databases will live
DATA_DIR = Path("data")

def get_db_path (project_name: str) -> Path:
    """
    Return the full path to a project's brain database
    Example: get_db_path("myproject") -> data/bullish.db
    """
    return DATA_DIR / f"{project_name}.db"

def get_connection (db_path: Path) -> sqlite3.Connection:
    """
    Open a connection to the given database with the 
    default FodderMap settings
    """
    conn = sqlite3.connect(db_path)
    conn.execute("PRAGMA journal_mode = WAL;")
    conn.execute("PRAGMA synchronous = NORMAL;")
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.execute("PRAGMA busy_timeout = 5000;")
    return conn 

def init_brain (project_name: str, force: bool = False) -> Path:
    """
    Create a new brain database for the given project

    - Creates data/ if it doesn't exist
    - Refuses to overwrite an existing brain unless force=True
    - Applies the schema
    - Writes initial project metadata
    """

    DATA_DIR.mkdir(exist_ok=True)

    db_path = get_db_path(project_name)

    if db_path.exists() and not force:
        raise FileExistsError (
            f"Brain already exists at {db_path}"
            "Use --force to overwrite"
        )

    if db_path.exists() and force:
        db_path.unlink()

    # Create the new database and apply the schema
    conn = get_connection(db_path)

    with open(SCHEMA_PATH, 'r', encoding='utf-8') as f:
        schema_sql = f.read()

    conn.executescript(schema_sql)

    
    return db_path