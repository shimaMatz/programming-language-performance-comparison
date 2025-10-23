# Benchmark container with wrk and other tools
FROM alpine:latest

# Install benchmark tools
RUN apk add --no-cache \
    wrk \
    curl \
    bash \
    jq \
    python3

# Create non-root user
RUN addgroup -g 1001 -S benchgroup && \
    adduser -u 1001 -S benchuser -G benchgroup

# Set working directory
WORKDIR /benchmark

# Copy benchmark scripts
COPY . .

# Change ownership to non-root user
RUN chown -R benchuser:benchgroup /benchmark

# Switch to non-root user
USER benchuser

# Default command
CMD ["bash"]