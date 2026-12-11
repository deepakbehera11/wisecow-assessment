FROM ubuntu:22.04

WORKDIR /app

RUN apt-get update && \ 
    apt-get install -y cowsay fortune-mod netcat-openbsd && \
    rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

COPY wisecow.sh .

EXPOSE 4499

CMD ["./wisecow.sh"] 

