FROM rust:bookworm AS build
WORKDIR /build
COPY Cargo.* build.rs ./
COPY src src
COPY migrations migrations
COPY fixtures fixtures
RUN --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/build/target cargo build --release --locked && cp target/release/vacancy-search-backend /server

FROM python:3.12.9-slim AS api
COPY --from=build /server /usr/local/bin/server
RUN mkdir /data && chown 10001:10001 /data
USER 10001:10001
ENTRYPOINT ["server"]
