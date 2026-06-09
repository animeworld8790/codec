# Stage 1: Install dependencies and build client/server modules
FROM node:24-alpine AS builder

WORKDIR /app

# Copy lock files and package specifications
COPY package.json package-lock.json ./
COPY prisma ./prisma/

# Install dependencies with legacy peer flag for React 19 compatibility
RUN npm ci --legacy-peer-deps

# Copy workspace source files
COPY . .

# Generate Prisma Client and compile Next.js production bundle
RUN npx prisma generate
RUN npm run build

# Stage 2: Production runner environment
FROM node:24-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production
ENV PORT=3000

# Install runner security parameters
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# Copy compiled public assets and Next.js server configuration
COPY --from=builder /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static
COPY --from=builder --chown=nextjs:nodejs /app/node_modules ./node_modules
COPY --from=builder --chown=nextjs:nodejs /app/package.json ./package.json

USER nextjs

EXPOSE 3000

# Command to boot Next.js Standalone server
CMD ["node", "server.js"]
