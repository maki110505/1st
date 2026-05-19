// migrate_images.js
// Run once: node migrate_images.js
// Updates all product image_url values to bare filenames (e.g. "1.jpg")
// so the backend serves them from /uploads/

const mysql = require('mysql2');

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'M@rkcaples11pogi',
  database: 'flutterdb',
});

db.connect(err => {
  if (err) {
    console.error('Connection error:', err.message);
    process.exit(1);
  }
  console.log('Connected to MySQL');

  // Strip any path prefix and keep only the filename
  // e.g. "assets/images/1.jpg" → "1.jpg"  |  "1.jpg" → "1.jpg"
  db.query('SELECT id, image_url FROM products', (err, rows) => {
    if (err) { console.error(err); db.end(); return; }

    let pending = rows.length;
    if (pending === 0) {
      console.log('No products to update.');
      db.end();
      return;
    }

    rows.forEach(row => {
      const filename = (row.image_url || '').split('/').pop();
      db.query('UPDATE products SET image_url = ? WHERE id = ?',
        [filename, row.id],
        (err) => {
          if (err) console.error(`Failed to update id=${row.id}:`, err.message);
          else console.log(`Updated id=${row.id} → "${filename}"`);
          if (--pending === 0) {
            console.log('Migration complete!');
            db.end();
          }
        }
      );
    });
  });
});
