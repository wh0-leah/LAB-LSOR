FROM kathara/base
RUN apt-get update && apt-get install -y --no-install-recommends nginx \
    && rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default
COPY site/ /var/www/lsor/
COPY lsor.conf /etc/nginx/conf.d/lsor.conf
