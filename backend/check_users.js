const db = require('./config/db');

async function check() {
  try {
    const [rows] = await db.query('SELECT id, email, name, role FROM users');
    console.log('--- Current Users in Database ---');
    console.log(JSON.stringify(rows, null, 2));
    process.exit(0);
  } catch (error) {
    console.error('Failed to read users:', error);
    process.exit(1);
  }
}

check();
