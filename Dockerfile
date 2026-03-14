FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files for all services
COPY api-gateway/package*.json ./api-gateway/
COPY event-bus/package*.json ./event-bus/
COPY order-service/package*.json ./order-service/
COPY product-service/package*.json ./product-service/
COPY user-service/package*.json ./user-service/

# Install dependencies for all services
RUN cd api-gateway && npm ci --only=production && npm cache clean --force
RUN cd event-bus && npm ci --only=production && npm cache clean --force
RUN cd order-service && npm ci --only=production && npm cache clean --force
RUN cd product-service && npm ci --only=production && npm cache clean --force
RUN cd user-service && npm ci --only=production && npm cache clean --force

# Copy source code
COPY api-gateway/ ./api-gateway/
COPY event-bus/ ./event-bus/
COPY order-service/ ./order-service/
COPY product-service/ ./product-service/
COPY user-service/ ./user-service/

FROM node:18-alpine AS runtime

RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

WORKDIR /app

# Copy built application
COPY --from=builder --chown=nodejs:nodejs /app ./

# Create non-root user directories
RUN chown -R nodejs:nodejs /app

USER nodejs

EXPOSE 3000 3001 3002 3003 3004

CMD ["node", "api-gateway/index.js"]