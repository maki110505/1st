const db = require('./config/db');

async function migrate() {
  try {
    console.log('Starting DB migration...');
    
    // Check if 'role' column already exists in 'users' table
    const [columns] = await db.query('SHOW COLUMNS FROM users LIKE "role"');
    
    if (columns.length === 0) {
      console.log('Adding "role" column to "users" table...');
      await db.query('ALTER TABLE users ADD COLUMN role VARCHAR(20) DEFAULT "customer"');
      console.log('"role" column added successfully.');
    } else {
      console.log('"role" column already exists.');
    }
    
    // Set test@example.com as 'admin'
    console.log('Setting test@example.com as admin...');
    const [result] = await db.query('UPDATE users SET role = "admin" WHERE email = ?', ['test@example.com']);
    console.log('Update query finished. Rows affected:', result.affectedRows);
    
    console.log('Migration completed successfully.');
    process.exit(0);
  } catch (error) {
    console.error('Migration failed:', error);
    process.exit(1);
  }
}

migrate();
