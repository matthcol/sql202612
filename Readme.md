## Start docker
```sh
docker compose up -d postgres  # base PostgreSQL (19)
docker compose up -d pgadmin   # GUI pgadmin4

docker compose up -d oracle # base Oracle Database (26 Free)

docker compose up -d mssql        # base Microsoft SQL Server (sans tables métiers) (2025)
docker compose up -d mssql-init   # initialisation table + data

docker compose up -d mariadb     # base MariaDB (13)

docker compose up -d mysql       # base MySQL (9)
```