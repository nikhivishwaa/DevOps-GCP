FROM gcr.io/google.com/cloudsdktool/cloud-sdk:slim

WORKDIR /app

COPY sync.sh .

RUN chmod +x sync.sh

CMD ["./sync.sh"]