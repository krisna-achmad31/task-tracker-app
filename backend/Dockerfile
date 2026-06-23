# Build from the MONOREPO ROOT, not from inside backend/, since this
# backend depends on the sibling ../packages/task_shared path dependency:
#
#   docker build -f backend/Dockerfile -t task-tracker-backend .
#
# NOTE: this Dockerfile was hand-written (not generated via
# `dart_frog build`, since the Dart SDK was unavailable in the environment
# these files were authored in) and has not been build-tested. It follows
# the documented Dart Frog production pattern. After cloning, prefer
# running `dart_frog build` yourself once and diffing its generated
# Dockerfile against this one if something doesn't build cleanly.

FROM dart:stable AS build

ENV PATH="$PATH:/root/.pub-cache/bin"
RUN dart pub global activate dart_frog_cli

WORKDIR /packages/task_shared
COPY packages/task_shared/ .
RUN dart pub get

WORKDIR /app
COPY backend/ .
RUN dart pub get

RUN dart_frog build
RUN dart compile exe build/bin/server.dart -o bin/server

# ---- Runtime stage ----
FROM dart:stable AS runtime

WORKDIR /app
COPY --from=build /app/bin/server /app/bin/server

ENV PORT=8080
EXPOSE 8080

CMD ["/app/bin/server"]
