docker stop fetch_data4
docker stop mysql4
docker stop webserver4
docker rm fetch_data4
docker rm mysql4
docker rm webserver4

rm -rf dbdata
