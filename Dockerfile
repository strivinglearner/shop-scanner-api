FROM ruby:3.3-slim
ENV RAILS_ENV=production BUNDLE_WITHOUT="development:test" RAILS_LOG_TO_STDOUT=1
RUN apt-get update -qq && apt-get install -y --no-install-recommends build-essential libpq-dev libyaml-dev git && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4
COPY . .
EXPOSE 10000
CMD ["sh", "-c", "bin/rails db:migrate && bin/rails db:seed && bin/rails server -b 0.0.0.0 -p ${PORT:-10000}"]
