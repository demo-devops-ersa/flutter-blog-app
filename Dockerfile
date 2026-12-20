FROM ghcr.io/cirruslabs/flutter:3.24.5

WORKDIR /app
COPY pubspec.* ./
RUN flutter pub get
COPY . .

EXPOSE 8082
CMD ["flutter", "run", "-d", "web-server", "--web-hostname=0.0.0.0", "--web-port=8082"]
