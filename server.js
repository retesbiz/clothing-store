const express = require('express');
const cors = require('cors');
const db = require('./db');

const app = express();
const path = require('path');
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'frontend')));

app.get('/categories', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT CategoryID, CategoryName FROM Category ORDER BY CategoryID');
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: 'Error loading categories', error: error.message });
  }
});

app.get('/products', async (req, res) => {
  try {
    const { categoryId, keyword, minPrice, maxPrice } = req.query;

    let sql = `
      SELECT
        p.ProductID,
        p.ProductName,
        p.Description,
        p.Price,
        p.StockQuantity,
        c.CategoryName
      FROM Product p
      JOIN Category c ON p.CategoryID = c.CategoryID
      WHERE 1 = 1
    `;
    const params = [];

    if (categoryId) { sql += ' AND p.CategoryID = ?'; params.push(categoryId); }
    if (keyword)    { sql += ' AND p.ProductName LIKE ?'; params.push(`%${keyword}%`); }
    if (minPrice)   { sql += ' AND p.Price >= ?'; params.push(minPrice); }
    if (maxPrice)   { sql += ' AND p.Price <= ?'; params.push(maxPrice); }

    sql += ' ORDER BY p.ProductID';

    const [products] = await db.query(sql, params);
    res.json(products);
  } catch (error) {
    res.status(500).json({ message: 'Error loading products', error: error.message });
  }
});

app.get('/products/:id', async (req, res) => {
  try {
    const [products] = await db.query(`
      SELECT
        p.ProductID,
        p.ProductName,
        p.Description,
        p.Price,
        p.StockQuantity,
        c.CategoryName,
        a.Username AS AddedByAdmin
      FROM Product p
      JOIN Category c ON p.CategoryID = c.CategoryID
      JOIN Administrator a ON p.AdminID = a.AdminID
      WHERE p.ProductID = ?
    `, [req.params.id]);

    if (products.length === 0) {
      return res.status(404).json({ message: 'Product not found' });
    }

    res.json(products[0]);
  } catch (error) {
    res.status(500).json({ message: 'Error loading product detail', error: error.message });
  }
});

app.post('/users', async (req, res) => {
  try {
    const { Name, Email, Password, PhoneNumber, Address } = req.body;

    const [result] = await db.query(`
      INSERT INTO Customer (Name, Email, Password, PhoneNumber, Address)
      VALUES (?, ?, ?, ?, ?)
    `, [Name, Email, Password, PhoneNumber, Address]);

    res.status(201).json({
      message: 'Customer registered successfully',
      CustomerID: result.insertId
    });
  } catch (error) {
    res.status(500).json({ message: 'Error registering customer', error: error.message });
  }
});

app.post('/users/login', async (req, res) => {
  try {
    const { Email, Password } = req.body;

    const [rows] = await db.query(`
      SELECT CustomerID, Name, Email
      FROM Customer
      WHERE Email = ? AND Password = ?
    `, [Email, Password]);

    if (rows.length === 0) {
      return res.status(401).json({ message: 'Invalid email or password' });
    }

    res.json({ message: 'Login successful', customer: rows[0] });
  } catch (error) {
    res.status(500).json({ message: 'Error logging in', error: error.message });
  }
});

app.post('/orders', async (req, res) => {
  const connection = await db.getConnection();

  try {
    const {
      CustomerID,
      ProductID,
      Quantity,
      Size,
      Color,
      ShippingAddress,
      PaymentMethod
    } = req.body;

    await connection.beginTransaction();

    const [products] = await connection.query(
      'SELECT ProductID, Price, StockQuantity FROM Product WHERE ProductID = ? FOR UPDATE',
      [ProductID]
    );

    if (products.length === 0) {
      await connection.rollback();
      return res.status(404).json({ message: 'Product not found' });
    }

    const product = products[0];
    const quantity = Number(Quantity);

    if (quantity <= 0) {
      await connection.rollback();
      return res.status(400).json({ message: 'Quantity must be greater than 0' });
    }

    if (product.StockQuantity < quantity) {
      await connection.rollback();
      return res.status(400).json({ message: 'Not enough stock available' });
    }

    const subtotal = Number(product.Price) * quantity;
    const totalAmount = subtotal;

    const [orderResult] = await connection.query(`
      INSERT INTO OrderTable (CustomerID, OrderDate, TotalAmount, OrderStatus)
      VALUES (?, NOW(), ?, ?)
    `, [CustomerID, totalAmount, 'Processing']);

    const orderID = orderResult.insertId;

    await connection.query(`
      INSERT INTO Order_Item (OrderID, ProductID, Quantity, Subtotal, Size, Color)
      VALUES (?, ?, ?, ?, ?, ?)
    `, [orderID, ProductID, quantity, subtotal, Size, Color]);

    await connection.query(`
      INSERT INTO Payment (OrderID, PaymentMethod, PaymentStatus, PaymentDate)
      VALUES (?, ?, ?, NOW())
    `, [orderID, PaymentMethod, 'Paid']);

    await connection.query(`
      INSERT INTO Shipment (OrderID, ShippingAddress, ShipmentStatus, TrackingNumber)
      VALUES (?, ?, ?, ?)
    `, [orderID, ShippingAddress, 'Preparing', `TRK${orderID}`]);

    await connection.query(`
      UPDATE Product
      SET StockQuantity = StockQuantity - ?
      WHERE ProductID = ?
    `, [quantity, ProductID]);

    await connection.commit();

    res.status(201).json({
      message: 'Order created successfully',
      OrderID: orderID,
      TotalAmount: totalAmount
    });
  } catch (error) {
    await connection.rollback();
    res.status(500).json({ message: 'Error creating order', error: error.message });
  } finally {
    connection.release();
  }
});

