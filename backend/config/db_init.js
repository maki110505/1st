const db = require('./db');

async function initializeDatabase() {
  console.log('Initializing database...');
  try {
    // 1. Create categories table
    await db.query(`
      CREATE TABLE IF NOT EXISTS categories (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) UNIQUE NOT NULL
      )
    `);
    console.log('Categories table OK');

    // Seed default categories
    const categories = ['Electronics', 'Fashion & Apparel', 'Footwear', 'Accessories'];
    for (const cat of categories) {
      await db.query('INSERT IGNORE INTO categories (name) VALUES (?)', [cat]);
    }
    console.log('Default categories seeded');

    // 2. Create users table
    await db.query(`
      CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        email VARCHAR(255) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        name VARCHAR(255)
      )
    `);
    console.log('Users table OK');

    // Ensure name column is present in users table (since it might have pre-existed)
    const [userColumns] = await db.query('SHOW COLUMNS FROM users');
    const userColumnNames = userColumns.map(c => c.Field);
    if (!userColumnNames.includes('name')) {
      await db.query('ALTER TABLE users ADD COLUMN name VARCHAR(255)');
      console.log('Added name column to users table');
    }

    // Seed default user
    await db.query(
      'INSERT IGNORE INTO users (email, password, name) VALUES (?, ?, ?)',
      ['test@example.com', '123456', 'Mark Caples']
    );
    console.log('Default user seeded');

    // 3. Create products table (if not exists)
    // We want a normalized table with description and category_id referencing categories
    await db.query(`
      CREATE TABLE IF NOT EXISTS products (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        price DECIMAL(10,2) NOT NULL,
        image_url VARCHAR(500),
        description TEXT,
        category_id INT,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
      )
    `);
    console.log('Products table OK');

    // Let's check columns for existing products table to ensure category_id and description are present
    const [columns] = await db.query('SHOW COLUMNS FROM products');
    const columnNames = columns.map(c => c.Field);

    if (!columnNames.includes('description')) {
      await db.query('ALTER TABLE products ADD COLUMN description TEXT');
      console.log('Added description column to products table');
    }

    if (!columnNames.includes('category_id')) {
      await db.query('ALTER TABLE products ADD COLUMN category_id INT');
      // Add foreign key constraint if possible
      try {
        await db.query('ALTER TABLE products ADD FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL');
      } catch (fkErr) {
        console.log('FK already exists or error adding FK constraint:', fkErr.message);
      }
      console.log('Added category_id column to products table');
    }

    // 4. Update any null category_id or description on existing products to defaults
    const [defaultCat] = await db.query('SELECT id FROM categories LIMIT 1');
    if (defaultCat.length > 0) {
      const defaultId = defaultCat[0].id;
      await db.query('UPDATE products SET category_id = ? WHERE category_id IS NULL', [defaultId]);
      await db.query('UPDATE products SET description = "A high-quality premium product designed for style and comfort." WHERE description IS NULL');
      console.log('Normalized legacy products data');
    }

    console.log('Database initialization completed.');
  } catch (error) {
    console.error('Error initializing database:', error);
    throw error;
  }
}

// Allow running directly
if (require.main === module) {
  initializeDatabase().then(() => process.exit(0)).catch(() => process.exit(1));
}

module.exports = initializeDatabase;
