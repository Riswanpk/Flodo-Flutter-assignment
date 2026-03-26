#!/usr/bin/env python3
"""
Database migration script to add new columns to tasks table.
Run this script after the server is stopped to upgrade the database.
"""

import sqlite3
import sys
from pathlib import Path


def migrate():
    """Add missing columns to tasks table if they don't exist"""
    db_path = Path(__file__).parent / "tasks.db"
    
    if not db_path.exists():
        print(f"Database not found at {db_path}")
        print("Database will be created automatically on app startup with the correct schema.")
        return
    
    try:
        conn = sqlite3.connect(str(db_path))
        cursor = conn.cursor()
        
        # Get existing columns
        cursor.execute("PRAGMA table_info(tasks)")
        columns = [row[1] for row in cursor.fetchall()]
        
        # Add recurrence column if missing
        if 'recurrence' not in columns:
            print("Adding 'recurrence' column to tasks table...")
            cursor.execute(
                "ALTER TABLE tasks ADD COLUMN recurrence VARCHAR(20) DEFAULT 'None'"
            )
            print("✓ Successfully added 'recurrence' column")
        else:
            print("✓ Column 'recurrence' already exists")
        
        # Add order column if missing
        if 'order' not in columns:
            print("Adding 'order' column to tasks table...")
            cursor.execute(
                "ALTER TABLE tasks ADD COLUMN \"order\" INTEGER DEFAULT 0"
            )
            print("✓ Successfully added 'order' column")
        else:
            print("✓ Column 'order' already exists")
        
        conn.commit()
        conn.close()
        
    except sqlite3.OperationalError as e:
        print(f"✗ Database error: {e}")
        print("Make sure the backend server is stopped before running migration.")
        sys.exit(1)


if __name__ == "__main__":
    print("Starting database migration...")
    try:
        migrate()
        print("\n✅ Migration completed successfully!")
    except Exception as e:
        print(f"\n❌ Migration failed: {e}")
        raise
