# Lightweight Node.js image
FROM node:22-alpine

# Set the working directory inside the container
WORKDIR /app

# Install dependencies from the lockfile
COPY package*.json ./
RUN npm ci --omit=dev

# Copy the application source code
COPY . .

# Application configuration
ENV NODE_ENV=production
ENV PORT=3000
EXPOSE 3000

# Run the application as a non-root user
USER node

# Start the Express server
CMD ["node", "server.js"]
