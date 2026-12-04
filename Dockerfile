FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .

FROM build AS test
RUN flutter analyze && flutter test

FROM build AS apk
ARG API_URL=http://10.0.2.2:5000
RUN flutter build apk --release --dart-define=API_URL=${API_URL}
