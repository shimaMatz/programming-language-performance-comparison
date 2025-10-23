# Ruby with Sinatra and Puma
FROM ruby:3.2-alpine

# Install system dependencies
RUN apk add --no-cache \
    build-base \
    curl \
    tzdata

# Create non-root user
RUN addgroup -g 1001 -S rubygroup && \
    adduser -u 1001 -S rubyuser -G rubygroup

# Set working directory
WORKDIR /app

# Copy Gemfile first for better caching
COPY Gemfile Gemfile.lock ./

# Install Ruby gems
RUN bundle config set --local deployment 'true' && \
    bundle config set --local without 'development test' && \
    bundle install --jobs 4 --retry 3

# Copy source code
COPY . .

# Change ownership to non-root user
RUN chown -R rubyuser:rubygroup /app

# Switch to non-root user
USER rubyuser

# Expose port
EXPOSE 8084

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8084/hello || exit 1

# Start the application with Puma server
CMD ["bundle", "exec", "puma", "-p", "8084", "-e", "production", "-t", "8:32", "-w", "4"]