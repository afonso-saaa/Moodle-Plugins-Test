FROM php:8.3-apache

# Instalar dependências necessárias
RUN apt-get update && \
    apt-get install -y git unzip libpng-dev libjpeg-dev libfreetype6-dev \
    libxml2-dev libzip-dev libicu-dev python3 python3-pip curl && \
    docker-php-ext-configure gd --with-jpeg --with-freetype && \
    docker-php-ext-install gd xml zip mysqli opcache intl soap

# Instalar Node.js 22
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g jsdom

# Instalar módulos Python
RUN pip3 install numpy pandas scipy --break-system-packages

# Configurar diretório do Moodle
WORKDIR /var/www/html

# Clonar Moodle (versão 4.4.11)
RUN git clone -b MOODLE_404_STABLE https://github.com/moodle/moodle . && \
    chown -R www-data:www-data /var/www/html

# Instalar plugins CodeRunner
RUN mkdir -p /var/www/html/question/type && \
    cd /var/www/html/question/type && \
    git clone https://github.com/trampgeek/moodle-qtype_coderunner.git coderunner

RUN mkdir -p /var/www/html/question/behaviour && \
    git clone https://github.com/trampgeek/moodle-qbehaviour_adaptive_adapted_for_coderunner.git \
        /var/www/html/question/behaviour/adaptive_adapted_for_coderunner

# Moodledata
RUN mkdir -p /var/www/moodledata && chown -R www-data:www-data /var/www/moodledata

# Apache: ativar rewrite + criar config Moodle
RUN a2enmod rewrite && \
    echo "<Directory /var/www/html>" > /etc/apache2/conf-available/moodle.conf && \
    echo "    AllowOverride All" >> /etc/apache2/conf-available/moodle.conf && \
    echo "    Require all granted" >> /etc/apache2/conf-available/moodle.conf && \
    echo "</Directory>" >> /etc/apache2/conf-available/moodle.conf && \
    a2enconf moodle

CMD ["apache2-foreground"]
