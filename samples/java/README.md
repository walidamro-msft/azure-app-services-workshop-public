# Workshop API: Java Track

Spring Boot API for the Azure App Service workshop labs. It targets Java 21 and runs on the `JAVA:21-java21` Linux runtime as an executable JAR.

## Prerequisites

- JDK 21, for example the [Microsoft Build of OpenJDK](https://learn.microsoft.com/java/openjdk/download)
- [Apache Maven](https://maven.apache.org/download.cgi) 3.9 or later
- Choose one deployment path in Lab 01: VS Code with **Extension Pack for Java** and **Azure App Service**, or Azure Developer CLI (`azd` 1.40.2 or later).

Check the tools:

```powershell
java -version
mvn -version
```

Both must report Java 21.

## Build and Run Locally

Run these commands from this folder (the one that contains `pom.xml`):

```powershell
mvn clean package
java -jar .\target\app.jar --server.port=5000
```

The build creates `target\app.jar`. In a second terminal, test the routes:

```powershell
Invoke-RestMethod http://localhost:5000/health
Invoke-RestMethod http://localhost:5000/
Measure-Command { Invoke-RestMethod http://localhost:5000/work } | Select-Object TotalSeconds
```

`/work` takes about 2 seconds. `/fail` returns HTTP 500 on purpose. `/blob` returns HTTP 503 until you complete Lab 04. Stop the app with <kbd>Ctrl</kbd>+<kbd>C</kbd>.

## Deploy to App Service

Deploy `target\app.jar` as a Java SE executable JAR using your selected Lab 01 deployment tab. Rebuild with `mvn clean package` after every code change. Keep `.azure` local.

## Routes

| Route | Behavior |
| --- | --- |
| `/` | Track, version, stage, and instance name |
| `/health` | HTTP 200 with `status: ok` |
| `/work` | About 2 seconds of CPU work |
| `/fail` | Intentional HTTP 500 |
| `/blob` | Reads `workshop/message.txt` with managed identity (Lab 04) |
| `/configuration-status` | Reports whether the Key Vault reference resolved (Lab 04) |
