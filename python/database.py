import mysql.connector

# Connect to the MySQL database
conn = mysql.connector.connect(
    host="localhost", port=3306, user="root", password="*****", database="db"
)

# Create a cursor object to run SQL queries
cursor = conn.cursor()

# Execute the SQL query
cursor.execute("SELECT * FROM employees")

# Fetch and display all rows from the table
for row in cursor.fetchall():
    print(row)

# Close the cursor
cursor.close()

# Close the database connection.
conn.close()
