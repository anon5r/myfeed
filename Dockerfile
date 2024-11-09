FROM node:lts-alpine AS builder

EXPOSE 3000

WORKDIR /build

#COPY package.json yarn.lock .env tsconfig.json LICENSE scripts src ./
COPY . .

RUN yarn install && yarn build

FROM node:lts-alpine

ENV NODE_ENV production

WORKDIR /app

COPY --chown=node:node --from=builder /build/dist /app
COPY --chown=node:node --from=builder /build/package.json /app/package.json
COPY --chown=node:node --from=builder /build/.env /app/.env

RUN yarn install

USER node
ENTRYPOINT ["/sbin/tini", "--"]
CMD ["node", "/app/index.js"]
