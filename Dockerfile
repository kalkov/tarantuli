FROM ruby:3.3-slim-trixie AS jekyll

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libssl-dev \
    git \
    && rm -rf /var/lib/apt/lists/*

ARG JEKYLL_UID=1000
ARG JEKYLL_GID=1000
RUN groupadd --gid "${JEKYLL_GID}" jekyll \
    && useradd --create-home --uid "${JEKYLL_UID}" --gid jekyll jekyll \
    && install -d -o jekyll -g jekyll /site \
    && chown -R jekyll:jekyll "$GEM_HOME"

USER jekyll
WORKDIR /site
COPY --chown=jekyll:jekyll Gemfile Gemfile.lock ./
RUN bundle install --jobs 4
COPY docker-entrypoint.sh /usr/local/bin/

EXPOSE 4000
ENTRYPOINT ["bundle", "exec", "jekyll"]
CMD ["--help"]

FROM jekyll AS jekyll-serve
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["bundle", "exec", "jekyll", "serve", "--force_polling", "-H", "0.0.0.0", "-P", "4000"]
