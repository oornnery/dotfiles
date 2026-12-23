FROM alpine:3.22

RUN apk add --no-cache freeswitch

COPY freeswitch.xml /etc/freeswitch/freeswitch.xml

USER freeswitch
CMD ["freeswitch", "-nonat", "-nf", "-nc"]
