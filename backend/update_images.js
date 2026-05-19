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
  
  const updates = [
    { id: 1, img: '1.jpg' },
    { id: 2, img: '2.jpg' },
    { id: 3, img: '3.jpg' }
  ];

  let count = 0;
  updates.forEach(item => {
    db.query('UPDATE products SET image_url = ? WHERE id = ?', [item.img, item.id], (err, results) => {
      if (err) console.error(err);
      count++;
      if (count === updates.length) {
        console.log('All products updated with new image filenames!');
        db.end();
      }
    });
  });
});
