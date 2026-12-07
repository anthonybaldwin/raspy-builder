# ebay-mcp 3.x ships no Dockerfile: it is a stdio-only server meant for npx.
# This packages upstream's unmodified source, built from its own lockfile.
# Context is vendor/ebay-mcp. The image has no network listener; run the server
# with `docker exec -i <container> node build/index.js` (or `docker run -i`).
FROM node:24-alpine AS build
WORKDIR /app
RUN npm install --global pnpm@10
COPY package.json pnpm-lock.yaml ./
# --ignore-scripts: skip upstream's husky "prepare" hook and any package scripts.
RUN pnpm install --frozen-lockfile --ignore-scripts
COPY tsconfig.json tsconfig.build.json ./
COPY src ./src
RUN pnpm build
RUN pnpm install --frozen-lockfile --ignore-scripts --prod

FROM node:24-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build /app/package.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/build ./build
USER node
ENTRYPOINT ["node", "build/index.js"]
