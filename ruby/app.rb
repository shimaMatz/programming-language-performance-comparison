require 'sinatra'
require 'json'

# Configure Sinatra
set :bind, '0.0.0.0'
set :port, 8084
set :environment, :production

# Sample users data - in-memory for performance testing
USERS_DATA = [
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
].freeze

# Create a hash for O(1) user lookup
USERS_HASH = USERS_DATA.each_with_object({}) { |user, hash| hash[user[:id]] = user }.freeze

# CORS middleware
before do
  headers 'Access-Control-Allow-Origin' => '*',
          'Access-Control-Allow-Methods' => ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
          'Access-Control-Allow-Headers' => 'Content-Type, Authorization'
  
  content_type :json
end

# Handle preflight requests
options '*' do
  response.headers['Allow'] = 'HEAD,GET,PUT,POST,DELETE,OPTIONS'
  response.headers['Access-Control-Allow-Headers'] = 'X-Requested-With, X-HTTP-Method-Override, Content-Type, Cache-Control, Accept'
  halt 200
end

# GET /hello - Simple JSON response
get '/hello' do
  {
    message: "Hello World",
    status: "success"
  }.to_json
end

# GET /users/:id - Get user by ID
get '/users/:id' do
  user_id = params[:id].to_i
  
  if user_id <= 0
    status 400
    return { error: "Invalid user ID" }.to_json
  end
  
  user = USERS_HASH[user_id]
  
  if user.nil?
    status 404
    return { error: "User not found" }.to_json
  end
  
  user.to_json
end

# GET /users - Get all users
get '/users' do
  USERS_DATA.to_json
end

# GET /compute - CPU intensive computation
get '/compute' do
  # Perform square root calculation 1 million times
  result = 0.0
  iterations = 1_000_000
  
  iterations.times do |i|
    result += Math.sqrt(i)
  end
  
  {
    result: result,
    message: "Computation completed",
    iterations: iterations,
    status: "success"
  }.to_json
end

# GET /health - Health check endpoint
get '/health' do
  {
    status: "healthy",
    service: "ruby-api"
  }.to_json
end

# Error handlers
not_found do
  content_type :json
  { error: "Not found" }.to_json
end

error do
  content_type :json
  { error: "Internal server error" }.to_json
end

# Graceful shutdown
at_exit do
  puts "Ruby API server shutting down gracefully"
end

if __FILE__ == $0
  puts "Starting Ruby API server on port 8084"
  puts "Environment: #{settings.environment}"
  Sinatra::Application.run!
end