FROM golang:1.21-alpine AS build
RUN apk add --no-cache git
WORKDIR /go/src/chaincode
COPY . .
RUN CGO_ENABLED=0 go build -o /chaincode -mod=vendor .

FROM alpine:3.19
COPY --from=build /chaincode /usr/local/bin/chaincode
EXPOSE 9999
CMD ["chaincode"]
