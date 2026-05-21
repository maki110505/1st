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
    const categories = [
      'Electronics',
      'Fashion & Apparel',
      'Footwear',
      'Accessories',
      'Home Appliances',
      'Beauty & Personal Care',
      'Sports Equipment',
    ];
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

    // Ensure name and role columns are present in users table (since it might have pre-existed)
    const [userColumns] = await db.query('SHOW COLUMNS FROM users');
    const userColumnNames = userColumns.map(c => c.Field);
    if (!userColumnNames.includes('name')) {
      await db.query('ALTER TABLE users ADD COLUMN name VARCHAR(255)');
      console.log('Added name column to users table');
    }
    if (!userColumnNames.includes('role')) {
      await db.query("ALTER TABLE users ADD COLUMN role VARCHAR(50) DEFAULT 'customer'");
      console.log('Added role column to users table');
    }

    // Seed default user (ensure test@example.com is admin)
    await db.query(
      'INSERT IGNORE INTO users (email, password, name, role) VALUES (?, ?, ?, ?)',
      ['test@example.com', '123456', 'Mark Caples', 'admin']
    );
    // Seed default customer if not present
    await db.query(
      'INSERT IGNORE INTO users (email, password, name, role) VALUES (?, ?, ?, ?)',
      ['aki@gmail.com', '123456', 'Mark Caples', 'customer']
    );
    console.log('Default users seeded');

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
        stock INT NOT NULL DEFAULT 10,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
      )
    `);
    console.log('Products table OK');

    // Let's check columns for existing products table to ensure category_id, description, and stock are present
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

    if (!columnNames.includes('stock')) {
      await db.query('ALTER TABLE products ADD COLUMN stock INT NOT NULL DEFAULT 10');
      console.log('Added stock column to products table');
    }

    // 4. Update any null category_id or description on existing products to defaults
    const [defaultCat] = await db.query('SELECT id FROM categories LIMIT 1');
    if (defaultCat.length > 0) {
      const defaultId = defaultCat[0].id;
      await db.query('UPDATE products SET category_id = ? WHERE category_id IS NULL', [defaultId]);
      await db.query('UPDATE products SET description = "A high-quality premium product designed for style and comfort." WHERE description IS NULL');
      console.log('Normalized legacy products data');
    }

    // 5. Create cart_items table
    await db.query(`
      CREATE TABLE IF NOT EXISTS cart_items (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        product_id INT NOT NULL,
        quantity INT NOT NULL DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
        UNIQUE KEY user_product (user_id, product_id)
      )
    `);
    console.log('Cart items table OK');

    // 6. Create orders table
    await db.query(`
      CREATE TABLE IF NOT EXISTS orders (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        total_price DECIMAL(10,2) NOT NULL,
        status VARCHAR(50) NOT NULL DEFAULT 'Pending',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    `);
    console.log('Orders table OK');

    // 7. Create order_items table
    await db.query(`
      CREATE TABLE IF NOT EXISTS order_items (
        id INT AUTO_INCREMENT PRIMARY KEY,
        order_id INT NOT NULL,
        product_id INT NOT NULL,
        quantity INT NOT NULL,
        price DECIMAL(10,2) NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
      )
    `);
    console.log('Order items table OK');

    // 8. Create system_settings table
    await db.query(`
      CREATE TABLE IF NOT EXISTS system_settings (
        key_name VARCHAR(255) PRIMARY KEY,
        value_text TEXT
      )
    `);
    console.log('System settings table OK');

    // Seed default settings if not exists
    const [settingsRows] = await db.query('SELECT COUNT(*) AS cnt FROM system_settings');
    if (settingsRows[0].cnt === 0) {
      await db.query(`
        INSERT INTO system_settings (key_name, value_text) VALUES 
        ('shipping_fee', '49.00'),
        ('maintenance_mode', 'false'),
        ('theme_primary_color', '#6366F1')
      `);
      console.log('Default system settings seeded');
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