app.get('/orders/customer/:id', async (req, res) => {
  try {
    const [orders] = await db.query(`
      SELECT
        o.OrderID,
        o.OrderDate,
        o.TotalAmount,
        o.OrderStatus,
        p.ProductName,
        oi.Quantity,
        oi.Size,
        oi.Color,
        pay.PaymentStatus,
        s.ShipmentStatus,
        s.TrackingNumber
      FROM OrderTable o
      JOIN Order_Item oi ON o.OrderID = oi.OrderID
      JOIN Product p ON oi.ProductID = p.ProductID
      LEFT JOIN Payment pay ON o.OrderID = pay.OrderID
      LEFT JOIN Shipment s ON o.OrderID = s.OrderID
      WHERE o.CustomerID = ?
      ORDER BY o.OrderDate DESC
    `, [req.params.id]);

    res.json(orders);
  } catch (error) {
    res.status(500).json({ message: 'Error loading order history', error: error.message });
  }
});

app.post('/admin/products', async (req, res) => {
  try {
    const { ProductName, Description, Price, StockQuantity, CategoryID, AdminID } = req.body;

    const [result] = await db.query(`
      INSERT INTO Product (ProductName, Description, Price, StockQuantity, CategoryID, AdminID)
      VALUES (?, ?, ?, ?, ?, ?)
    `, [ProductName, Description, Price, StockQuantity, CategoryID, AdminID || 1]);

    res.status(201).json({
      message: 'Product added successfully',
      ProductID: result.insertId
    });
  } catch (error) {
    res.status(500).json({ message: 'Error adding product', error: error.message });
  }
});

app.put('/admin/products/:id', async (req, res) => {
  try {
    const { StockQuantity } = req.body;

    const [result] = await db.query(`
      UPDATE Product
      SET StockQuantity = ?
      WHERE ProductID = ?
    `, [StockQuantity, req.params.id]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'Product not found' });
    }

    res.json({ message: 'Product stock updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error updating stock', error: error.message });
  }
});

app.delete('/admin/products/:id', async (req, res) => {
  try {
    const [result] = await db.query(
      'DELETE FROM Product WHERE ProductID = ?',
      [req.params.id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'Product not found' });
    }

    res.json({ message: 'Product deleted successfully' });
  } catch (error) {
    res.status(500).json({
      message: 'Error deleting product. Products already used in orders cannot be deleted.',
      error: error.message
    });
  }
});

app.put('/admin/orders/:id', async (req, res) => {
  try {
    const { OrderStatus } = req.body;

    const [result] = await db.query(`
      UPDATE OrderTable
      SET OrderStatus = ?
      WHERE OrderID = ?
    `, [OrderStatus, req.params.id]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'Order not found' });
    }

    if (OrderStatus === 'Shipped') {
      await db.query(`UPDATE Shipment SET ShipmentStatus = 'Shipped' WHERE OrderID = ?`, [req.params.id]);
    } else if (OrderStatus === 'Completed') {
      await db.query(`UPDATE Shipment SET ShipmentStatus = 'Delivered' WHERE OrderID = ?`, [req.params.id]);
    }

    res.json({ message: 'Order status updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error updating order status', error: error.message });
  }
});

app.get('/admin/orders', async (req, res) => {
  try {
    const [orders] = await db.query(`
      SELECT
        o.OrderID,
        c.Name AS CustomerName,
        o.OrderDate,
        o.TotalAmount,
        o.OrderStatus,
        pay.PaymentStatus,
        s.ShipmentStatus
      FROM OrderTable o
      JOIN Customer c ON o.CustomerID = c.CustomerID
      LEFT JOIN Payment pay ON o.OrderID = pay.OrderID
      LEFT JOIN Shipment s ON o.OrderID = s.OrderID
      ORDER BY o.OrderID DESC
    `);

    res.json(orders);
  } catch (error) {
    res.status(500).json({ message: 'Error loading admin orders', error: error.message });
  }
});

app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});
