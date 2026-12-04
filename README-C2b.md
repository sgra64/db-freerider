<!-- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -->
## C2(b) Building the Database *FREERIDER_DB*

This exercise designs and implements the *FREERIDER_DB* database for the
vehicle reservation system based on the *vehicle reservation* business process.


Steps:

- C2(b).1: [Design the *FREERIDER_DB* Database Schema (ER-Diagram)](#c2b1-design-the-freerider_db-database-schema-er-diagram)

- C2(b).2: [Create the *FREERIDER_DB* Database Project and Implement the Schema](#c2b2-create-the-freerider_db-database-project-and-implement-the-schema)

- C2(b).3: [Data Load](#c2b3-data-load)

- C2(b).4: [Build *Docker*-Image with built-in Database Schema](#c2b4-build-docker-image-with-built-in-database-schema)

- C2(b).5: [Move Database Data into *Volume*](#c2b5-move-database-data-into-volume)

- C2(b).6: [Container-Control: *docker-compose*](#c2b6-container-control-docker-compose)

- C2(b).7: [System Perspective of the *FREERIDER_DB* Database](#c2b7-system-perspective-of-the-freerider_db-database)



<!-- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -->

&nbsp;
---
### C2(b).1 Design the *FREERIDER_DB* Database Schema (ER-Diagram)

Creating a new database (from scratch) starts with designing the schema of the
database.

Consider
[*Use Cases*](https://github.com/sgra64/markup/blob/b16-requirements/README-B1-Use-Cases-Glossary.md)
and the
[*Vehicle Reservation Process*](https://github.com/sgra64/markup/blob/b16-requirements/README-B6-BP-Reservation.md).

Extract relevant information the vehicle reservation system must maintain
for vehicle reservations:

- Identify Entity-types (tables).

- Draw relations between Entity-types with cardinalities (crow foots).

- Identify attributes in each table and chose an SQL data type for each attribute.

- Mark the primary key attribute with `PK`.

- Mark foreign key attributes with `FK`, if any.

- Include a status attribute and name states (see UML State Chart diagramm
    from exercise *B6 (task 5)*).

- Include *created_at* and *updated_at* attributes.

Design and Draw an *ER-Diagram* for the *FREERIDER_DB* (database schema).


<!-- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -->

&nbsp;
---
### C2(b).2 Create the *FREERIDER_DB* Database Project and Implement the Schema

Implementing a database schema means to create SQL-statements that create the
database and the tables within - usually in a file named `db-schema.sql`.

Developing files for a database is done in a project folder.

In your workspaces area, create the database project folder `db-freerider`.
Create a local *git* repository with an empty root commit.
Create a second commit `add .gitignore, .vscode/settings.json` with a file
[*.gitignore*](https://github.com/sgra64/db-freerider/blob/db-build/.gitignore)
and *.vscode/settings.json*.

Within, create file: `.vscode/settings.json` with defining the
[*SQLTools*](https://marketplace.visualstudio.com/items?itemName=mtxr.sqltools)
database connection (install the *SQLTools* extension in *VSCode*, if not yet
been installed):

```json
{
  "sqltools.connections": [
    {
      "name": "mysqld-container",
      "driver": "MySQL",
      "previewLimit": 50,
      "server": "127.0.0.1",
      "port": 3306,
      "database": "",
      "username": "root",
      "password": ""
    }
  ],
  // avoid opening new tabs for result tables
  "sqltools.results.reuseTabs": "connection"
}
```

<!-- 
For development, create a new *MySQL* database container named:
*"freerider-db-container"*:

```sh
# create container 'freerider-db-container' from image 'mysql:8.4'
docker run --name freerider-db-container -d \
    -e MYSQL_ALLOW_EMPTY_PASSWORD=yes \
    -e MYSQL_ROOT_PASSWORD= \
    -p3306:3306 \
    mysql:8.4
```
 -->

Start the (prior) container *"mysqld-container"*, open the *SQL Tools*
extension in *VSCode* and connect to the database server.

In a terminal, log into the database server:

```sh
# log into the MySQL database server in container 'mysqld-container'
docker exec -it mysqld-container mysql -u root
```
```sql
mysql> show databases;
```

There is no database named *FREERIDER_DB* yet:

```
+--------------------+
| Database           |
+--------------------+
| ECOMMERCE_DB       |
| UNI                |
| employees          |
| information_schema |
| mysql              |
| performance_schema |
| sys                |
+--------------------+
```

Open the database connection in *SQLTools* and type into the editor
window in tab *mysqld-container.session.sql*:

```sql
CREATE DATABASE IF NOT EXISTS FREERIDER_DB;
```

Click: *Run on active connection* executing the command in the database.
Verify in the terminal session that the database has been created:

```sql
mysql> show databases;
```
```
+--------------------+
| Database           |
+--------------------+
| ECOMMERCE_DB       |
| FREERIDER_DB       |  <-- new database
| UNI                |
...
```

Click: *Run on active connection* again to verify that no error occurs when
command `CREATE DATABASE IF NOT EXISTS` is executed again
([*idempotency*](https://en.wikipedia.org/wiki/Idempotence) property).

Add to tab *mysqld-container.session.sql*:

```sql
CREATE DATABASE IF NOT EXISTS FREERIDER_DB;
USE FREERIDER_DB;
```

Execute.

Add to tab *mysqld-container.session.sql*:

```sql
CREATE DATABASE IF NOT EXISTS FREERIDER_DB;
USE FREERIDER_DB;

-- Drop tables in reverse creation order, if present
DROP TABLE IF EXISTS CUSTOMER;

-- Create 'CUSTOMER' table
CREATE TABLE CUSTOMER (
    ID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    PRIMARY KEY (ID)
);
```

Execute and re-execute for idempotency. Save content of tab
*mysqld-container.session.sql* into a file named:
`db-freerider-schema.sql` in the project directory.

Continue adding attributes from the ER-Diagram into table *CUSTOMER*
and the other tables, save as `db-freerider-schema.sql`.

Alternatively to developing the schema manually, *AI* can create database
schemata from a prompt specification such as:

- *"Give me a MySQL schema for a simple car reservation database named FREERIDER_DB with a table CUSTOMER. For customer, capture attributes: ID (INT, PK), NAME (VARCHAR(128)), ADDRESS (VARCHAR(255)), CONTACT (VARCHAR(128)), STATUS (enum: active, in_registration, terminated)."*

<!-- 
Give me a MySQL schema for a simple car reservation database named FREERIDER_DB with tables: CUSTOMER, VEHICLE and RESERVATION that capture for table CUSTOMER: ID (INT, PK), NAME (VARCHAR(128)), ADDRESS (VARCHAR(255)), CONTACT (VARCHAR(128)), STATUS (enum: active, in_registration, terminated); for table VEHICLE: ID (PK), MAKE, MODEL, SEATS, CATEGORY (enum: sedan, suv, van, convertible, bike), POWER (enum: gas, diesel, electric, hybrid), STATUS (active, serviced, decommissioned); and for table RESERVATION: ID (PK), CUSTOMER_ID (FK), VEHICLE_ID (FK), BEGIN (TIMESTAMP), END (TIMESTAMP), PICKUP, RETURN, STATUS (enum: inquired, inquiry_confirmed, booked, cancelled).

Generate 100 customer records for database FREERIDER_DB of which are 80% in status active, include CREATED_AT, UPDATED_AT times starting from year 2020. 
\\
Generate 150 vehicle records for database FREERIDER_DB of which are 80% in status active, include CREATED_AT times starting from year 2025.
\\
Generate 250 reservations for database FREERIDER_DB between Nov-1 2026 and June-30 2027 with pickup and return locations at addresses in Berlin, Hamburg, Munich, Dresden, Leipzig, Frankfurt, Prag, Stettin, include airports Berlin-Schönefeld, Frankfurt, Munich, Dresden, Leipzig, Prag.
-->

Save the full database schema in file `db-freerider-schema.sql` and create
database *FREERIDER_DB* in the database server.


<!-- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -->

&nbsp;
---
### C2(b).3 Data Load

*"Data load"* injects data records into tables. For comparable results, a data
set is given to be loaded into the *FREERIDER_DB* database.

Loading the data set may require adjusting your schema.

Try to load sample records startin with the *CUSTOMER* table (timestamps refer to
*CREATED_AT* and *UPDATED_AT* attributes):

```sql
INSERT INTO CUSTOMER (NAME, CONTACT, ADDRESS, STATUS, CREATED_AT, UPDATED_AT) VALUES
    ('Lukas Weber', 'lukas.weber@example.com | +49 30 5550101', 'Bahnhofstraße 12, 14532 Kleinmachnow', 'active', '2020-01-14 09:15:00', '2024-03-10 14:22:00'),
    ('Hannah Becker', 'hannah.becker@example.com | +49 30 5550102', 'Karl-Marx-Straße 44, 14532 Kleinmachnow', 'active', '2020-01-22 11:05:00', '2025-01-18 16:40:00'),
    ('Jonas Hoffmann', 'jonas.hoffmann@example.com | +49 30 5550103', 'Potsdamer Chaussee 8, 14532 Kleinmachnow', 'active', '2020-02-05 08:30:00', '2023-09-12 10:15:00');
```

Next, try to load sample *VEHICLE* records:

```sql
INSERT INTO VEHICLE (MAKE, MODEL, SEATS, CATEGORY, POWER, STATUS, CREATED_AT, UPDATED_AT) VALUES
    ('Volkswagen', 'Golf', 5, 'sedan', 'gas', 'active', '2025-01-03 08:15:00', '2025-01-03 08:15:00'),
    ('Volkswagen', 'ID.3', 5, 'sedan', 'electric', 'active', '2025-01-06 10:30:00', '2025-01-06 10:30:00'),
    ('Volkswagen', 'Tiguan', 5, 'suv', 'hybrid', 'active', '2025-01-09 14:20:00', '2025-01-09 14:20:00');
```

Finally, try to load sample *RESERVATION* records:

```sql
INSERT INTO RESERVATION (CUSTOMER_ID, VEHICLE_ID, `BEGIN`, `END`, PICKUP, `RETURN`, STATUS, CREATED_AT) VALUES
    (1, 1, '2026-11-01 08:00:00', '2026-11-03 18:00:00', 'Alexanderplatz 1, 10178 Berlin', 'Mönckebergstraße 7, 20095 Hamburg', 'booked', '2026-10-15 10:20:00'),
    (2, 2, '2026-11-01 09:30:00', '2026-11-04 16:00:00', 'Airport Berlin-Schönefeld (SXF), Terminal 1, 12529 Schönefeld', 'Marienplatz 8, 80331 München', 'booked', '2026-10-18 14:05:00'),
    (3, 3, '2026-11-02 10:00:00', '2026-11-05 12:00:00', 'Altmarkt 10, 01067 Dresden', 'Augustusplatz 9, 04109 Leipzig', 'booked', '2026-10-20 09:15:00');
```

Demonstrate loaded data:


```sh
# log into the FREERIDER_DB database
docker exec -it mysqld-container mysql -u root FREERIDER_DB
```
```sql
mysql> show tables;
```
```
+------------------------+
| Tables_in_FREERIDER_DB |
+------------------------+
| CUSTOMER               |
| RESERVATION            |
| VEHICLE                |
+------------------------+
```

Run a query for *CUSTOMER*:

```sql
select ID, NAME, ADDRESS from CUSTOMER;
```
```
+----+----------------+------------------------------------------+
| ID | NAME           | ADDRESS                                  |
+----+----------------+------------------------------------------+
|  1 | Lukas Weber    | Bahnhofstraße 12, 14532 Kleinmachnow     |
|  2 | Hannah Becker  | Karl-Marx-Straße 44, 14532 Kleinmachnow  |
|  3 | Jonas Hoffmann | Potsdamer Chaussee 8, 14532 Kleinmachnow |
+----+----------------+------------------------------------------+
```

Run a query for *VEHICLE*:

```sql
select ID, MAKE, MODEL, STATUS from VEHICLE;
```
```
+----+------------+--------+--------+
| ID | MAKE       | MODEL  | STATUS |
+----+------------+--------+--------+
|  1 | Volkswagen | Golf   | active |
|  2 | Volkswagen | ID.3   | active |
|  3 | Volkswagen | Tiguan | active |
+----+------------+--------+--------+
```

Run a query for *RESERVATION* that produces the result table:
<!-- 
```sql
select
    c.NAME,
    v.MAKE AS "FAHRZEUG",
    v.MODEL AS "MODELL",
    DATE_FORMAT(r.BEGIN, '%d.%m.%y %H:%i') AS "AUSLEIHE AM",
    DATE_FORMAT(r.END, '%d.%m.%y %H:%i') AS "RUECKGABE AM",
    TIMESTAMPDIFF(DAY,r.BEGIN,r.END) AS "TAGE"
from CUSTOMER c, VEHICLE v, RESERVATION r
where
    r.ID = c.ID AND
    r.ID = v.ID
order by TIMESTAMPDIFF(DAY, r.BEGIN, r.END) DESC
;
```
-->
```
+----------------+------------+--------+----------------+----------------+------+
| NAME           | FAHRZEUG   | MODELL | AUSLEIHE AM    | RUECKGABE AM   | TAGE |
+----------------+------------+--------+----------------+----------------+------+
| Lukas Weber    | Volkswagen | Golf   | 01.11.26 08:00 | 03.11.26 18:00 |    2 |
| Hannah Becker  | Volkswagen | ID.3   | 01.11.26 09:30 | 04.11.26 16:00 |    3 |
| Jonas Hoffmann | Volkswagen | Tiguan | 02.11.26 10:00 | 05.11.26 12:00 |    3 |
+----------------+------------+--------+----------------+----------------+------+
```

If this works, commit your schema-file with message:
`add db-freerider-schema`.

File [*db-freerider-data.sql*](db-freerider-data.sql) contains more data for the
database. Load *db-freerider-data.sql* into the database server and run a query
that shows reservations with `> 5` Tagen Reservierungsdauer, sortiert nach der
Dauer der Ausleihe:

<!-- 
```sql
select
    c.NAME,
    v.MAKE AS "FAHRZEUG",
    v.MODEL AS "MODELL",
    DATE_FORMAT(r.BEGIN, '%d.%m.%y %H:%i') AS "AUSLEIHE AM",
    DATE_FORMAT(r.END, '%d.%m.%y %H:%i') AS "RUECKGABE AM",
    TIMESTAMPDIFF(DAY,r.BEGIN,r.END) AS "TAGE"
from CUSTOMER c, VEHICLE v, RESERVATION r
where
    r.ID = c.ID AND
    r.ID = v.ID AND
    TIMESTAMPDIFF(DAY, r.BEGIN, r.END) > 5
    order by TIMESTAMPDIFF(DAY, r.BEGIN, r.END) DESC
;
```
-->

```
+-----------------+----------+----------------+----------------+----------------+------+
| NAME            | FAHRZEUG | MODELL         | AUSLEIHE AM    | RUECKGABE AM   | TAGE |
+-----------------+----------+----------------+----------------+----------------+------+
| Jule Ziegler    | Ford     | Focus          | 21.12.26 14:25 | 02.01.27 18:10 |   12 |
| Marlon Engel    | Ford     | Mustang        | 22.12.26 08:30 | 02.01.27 10:40 |   11 |
| Carolin Frank   | Skoda    | Enyaq          | 27.12.26 13:15 | 04.01.27 16:30 |    8 |
| Sina Roth       | Opel     | Zafira Life    | 29.12.26 11:50 | 05.01.27 14:45 |    7 |
| Levi Scholz     | Kia      | Sportage       | 20.12.26 09:10 | 26.12.26 12:00 |    6 |
| Lotta Baumann   | Ford     | Transit Custom | 23.12.26 12:05 | 29.12.26 15:20 |    6 |
| Moritz Bergmann | Opel     | Astra          | 28.12.26 08:20 | 03.01.27 11:00 |    6 |
| Ferdinand Beck  | Mazda    | MX-5           | 30.12.26 14:10 | 05.01.27 17:20 |    6 |
+-----------------+----------+----------------+----------------+----------------+------+
8 rows in set (0.00 sec)
```

If this works, commit your data-file with message:
`add db-freerider-data`.

Show the commit-log:

```
ddda19e (HEAD -> main) add db-freerider-data.sql    <-- data-file
c6d2975 add db-freerider-schema.sql                 <-- schema-file
302403e add .gitignore, .vscode/settings.json
8b51f67 root commit (empty)
```

You can always fall-back to both working files.


<!-- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -->

&nbsp;
---
### C2(b).4 Build *Docker*-Image with built-in Database Schema

So far, the database schema requires separate loading - otherwise, database
*FREEREDER_DB* and its tables do not exist.
While this is convenient during database-development, production systems prefer
a stable schema and a pre-existing database.

This can be achieved by baking the schema into a *Docker* image from which the
database server starts.

Stop the container with the running database *"mysqld-container"*.

Install files [*Dockerfile*](Dockerfile) and [*Makefile*](Makefile)
into the project directory.

[*Dockerfile*](Dockerfile) is used to build the *Docker* image.
[*Makefile*](Makefile) defines steps of the build-process for build tool
<!-- [*make*](https://en.wikipedia.org/wiki/Make_(software)) -->
[*make*](https://wiki.osdev.org/Makefile)
that is widely used in software development, specifically for *C* and *C++*.
*Make* is also used to automate broader build-processes, for instance to build
*Docker* images.
*Yigit Ogun's* article
[*"What is Makefile and make? How do we use it?"*](https://medium.com/@ayogun/what-is-makefile-and-make-how-do-we-use-it-3828f2ee8cb)
provides a good 5-min introduction.

[*Dockerfile*](Dockerfile) defines how another image is build based on an
existing base-image (here: *mysql:8.4*). After naming the base-image with
`FROM`, steps are described that are added to the base-image and define the
new created image.


```Dockerfile
# Build new docker image 'freerider-db-image' from base-image 'mysql:8.4'
# with built-in schema for the FREERIDER_DB database.
# 
FROM mysql:8.4

# Set environment variables for the root user and default database
ENV MYSQL_NATIVE_PASSWORD="ON"
ENV MYSQL_ALLOW_EMPTY_PASSWORD=yes
ENV MYSQL_ROOT_PASSWORD=

# Copy the schema file into the container's entrypoint initialization folder
COPY db-freerider-schema.sql /docker-entrypoint-initdb.d/schema.sql

# Expose the default MySQL port
EXPOSE 3306

```

To create the new image named *freerider-db-image*, the command ist
used:

```sh
# create new docker image named 'freerider-db-image' using
# 'Dockerfile' which is assumed in the current '.' folder
# 
docker build -t freerider-db-image .

# show the new image
docker image ls freerider-db-image
```
```
IMAGE                      ID           DISK USAGE CONTENT SIZE
freerider-db-image:latest  c9a699d8adfa      810MB           0B
```

*Make* can also be used to create the image:

```sh
# show available 'make' targets
make 
```
```
Makefile to build Docker images and to create, start and stop containers:
 - make build-image    ; build new docker image using 'Dockerfile'
 - make create         ; create & start container based on the built image
 - make status         ; show container status
 - make start          ; start container
 - make stop           ; stop running container
 - make clean-up       ; force container to stop, remove container and image
 - make help           ; show help message (default)
```

The command to build the image is:

```sh
# show commands to be executed (only show)
make build-image -n
```
```
docker rm -f mysql-demo-container &&
    docker rmi -f mysql-demo-image:latest 2>/dev/null
DOCKER_BUILDKIT=0  docker build -t mysql-demo-image:latest . &&
    echo -e -n "\ncreated image:" && docker images mysql-demo-image:latest

docker rm -f freerider-db-container &&
    docker rmi -f freerider-db-image:latest 2>/dev/null
DOCKER_BUILDKIT=0 docker build -t freerider-db-image:latest . &&
    echo -e -n "\ncreated image:" && docker images freerider-db-image:latest
```

Commands show that *make* removes an possibly existing image first before
creating the new one:

```sh
# build image 'freerider-db-image' using 'make'
make build-image
```

Furthermore, the container can be created with:

```sh
# create container 'freerider-db-container' using 'make'
make create
```

Creating the container manually would be:

```sh
# create container 'freerider-db-container' via CLI
docker run --name freerider-db-container \
    -p 3306:3306 -d \
    freerider-db-image:latest
```

Test that container *freerider-db-container* is running and the database
process *mysqld* wihtin:

```sh
docker top freerider-db-container
```
```
UID           PID         PPID            C
STIME         TTY         TIME            CMD
999           1619        1594            1
21:48         ?           00:00:02        mysqld    <-- database process
```

Test that the database *FREERIDER_DB* is present with tables:

```sh
# execute "show tables" in database 'FREERIDER_DB' (no data is present yet)
docker exec -it freerider-db-container mysql -u root FREERIDER_DB --table \
    -e "show tables"
```
```
+------------------------+
| Tables_in_FREERIDER_DB |
+------------------------+
| CUSTOMER               |
| RESERVATION            |
| VEHICLE                |
+------------------------+
```

Load data from [*db-freerider-data*](db-freerider-data) and run the query:
<!-- 
```sh
# load data into database 'FREERIDER_DB'
cat db-freerider-data.sql | \
    docker exec -i freerider-db-container mysql -u root FREERIDER_DB
```
 -->

```sh
# run query in database 'FREERIDER_DB'
docker exec -i freerider-db-container mysql -u root FREERIDER_DB --table <<'EOF'
    select
        c.NAME,
        v.MAKE AS "FAHRZEUG",
        v.MODEL AS "MODELL",
        DATE_FORMAT(r.BEGIN, '%d.%m.%y %H:%i') AS "AUSLEIHE AM"
    from CUSTOMER c, VEHICLE v, RESERVATION r
    where
        r.ID = c.ID AND
        r.ID = v.ID
        LIMIT 10;
EOF
```
```
+------------------+---------------+-----------+----------------+
| NAME             | FAHRZEUG      | MODELL    | AUSLEIHE AM    |
+------------------+---------------+-----------+----------------+
| Lukas Weber      | Volkswagen    | Golf      | 01.11.26 08:00 |
| Hannah Becker    | Volkswagen    | ID.3      | 01.11.26 09:30 |
| Jonas Hoffmann   | Volkswagen    | Tiguan    | 02.11.26 10:00 |
| Mia Schäfer      | Volkswagen    | Multivan  | 02.11.26 14:00 |
| Leon Koch        | BMW           | 320i      | 03.11.26 07:30 |
| Emma Bauer       | BMW           | iX3       | 03.11.26 11:00 |
| Finn Richter     | BMW           | Z4        | 04.11.26 08:45 |
| Sofia Klein      | BMW           | R 1250 GS | 04.11.26 12:15 |
| Noah Wolf        | Mercedes-Benz | C 200     | 05.11.26 09:00 |
| Emilia Schröder  | Mercedes-Benz | EQA       | 05.11.26 15:00 |
+------------------+---------------+-----------+----------------+
```

In order to run the query in *SQLTools*, the database connection to the
new database must be added in *.vscode/settings.json*:

```json
{
  "sqltools.connections": [
    {
      "name": "freerider-db",
      "driver": "MySQL",
      "previewLimit": 50,
      "server": "127.0.0.1",
      "port": 3306,
      "database": "FREERIDER_DB",
      "username": "root",
      "password": ""
    }, {
      "name": "mysqld-container",
      "driver": "MySQL",
      "previewLimit": 50,
      "server": "127.0.0.1",
      "port": 3306,
      "database": "",
      "username": "root",
      "password": ""
    }
  ],
  // avoid opening new tabs for result tables
  "sqltools.results.reuseTabs": "connection"
}
```

Open the new connection in *SQLTools* and run the query.

If all works, commit changes with message:
`build 'freerider-db' from 'freerider-db-image'`:

```sh
# show modifications
git status --short
```
```
 M .vscode/settings.json    <-- commit changed file
?? Dockerfile               <-- commit new file
?? Makefile                 <-- commit new file
```


<!-- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -->

&nbsp;
---
### C2(b).5 Move Database Data into *Volume*

So far, the database (storage) has been stored in the read-write image that is
associated with the container. When the container is destroyed, that image is
gone and database data with it.

Article by *Haripriya Veluchamy*:
[*"Docker Volumes and Data Persistence: Managing State in Containers"*](https://dev.to/techwithhari/docker-volumes-and-data-persistence-managing-state-in-containers-21ge)
uses the word
[*"ephemeral"*](https://translate.google.com/?sl=en&tl=de&text=The%20Ephemeral%20Nature%20of%20Containers&op=translate)
(or *"volatile"*) to describe this behavior of *"state"* (data, files)
being stored *"in a container"*.

To solve the problem, important data should not be kept *"in a container"*,
but moved somewhere else.

A *"Volume"* historically referred to a *"logical disk"*. A *"hard disk"* or
[*"hard disk drive"*](https://en.wikipedia.org/wiki/Hard_disk_drive)
has been a device to store data permanently.

<img src="https://m.media-amazon.com/images/W/BW_MEDIAX_AVIF_MEASUREMENT_1306696-T4/images/I/61DMvd4TGJL._AC_SL1200_.jpg" alt="Description of image" width="200" />


*Logical disk* started as a partition of a physical *disk* which allowed to
split *hard disk* into multiple smaller disks, e.g. to install different
operating systems.

With the introduction of
[*"racked storage"*](https://medium.com/@sushantmaheshwari/data-center-racks-d284b3d085f),
*storage arrays* in larger data centers and
[*"Redundant Array of Independent Disks (RAID)"*](https://www.hostflash.de/blog/server/was-bedeutet-raid-und-welchen-modus-sollte-ich-waehlen.html)
<!-- (https://en.wikipedia.org/wiki/RAID) -->
data was decoupled from physical devices and no longer resided on
individual disk drives that could fail and data was lost. Data resided in
*"logical volumes"* created in software as units of storage, e.g. of
1 TByte capacity.
An example is the
[*HPE 46TB Storage Array*](https://buy.hpe.com/de/de/storage/disk-storage-systems/msa-storage/hpe-msa-2070-sff-2x10-25gbe-iscsi-4%E2%80%91port-cntrl-12x3-84tb-ssd-4x10gb-iscsi-xcvr-46tb-storage-array/p/p76569-b25)
<!-- (https://buy.hpe.com/de/de/search?q=STorAGE:relevance:facet_sctype:Storage&text=STorAGE) -->

<img src="https://miro.medium.com/v2/resize:fit:1400/format:webp/1*0HcyEjUPxd2ewoFAXB9w3w.jpeg" alt="Description of image" width="200" />

<img src="https://assets.ext.hpe.com/is/image/hpedam/s00013664?$zoom$#.png" alt="Description of image" width="200" />

A *RAID system* or *storage array* allows to dynamically create *volumes*
as logical units of storage and distributes *volume data* redundantly across
a larger number of internal (physical) storage or memory devices that can each
fail at any time. Redundancy prevents loosing *volume data*.


Docker adopted the concept the concept of a *"volume"* as a
*"place to store or access data"* from a container. *Volumes* in docker can
be created using command:

```sh
# create new volume named 'freerider-db-volume'
docker volume create freerider-db-volume
```

*Volumes* created this way are stored as (blob)-files in the filesystem of
the host system. When a *Volume* is attached to a container (*"volume mount"*),
its filesystem is *"mounted"* in the container at a specified path (*"mount point"*).

Article [*"Understanding Docker Volumes: A Comprehensive Guide"*](https://therahulsarkar.medium.com/understanding-docker-volumes-a-comprehensive-guide-46339aa9ac53)
provides a good introduction and more detail.


&nbsp;

Stop and remove container *freerider-db-container* (not the image
*freerider-db-image*).

Re-create the container *freerider-db-container*, now with volume
*freerider-db-volume* mounted into the container where the database
process stores the database under path: `/var/lib/mysql`:

```sh
# create container 'freerider-db-container' with volume mount (-v)
docker run --name freerider-db-container \
    -p 3306:3306 -d \
    -v freerider-db-volume:/var/lib/mysql \
    freerider-db-image
```


Test that the database *FREERIDER_DB* is present with tables:

```sh
# execute "show tables" in database 'FREERIDER_DB' (no data is present yet)
docker exec -it freerider-db-container mysql -u root FREERIDER_DB --table \
    -e "show tables"
```
```
+------------------------+
| Tables_in_FREERIDER_DB |
+------------------------+
| CUSTOMER               |
| RESERVATION            |
| VEHICLE                |
+------------------------+
```

Load data from [*db-freerider-data*](db-freerider-data) and run the query:
<!-- 
```sh
# load data into database 'FREERIDER_DB'
cat db-freerider-data.sql | \
    docker exec -i freerider-db-container mysql -u root FREERIDER_DB
```
 -->

```sh
# run query in database 'FREERIDER_DB'
docker exec -i freerider-db-container mysql -u root FREERIDER_DB --table <<'EOF'
    select
        c.NAME,
        v.MAKE AS "FAHRZEUG",
        v.MODEL AS "MODELL",
        DATE_FORMAT(r.BEGIN, '%d.%m.%y %H:%i') AS "AUSLEIHE AM"
    from CUSTOMER c, VEHICLE v, RESERVATION r
    where
        r.ID = c.ID AND
        r.ID = v.ID
        LIMIT 10;
EOF
```
```
+------------------+---------------+-----------+----------------+
| NAME             | FAHRZEUG      | MODELL    | AUSLEIHE AM    |
+------------------+---------------+-----------+----------------+
| Lukas Weber      | Volkswagen    | Golf      | 01.11.26 08:00 |
| Hannah Becker    | Volkswagen    | ID.3      | 01.11.26 09:30 |
| Jonas Hoffmann   | Volkswagen    | Tiguan    | 02.11.26 10:00 |
| Mia Schäfer      | Volkswagen    | Multivan  | 02.11.26 14:00 |
| Leon Koch        | BMW           | 320i      | 03.11.26 07:30 |
| Emma Bauer       | BMW           | iX3       | 03.11.26 11:00 |
| Finn Richter     | BMW           | Z4        | 04.11.26 08:45 |
| Sofia Klein      | BMW           | R 1250 GS | 04.11.26 12:15 |
| Noah Wolf        | Mercedes-Benz | C 200     | 05.11.26 09:00 |
| Emilia Schröder  | Mercedes-Benz | EQA       | 05.11.26 15:00 |
+------------------+---------------+-----------+----------------+
```

At this point, data of database *FREERIDER_DB* has been secured in
volume *freerider-db-volume* and no longer depends on the existence
of the container. The container can be destroyed and recreated with
no data being lost.


<!-- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -->

&nbsp;
---
### C2(b).6 Container-Control: *docker-compose*

*Docker-compose* is a command-line tool for defining and running multi-container
arrangements using a single *YAML* configuration file, typically named
*compose.yaml* or [*docker-compose.yml*](docker-compose.yml):

```yaml
# Container arrangement ("services") for the freerider vehicle
# reservation system.
name: freerider
# 
services:
# 
  # 'mysqld' container with the 'FREERIDER_DB' database.
  freerider-db:
    container_name: db-container
    build:
      context: .
      dockerfile: Dockerfile
    image: freerider-db-image:latest
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: 
      MYSQL_DATABASE: FREERIDER_DB
    ports:
      - "3306:3306"
    volumes:
      - freerider-db-vol:/var/lib/mysql

# Volume that contains the 'FREERIDER_DB'.
volumes:
  freerider-db-vol:
```

Instead of starting individual containers with multiple docker commands and
wiring networks or storage volumes manually, a central file is used to declare
the entire arrangement and manage its lifecycle with simple commands.

The *.yaml* description defines the build-process of the container image
and the container and controls the
[*container startup-order*](https://docs.docker.com/compose/how-tos/startup-order/)
of containers.

*Docker-compose CLI*:

- [*https://docs.docker.com/reference/cli/docker/compose*](https://docs.docker.com/reference/cli/docker/compose).


Test *docker-compose* is installed and on the *PATH*:

```sh
docker-compose --version
```
```
Docker Compose version v5.7.0
```

If this is not working, make sure the Docker installation directory is
on the *PATH*:

```sh
# Docker installation directory
export DOCKER_HOME="/c/Program Files/Docker/Docker"
export PATH="${PATH}:${DOCKER_HOME}/resources/bin"
```

*Docker-compose* provides control operations, also called *"lifecycle"*
operations:

```sh
# build, create and start-up all containers (in order)
docker-compose up -d

# stop all containers (in order)
docker-compose stop

# remove all containers (must be stopped)
docker-compose rm

# stops and removes containers and networks (-v also deletes volumes)
docker-compose down


# 'log-into' the database
docker exec -it db-container mysql -u root FREERIDER_DB

# data-load into the database
cat db-freerider-data.sql | docker exec -i db-container mysql -u root


# further commands
docker-compose ps           # shows running containers and status for the project
docker-compose logs -f      # streams live logs from all services (or append a service name to filter)
docker-compose exec <container> bash    # opens an interactive shell inside a running service container
```

Other containers can be added to the arrangement such as for *endpoint services*.


<!-- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -->

&nbsp;
---
### C2(b).7 System Perspective of the *FREERIDER_DB* Database

While *"logical architecture"* describes

- *functional components* of a system,

- their *interfaces*;

- the *data model*, e.g. the database schema, and

- *business processes* and *interactions*,

as abstraction from the underlying technical elements, *"technical architecture"*
describes this this perspective in terms of:

- *compute* elements (*servers* and/or *containers*),

- *processes* executing on compute elements,

- *storage* (volumes) and

- *network* connections.


&nbsp;

Consider the command to load data into the database:

```sh
# load data into database 'FREERIDER_DB'
cat db-freerider-data.sql | \
    docker exec -i freerider-db-container mysql -u root FREERIDER_DB
```

1. How many processes are involved?

1. Draw a sketch with that shows processes, where they execute, the volume
    and how elements are connected as a technical perspective.

1. What would change in the drawing when *freerider-db-container* would
    move from your laptop to
    [*Microsoft Azure*](https://azure.microsoft.com/de-de),
    [*Amazon AWS/EC2*](https://aws.amazon.com/de),
    [*Hetzner*](https://www.hetzner.com/de/cloud) or
    [*schwarz digits*](https://schwarz-digits.de/ueber-uns)
    Cloud?

1. Can you provide a command that loads the data file
    *db-freerider-data.sql* into the database that is running at
    *Amazon AWS/EC2* cloud?

1. Can *VSCode / SQLTools* connect to a database running at
    *Amazon AWS/EC2* cloud?

<!-- 
Gemini: "How do I configure SQLTools in VS Code to connect to an EC2 MySQL database over an SSH tunnel?"
# 
ssh -i ~/.ssh/your-key.pem -N -L 3307:127.0.0.1:3306 ubuntu@YOUR_EC2_PUBLIC_IP
 -->


<!-- 
```
Build image 'freerider-db-image':
- docker build -t freerider-db-image .
- DOCKER_BUILDKIT=1 docker build -t freerider-db-image .

Create & Run container 'freerider-db-container':
- docker run --name freerider-db-container -p 3306:3306 -d freerider-db-image
- docker-compose up

Execute commands with container:
- docker exec -it freerider-db-container bash
- docker exec -it freerider-db-container mysql -u root FREERIDER_DB
- docker exec -it mysql-demo-container mysql -u root -e "SHOW DATABASES;"
- cat db-freerider-data.sql | docker exec -i freerider-db-container mysql -u root FREERIDER_DB
- docker exec -it freerider-db-container mysql -u root FREERIDER_DB --table -e "select ID, NAME, ADDRESS from CUSTOMER LIMIT 10;"

Clean-up:
- docker stop freerider-db-container && docker rm freerider-db-container && docker rm freerider-db-image
```
 -->

<!-- 
A new docker *image* is build using a *"Dockerfile"*.

Ask *Gemini* to help:

1. *Gemini:* Give me a Dockerfile that includes a mysql 8.4 database named
    demo_DB and create a schema.sql file that is deployed into the database.

1. *Gemini:* Give me the command to create a docker image named 'mysql-demo-image'.

1. *Gemini:* Give me the command to create a container named 'mysql-demo-container'
    from that image.

1. *Gemini:* Give me a docker-compose.yaml file that uses 'mysql-demo-image'
    and 'mysql-demo-container'.

1. *Gemini:* Give me a .vscode/settings.json file that includes a connection for
    the *VSCode* SQL-Tools extension.
-->

<!-- 
DOCKER_BUILDKIT=0 docker build -t mysql-demo-image .
DOCKER_BUILDKIT=1 docker build -t mysql-demo-image .
# 
# install buildx - CLI-plugin:
# 
# Windows (installs to: C:\Users\svgr2\.docker\cli-plugins\docker-buildx.exe):
# HOME_WIN="/c/Users/svgr2" && HOME_WIN="$APPDATA/../.." && curl -SL https://github.com/docker/buildx/releases/download/v0.19.1/buildx-v0.19.1.windows-amd64.exe -o $HOME_WIN/.docker/cli-plugins/docker-buildx.exe
# 
# PowerShell: Invoke-WebRequest "https://github.com/docker/buildx/releases/download/v0.19.1/buildx-v0.19.1.windows-amd64.exe" -OutFile "$HOME\.docker\cli-plugins\docker-buildx.exe"
# 
# Linux:
curl -SL https://github.com/docker/buildx/releases/download/v0.19.1/buildx-v0.19.1.linux-amd64 -o ~/.docker/cli-plugins/docker-buildx
# 
# C:\Users\svgr2\.docker\cli-plugins
    -->
