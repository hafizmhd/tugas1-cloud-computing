#!/bin/sh
# Run di directory file ini.

docker network create tugas1_net

docker rm -f mysql4

# Run MySQL container
docker container run \
        -dit \
        --name mysql4 \
        --network tugas1_net \
        -v $(pwd)/init.sql:/docker-entrypoint-initdb.d/init.sql \
        -v $(pwd)/dbdata:/var/lib/mysql \
	-e TZ=Asia/Jakarta \
        -e MYSQL_DATABASE=tugas1_db \
        -e MYSQL_PASSWORD=mydb6789tyui \
        -e MYSQL_ROOT_PASSWORD=mydb6789tyui \
        -e MYSQL_ROOT_HOST=% \
        mysql:8.0-debian

docker rm -f fetch_data4
sleep 25
docker container run \
        -dit \
        --name fetch_data4 \
        --network tugas1_net \
	-e TZ=Asia/Jakarta \
        -e LATITUDE='-7.289' \
        -e LONGITUDE='112.7987' \
        -e TZ_NAME='Asia/Bangkok' \
        -e DELAY=3600 \
        -e DB_HOST=mysql4 \
        -e DB_USER=root \
        -e DB_NAME=tugas1_db \
        -e DB_PASS=mydb6789tyui \
        -v $(pwd)/script:/app \
        -w /app \
        python:3.13-slim \
        sh -c "pip install --no-cache-dir requests PyMySQL cryptography && python getWeatherData.py"

docker rm -f webserver4

docker container run \
        -dit \
        --name webserver4 \
        --network tugas1_net \
        -p 3000:3000 \
        -e TZ=Asia/Jakarta \
        -e DB_HOST=mysql4 \
        -e DB_USER=root \
        -e DB_NAME=tugas1_db \
        -e DB_PASS=mydb6789tyui \
        -v $(pwd)/web_dir:/web_app \
        -w /web_app \
        node:22-alpine \
        sh -c "npm install --production && npm run start-prod"

        