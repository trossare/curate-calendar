FROM node:26.12.1-trixie AS builder
ENV CI=true
RUN npm install -g pnpm@12.15.0
WORKDIR /app
COPY package.json ./
COPY pnpm-workspace.yaml ./
COPY pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile
COPY . .
COPY .env.example .env
RUN pnpm run build
RUN pnpm prune --production

FROM node:26.12.1-trixie
WORKDIR /app
COPY --from=builder /app/build build/
COPY --from=builder /app/node_modules node_modules/
COPY package.json .
COPY --from=builder /app/drizzle drizzle/
EXPOSE 3000
ENV NODE_ENV=production
CMD [ "node", "build" ]
