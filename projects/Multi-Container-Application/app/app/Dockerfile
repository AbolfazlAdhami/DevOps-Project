FROM node:24-alpine

WORKDIR /app

# Install production dependencies
COPY package*.json ./

RUN npm ci --omit=dev

# Copy application source
COPY --chown=node:node src ./src

# Run as non-root user
USER node

EXPOSE 3000

CMD ["npm", "start"]