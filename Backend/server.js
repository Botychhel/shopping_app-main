// server.js - COMPLETELY REPLACE THIS FILE
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const compression = require('compression');
require('dotenv').config();
const errorHandler = require('./middleware/errorHandler');

const connectDB = require('./config/database');

// Handle uncaught exceptions at the very top
process.on('uncaughtException', (err) => {
  console.log('UNCAUGHT EXCEPTION! 💥 Shutting down...');
  console.log(err.name, err.message);
  process.exit(1);
});

// Initialize express app
const app = express();

// Connect to database
connectDB();

// Enhanced CORS configuration
app.use(cors({
  origin: function (origin, callback) {
    // Allow requests with no origin (like mobile apps, curl requests)
    if (!origin) return callback(null, true);
    
    const allowedOrigins = [
      'http://localhost:5000',
      'http://10.0.2.2:5000',
      'http://localhost',
      'http://10.0.2.2',
      'http://127.0.0.1',
      'http://192.168.1.100',
      'http://192.168.1.100:5000',
    ];
    
    if (allowedOrigins.indexOf(origin) !== -1 || origin.includes('localhost')) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'Accept', 'Origin'],
}));

app.use(compression());
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Routes
app.use('/api/images', require('./routes/images'));

// Health check
app.get('/api/health', (req, res) => {
  res.json({ 
    status: 'OK', 
    message: 'Image server is running',
    database: mongoose.connection.readyState === 1 ? 'Connected' : 'Disconnected',
    timestamp: new Date().toISOString()
  });
});

// Test route
app.get('/api/test', (req, res) => {
  res.json({ 
    message: 'Backend is working!',
    clientIP: req.ip,
    timestamp: new Date().toISOString()
  });
});

// Root route
app.get('/', (req, res) => {
  res.json({
    message: '🛒 Shopping App Image Server',
    version: '1.0.0',
    endpoints: {
      health: '/api/health',
      test: '/api/test',
      images: '/api/images',
      upload: '/api/images/upload'
    },
    documentation: 'Check /api/health for server status'
  });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found',
    requestedUrl: req.originalUrl
  });
});

// Basic error handling middleware
app.use(errorHandler);

const PORT = process.env.PORT || 5000;

const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`\n🚀 Image server running on port ${PORT}`);
  console.log(`📍 Local: http://localhost:${PORT}`);
  console.log(`📍 Network: http://YOUR_LOCAL_IP:${PORT}`);
  console.log(`📍 Android Emulator: http://10.0.2.2:${PORT}`);
  console.log(`📍 Health Check: http://localhost:${PORT}/api/health\n`);
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (err) => {
  console.log('UNHANDLED REJECTION! 💥 Shutting down...');
  console.log(err.name, err.message);
  server.close(() => {
    process.exit(1);
  });
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('👋 SIGTERM RECEIVED. Shutting down gracefully');
  server.close(() => {
    console.log('💥 Process terminated!');
  });
});

app.use('/api/categories', require('./routes/categories'));
app.use('/api/orders', require('./routes/orders'));

const initializeDefaultCategories = async () => {
  try {
    const Category = require('./models/Category');
    const defaultCategories = [
      {
        name: 'Electronics',
        description: 'Smartphones, Laptops, Tablets and more',
        imageUrl: 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=150&h=150&fit=crop',
        isActive: true,
        sortOrder: 1
      },
      {
        name: 'Clothing',
        description: 'Men, Women and Kids fashion',
        imageUrl: 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=150&h=150&fit=crop',
        isActive: true,
        sortOrder: 2
      },
      {
        name: 'Books',
        description: 'Fiction, Non-fiction, Educational books',
        imageUrl: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=150&h=150&fit=crop',
        isActive: true,
        sortOrder: 3
      },
      {
        name: 'Home & Garden',
        description: 'Furniture, Decor, Kitchen items',
        imageUrl: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=150&h=150&fit=crop',
        isActive: true,
        sortOrder: 4
      }
    ];

    for (const category of defaultCategories) {
      await Category.findOneAndUpdate(
        { name: category.name },
        category,
        { upsert: true, new: true }
      );
    }
    console.log('✅ Default categories initialized');
  } catch (error) {
    console.log('❌ Error initializing categories:', error);
  }
};

// Call after database connection
mongoose.connection.once('open', () => {
  initializeDefaultCategories();
});