# Build new docker image 'freerider-db-image' from base-image 'mysql:8.4'
# with built-in schema for the FREERIDER_DB database.
# 
FROM mysql:8.4
# 
# Build image 'freerider-db-image':
# - docker build -t freerider-db-image .
# - DOCKER_BUILDKIT=1 docker build -t freerider-db-image .
# 
# Create & Run container 'freerider-db-container':
# - docker run --name freerider-db-container -p 3306:3306 -d freerider-db-image
# - docker-compose up
# 
# Execute commands with container:
# - docker exec -it freerider-db-container bash
# - docker exec -it freerider-db-container mysql -u root FREERIDER_DB
# - docker exec -it mysql-demo-container mysql -u root -e "SHOW DATABASES;"
# - cat db-freerider-data.sql | docker exec -i freerider-db-container mysql -u root FREERIDER_DB
# - docker exec -it freerider-db-container mysql -u root FREERIDER_DB --table -e "select ID, NAME, ADDRESS from CUSTOMER;"
# 
# Clean-up:
# - docker stop freerider-db-container && docker rm freerider-db-container && docker rm freerider-db-image
# 
# Set environment variables for the root user and default database
ENV MYSQL_NATIVE_PASSWORD="ON"
ENV MYSQL_ALLOW_EMPTY_PASSWORD=yes
ENV MYSQL_ROOT_PASSWORD=

# Copy the schema file into the container's entrypoint initialization folder
COPY db-freerider-schema.sql /docker-entrypoint-initdb.d/schema.sql

# Expose the default MySQL port
EXPOSE 3306
