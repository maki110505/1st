const mysql = require('mysql2');
const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'M@rkcaples11pogi',
  database: 'flutterdb'
});

db.connect(err => {
  if (err) {
    console.error('Error connecting: ' + err.stack);
    return;
  }
  db.query('SELECT * FROM products', (err, results) => {
    if (err) {
      console.error(err);
    } else {
      console.log('Products found:');
      console.log(JSON.stringify(results, null, 2));
    }
    db.end();
  });
});
