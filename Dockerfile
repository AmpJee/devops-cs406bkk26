FROM golang:1.27.3
WORKDIR /app
COPY . .
RUN CGO_ENABLED=0 go build -o /main .
EXPOSE 4444
CMD ["/main"]
