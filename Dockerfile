FROM phusion/passenger-ruby34:latest

# Set environment
ENV HOME=/root \
    PASSENGER_APP_ENV=production \
    RAILS_ENV=production \
    RAILS_SERVE_STATIC_FILES=true

# Enable Nginx
RUN rm -f /etc/service/nginx/down

# Install dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Setup app directory
RUN mkdir -p /home/app/webapp
WORKDIR /home/app/webapp

# Copy Nginx configuration
COPY webapp.conf /etc/nginx/sites-enabled/webapp.conf
RUN rm -f /etc/nginx/sites-enabled/default

# Copy Gemfile first for caching
COPY Gemfile Gemfile.lock /home/app/webapp/
RUN bundle config set --local deployment 'true' && \
    bundle config set --local without 'development test' && \
    bundle install

# Copy application code
COPY . /home/app/webapp/

# Precompile bootsnap and set permissions
RUN bundle exec bootsnap precompile --gemfile app/ lib/ && \
    chown -R app:app /home/app/webapp && \
    chmod -R 755 /home/app/webapp

# Clean up APT when done
RUN apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Use baseimage-docker's init system
CMD ["/sbin/my_init"]
