const express = require('express');
const mysql = require('mysql2/promise');
const AWS = require('aws-sdk');
const app = express();
const port = 80;

app.use(express.json());

// Database configuration
const dbConfig = {
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME || 'mydb'
};

// S3 configuration
const s3 = new AWS.S3();
const BUCKET_NAME = process.env.S3_BUCKET_NAME;

app.get('/health', (req, res) => {
  res.json({ status: 'ok' });
});

app.get('/products', (req, res) => {
  const products = [
    { id: 1, name: 'Laptop', price: 999 },
    { id: 2, name: 'Phone', price: 699 },
    { id: 3, name: 'Headphones', price: 199 }
  ];
  res.json(products);
});

app.post('/upload', async (req, res) => {
  // Mock upload for simplicity - in real app use multer
  const { fileName, fileContent } = req.body;
  
  try {
    await s3.putObject({
      Bucket: BUCKET_NAME,
      Key: `uploads/${fileName}`,
      Body: fileContent
    }).promise();
    
    res.json({ message: 'File uploaded successfully' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Upload failed' });
  }
});

app.get('/db-check', async (req, res) => {
  try {
    const connection = await mysql.createConnection(dbConfig);
    const [rows] = await connection.execute('SELECT 1 as res');
    await connection.end();
    res.json({ message: 'Database connection successful', result: rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Database connection failed' });
  }
});

app.listen(port, () => {
  console.log(`Server running on port ${port}`);
});
