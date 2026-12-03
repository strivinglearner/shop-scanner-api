# Multi-arch (amd64 + arm64): works on Render and on Oracle Always Free Ampere A1.
FROM ruby:3.3-slim
ENV RAILS_ENV=production BUNDLE_WITHOUT="development:test" RAILS_LOG_TO_STDOUT=1 RAILS_SERVE_STATIC_FILES=1
RUN apt-get update -qq && apt-get install -y --no-install-recommends build-essential libpq-dev libyaml-dev git curl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4
COPY . .
RUN useradd -m app && mkdir -p log tmp storage && chown -R app:app log tmp storage
USER app
EXPOSE 10000
HEALTHCHECK --interval=30s --timeout=5s --start-period=40s CMD curl -fsS http://localhost:${PORT:-10000}/up || exit 1
CMD ["sh", "-c", "bin/rails db:migrate && bin/rails db:seed && bin/rails server -b 0.0.0.0 -p ${PORT:-10000}"]
