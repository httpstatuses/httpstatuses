FROM node:18-alpine AS application

WORKDIR /usr/src/app

FROM application AS application-prod

COPY package.json package-lock.json ./
RUN npm install

COPY .eleventy.js .
COPY contents contents
COPY lib lib
RUN npm run build

ENTRYPOINT ["npm", "run", "build"]

FROM nginx:alpine AS nginx-prod

RUN find /usr/share/nginx/html -delete

COPY ./docker/nginx/conf.d/default.conf /etc/nginx/conf.d

COPY --from=application-prod /usr/src/app/build /usr/share/nginx/html