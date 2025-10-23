const express = require('express');
const app = express();
const port = 8082;

// Sample users data - in-memory for performance testing
const users = [
    { id: 1, name: "User1", email: "user1@example.com" },
    { id: 2, name: "User2", email: "user2@example.com" },
    { id: 3, name: "User3", email: "user3@example.com" },
    { id: 4, name: "User4", email: "user4@example.com" },
    { id: 5, name: "User5", email: "user5@example.com" },
    { id: 6, name: "User6", email: "user6@example.com" },
    { id: 7, name: "User7", email: "user7@example.com" },
    { id: 8, name: "User8", email: "user8@example.com" },
    { id: 9, name: "User9", email: "user9@example.com" },
    { id: 10, name: "User10", email: "user10@example.com" }
];

// Create a map for O(1) user lookup
const userMap = new Map();
users.forEach(user => {
    userMap.set(user.id, user);
});

// Middleware
app.use(express.json());

// CORS middleware
app.use((req, res, next) => {
    res.header('Access-Control-Allow-Origin', '*');
    res.header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
    res.header('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    
    if (req.method === 'OPTIONS') {
        res.sendStatus(204);
        return;
    }
    
    next();
});

// GET /hello - Simple JSON response
app.get('/hello', (req, res) => {
    res.json({
        message: "Hello World",
        status: "success"
    });
});

// GET /users/:id - Get user by ID
app.get('/users/:id', (req, res) => {
    const id = parseInt(req.params.id);
    
    if (isNaN(id)) {
        return res.status(400).json({
            error: "Invalid user ID"
        });
    }
    
    const user = userMap.get(id);
    if (!user) {
        return res.status(404).json({
            error: "User not found"
        });
    }
    
    res.json(user);
});

// GET /users - Get all users
app.get('/users', (req, res) => {
    res.json(users);
});

// GET /compute - CPU intensive computation
app.get('/compute', (req, res) => {
    // Perform square root calculation 1 million times
    let result = 0;
    for (let i = 0; i < 1000000; i++) {
        result += Math.sqrt(i);
    }
    
    res.json({
        result: result,
        message: "Computation completed",
        iterations: 1000000,
        status: "success"
    });
});

// Health check endpoint
app.get('/health', (req, res) => {
    res.json({
        status: "healthy",
        service: "nodejs-api"
    });
});

// Error handling middleware
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({
        error: "Internal server error"
    });
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({
        error: "Not found"
    });
});

// Start server
app.listen(port, '0.0.0.0', () => {
    console.log(`Node.js API server running on port ${port}`);
    console.log(`Environment: ${process.env.NODE_ENV || 'development'}`);
    console.log(`Memory limit: ${process.env.NODE_OPTIONS || 'default'}`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
    console.log('SIGTERM received, shutting down gracefully');
    process.exit(0);
});

process.on('SIGINT', () => {
    console.log('SIGINT received, shutting down gracefully');
    process.exit(0);
});

module.exports = app;