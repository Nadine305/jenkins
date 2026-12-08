
# Stage 1: Build and test
FROM node:22-alpine AS build

WORKDIR /app

# Copy dependency files
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy application code
COPY src/ ./src/

# Run application test
RUN npm test


# Stage 2: Production image
FROM node:22-alpine AS production

WORKDIR /app

ENV NODE_ENV=production

# Install production dependencies only
COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

# Copy application from build stage
COPY --from=build /app/src ./src/

# Application port
EXPOSE 3000

# Run application
CMD ["npm", "start"]
