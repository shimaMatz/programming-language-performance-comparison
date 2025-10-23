package main

import (
	"math"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
)

// User represents a user in our system
type User struct {
	ID    int    `json:"id"`
	Name  string `json:"name"`
	Email string `json:"email"`
}

// Sample users data - in-memory for performance testing
var users = []User{
	{ID: 1, Name: "User1", Email: "user1@example.com"},
	{ID: 2, Name: "User2", Email: "user2@example.com"},
	{ID: 3, Name: "User3", Email: "user3@example.com"},
	{ID: 4, Name: "User4", Email: "user4@example.com"},
	{ID: 5, Name: "User5", Email: "user5@example.com"},
	{ID: 6, Name: "User6", Email: "user6@example.com"},
	{ID: 7, Name: "User7", Email: "user7@example.com"},
	{ID: 8, Name: "User8", Email: "user8@example.com"},
	{ID: 9, Name: "User9", Email: "user9@example.com"},
	{ID: 10, Name: "User10", Email: "user10@example.com"},
}

// Create a map for O(1) user lookup
var userMap map[int]User

func init() {
	userMap = make(map[int]User)
	for _, user := range users {
		userMap[user.ID] = user
	}
}

// GET /hello - Simple JSON response
func getHello(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"message": "Hello World",
		"status":  "success",
	})
}

// GET /users/:id - Get user by ID
func getUserByID(c *gin.Context) {
	idParam := c.Param("id")
	id, err := strconv.Atoi(idParam)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": "Invalid user ID",
		})
		return
	}

	user, exists := userMap[id]
	if !exists {
		c.JSON(http.StatusNotFound, gin.H{
			"error": "User not found",
		})
		return
	}

	c.JSON(http.StatusOK, user)
}

// GET /users - Get all users
func getUsers(c *gin.Context) {
	c.JSON(http.StatusOK, users)
}

// GET /compute - CPU intensive computation
func getCompute(c *gin.Context) {
	// Perform square root calculation 1 million times
	var result float64
	for i := 0; i < 1000000; i++ {
		result += math.Sqrt(float64(i))
	}

	c.JSON(http.StatusOK, gin.H{
		"result":      result,
		"message":     "Computation completed",
		"iterations":  1000000,
		"status":      "success",
	})
}

func main() {
	// Set Gin to release mode for production
	gin.SetMode(gin.ReleaseMode)
	
	// Create Gin router
	r := gin.Default()

	// Add middleware for CORS and logging
	r.Use(func(c *gin.Context) {
		c.Header("Access-Control-Allow-Origin", "*")
		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Content-Type, Authorization")
		
		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(http.StatusNoContent)
			return
		}
		
		c.Next()
	})

	// API routes
	r.GET("/hello", getHello)
	r.GET("/users/:id", getUserByID)
	r.GET("/users", getUsers)
	r.GET("/compute", getCompute)

	// Health check endpoint
	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status": "healthy",
			"service": "go-api",
		})
	})

	// Start server on port 8081
	r.Run(":8081")
}