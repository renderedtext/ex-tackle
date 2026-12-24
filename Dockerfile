ARG ELIXIR_VERSION
FROM elixir:${ELIXIR_VERSION}-alpine

RUN apk add --no-cache \
  inotify-tools bash make busybox-extras openssh-keygen openssh-client git

RUN mix local.hex --force --if-missing && \
  mix local.rebar --force --if-missing

WORKDIR /app

COPY mix.* .
COPY .formatter.exs ./
RUN mix deps.get

# amqp 3.x does not compile on OTP 28 and the latest 4.x needs OTP 27,
# so the lock stays on 3.x and newer OTP versions opt in to 4.x.
ARG UPDATE_AMQP=false
RUN if [ "$UPDATE_AMQP" = "true" ]; then mix deps.update amqp amqp_client rabbit_common; fi

COPY config ./config
COPY lib ./lib
COPY test ./test
