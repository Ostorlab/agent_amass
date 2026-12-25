FROM golang:1.26-alpine as amass_build
RUN apk --no-cache add git
RUN git clone --depth 1 --branch v4.2.0 https://github.com/OWASP/Amass.git /opt/amass \
    && cd /opt/amass \
    && go get ./... &&  \
    go install ./...

FROM python:3.14-slim as base
FROM base as builder
RUN mkdir /install
WORKDIR /install
COPY requirement.txt /requirement.txt
RUN pip install --prefix=/install -r /requirement.txt


FROM base
RUN apt-get update && apt-get install -y ca-certificates
COPY --from=amass_build /go/bin/amass /bin/amass
COPY --from=builder /install /usr/local
RUN mkdir -p /app/agent
ENV PYTHONPATH=/app
COPY agent /app/agent
COPY ostorlab.yaml /app/agent/ostorlab.yaml
WORKDIR /app
CMD ["python", "/app/agent/amass_agent.py"]
