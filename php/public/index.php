<?php

use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Slim\Factory\AppFactory;
use Slim\Middleware\ErrorMiddleware;

require __DIR__ . '/../vendor/autoload.php';

// Sample users data - in-memory for performance testing
$usersData = [
    ['id' => 1, 'name' => 'User1', 'email' => 'user1@example.com'],
    ['id' => 2, 'name' => 'User2', 'email' => 'user2@example.com'],
    ['id' => 3, 'name' => 'User3', 'email' => 'user3@example.com'],
    ['id' => 4, 'name' => 'User4', 'email' => 'user4@example.com'],
    ['id' => 5, 'name' => 'User5', 'email' => 'user5@example.com'],
    ['id' => 6, 'name' => 'User6', 'email' => 'user6@example.com'],
    ['id' => 7, 'name' => 'User7', 'email' => 'user7@example.com'],
    ['id' => 8, 'name' => 'User8', 'email' => 'user8@example.com'],
    ['id' => 9, 'name' => 'User9', 'email' => 'user9@example.com'],
    ['id' => 10, 'name' => 'User10', 'email' => 'user10@example.com']
];

// Create associative array for O(1) user lookup
$usersHash = [];
foreach ($usersData as $user) {
    $usersHash[$user['id']] = $user;
}

// Create Slim app
$app = AppFactory::create();

// Add error middleware
$errorMiddleware = $app->addErrorMiddleware(false, true, true);

// CORS middleware
$app->add(function (Request $request, $handler) {
    $response = $handler->handle($request);
    
    return $response
        ->withHeader('Access-Control-Allow-Origin', '*')
        ->withHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS')
        ->withHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization')
        ->withHeader('Content-Type', 'application/json');
});

// Handle preflight requests
$app->options('/{routes:.+}', function (Request $request, Response $response) {
    return $response;
});

// GET /hello - Simple JSON response
$app->get('/hello', function (Request $request, Response $response) {
    $data = [
        'message' => 'Hello World',
        'status' => 'success'
    ];
    
    $response->getBody()->write(json_encode($data));
    return $response;
});

// GET /users/{id} - Get user by ID
$app->get('/users/{id}', function (Request $request, Response $response, array $args) use ($usersHash) {
    $userId = (int) $args['id'];
    
    if ($userId <= 0) {
        $data = ['error' => 'Invalid user ID'];
        $response->getBody()->write(json_encode($data));
        return $response->withStatus(400);
    }
    
    if (!isset($usersHash[$userId])) {
        $data = ['error' => 'User not found'];
        $response->getBody()->write(json_encode($data));
        return $response->withStatus(404);
    }
    
    $response->getBody()->write(json_encode($usersHash[$userId]));
    return $response;
});

// GET /users - Get all users
$app->get('/users', function (Request $request, Response $response) use ($usersData) {
    $response->getBody()->write(json_encode($usersData));
    return $response;
});

// GET /compute - CPU intensive computation
$app->get('/compute', function (Request $request, Response $response) {
    // Perform square root calculation 1 million times
    $result = 0.0;
    $iterations = 1000000;
    
    for ($i = 0; $i < $iterations; $i++) {
        $result += sqrt($i);
    }
    
    $data = [
        'result' => $result,
        'message' => 'Computation completed',
        'iterations' => $iterations,
        'status' => 'success'
    ];
    
    $response->getBody()->write(json_encode($data));
    return $response;
});

// GET /health - Health check endpoint
$app->get('/health', function (Request $request, Response $response) {
    $data = [
        'status' => 'healthy',
        'service' => 'php-api'
    ];
    
    $response->getBody()->write(json_encode($data));
    return $response;
});

// 404 handler
$app->map(['GET', 'POST', 'PUT', 'DELETE', 'PATCH'], '/{routes:.+}', function (Request $request, Response $response) {
    $data = ['error' => 'Not found'];
    $response->getBody()->write(json_encode($data));
    return $response->withStatus(404);
});

// Run app
$app->run();