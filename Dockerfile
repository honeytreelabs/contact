FROM docker.io/library/golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS golang

WORKDIR /build
COPY . .

ARG GIT_COMMIT=unknown
ENV CGO_ENABLED=0
RUN go build -ldflags="-X main.buildCommit=${GIT_COMMIT}" cmd/contact/contact.go

FROM docker.io/library/alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS production
RUN addgroup -S -g 10001 contact && adduser -S -D -H -h /nonexistent -s /sbin/nologin -G contact -u 10001 contact
COPY --from=golang /build/contact /contact
USER contact:contact

CMD ["/contact"]
