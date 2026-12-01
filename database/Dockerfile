FROM postgres:16-alpine
COPY 00-roles.sql /docker-entrypoint-initdb.d/00-roles.sql
COPY dump.sql /docker-entrypoint-initdb.d/01-dump.sql
COPY 03-coordinates.sql /docker-entrypoint-initdb.d/03-coordinates.sql
