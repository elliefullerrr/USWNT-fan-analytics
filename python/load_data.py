import pandas as pd
import sqlite3
import os

# Paths
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR = os.path.join(BASE_DIR, 'data')
EXCEL_FILE = os.path.join(DATA_DIR, 'USWNT_Fan_Data.xlsx')
DB_FILE = os.path.join(DATA_DIR, 'uswnt_fans.db')

# Sheet to table mapping
SHEETS = {
    'Fan_Profiles': 'fan_profiles',
    'Ticket_Transactions': 'ticket_transactions',
    'Merch_Transactions': 'merch_transactions',
    'Email_Campaigns': 'email_campaigns',
    'Social_Media': 'social_media',
    'Match_Reference': 'match_reference'
}

def load_data():
    conn = sqlite3.connect(DB_FILE)
    print(f"Connected to database: {DB_FILE}\n")

    for sheet_name, table_name in SHEETS.items():
        df = pd.read_excel(EXCEL_FILE, sheet_name=sheet_name)
        df.to_sql(table_name, conn, if_exists='replace', index=False)
        print(f"Loaded {len(df):,} rows into '{table_name}'")

    conn.close()
    print("\nAll tables loaded successfully.")

if __name__ == '__main__':
    load_data()