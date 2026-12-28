FROM ghcr.io/cirruslabs/flutter:stable AS build
# Empty = same-origin API via nginx reverse proxy (Docker).
ARG API_BASE_URL=
WORKDIR /app
COPY pubspec.yaml ./
RUN flutter pub get
COPY . .
RUN flutter build web --release --dart-define=API_BASE_URL=${API_BASE_URL}

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
