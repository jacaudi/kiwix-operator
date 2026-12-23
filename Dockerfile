FROM golang:1.27.4@sha256:5f1b98fa02fe396ebce2a0227a0e08309e11792915b9dd2e1f71053d7e7e6666 AS builder
ARG TARGETOS
ARG TARGETARCH
ARG VERSION=dev
ARG COMMIT=none
ARG DATE=unknown

WORKDIR /workspace
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=${TARGETOS:-linux} GOARCH=${TARGETARCH} go build -trimpath \
    -ldflags "-s -w -X main.version=${VERSION} -X main.commit=${COMMIT} -X main.date=${DATE}" \
    -o kiwix-operator ./cmd

FROM ghcr.io/kiwix/kiwix-tools:4.0.0@sha256:96585af44d68af5b845b72556703827500f1badd438bec2ccf4981df97ca59c3
COPY --from=builder /workspace/kiwix-operator /usr/local/bin/kiwix-operator
USER 1000:1000
ENTRYPOINT ["/usr/local/bin/kiwix-operator"]
