# ==========================================
# 1. Build Stage
# ==========================================
FROM node:20-alpine AS builder

WORKDIR /app

# Copy dependency files
COPY package*.json ./

# Install all dependencies (including devDependencies needed for build)
RUN npm ci

# Copy the rest of the application files
COPY . .

# Build the client-side bundle and bundle the server script
RUN npm run build

# ==========================================
# 2. Production Stage
# ==========================================
FROM node:20-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production

# Copy package config files
COPY package*.json ./

# Install ONLY production dependencies to keep the image lightweight
RUN npm ci --only=production

# Copy the compiled production outputs from the builder stage
COPY --from=builder /app/dist ./dist

# The application runs on port 3000
EXPOSE 3000

# Run the compiled backend server
CMD ["npm", "run", "start"]
