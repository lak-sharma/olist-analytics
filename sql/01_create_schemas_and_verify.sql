CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

--Query1: Where am I connected?
SELECT 
	current_database() AS database_name, 
	current_schema() as current_schema;

--Query2: Which of my target data warehouse exist here?
SELECT 
	SCHEMA_NAME 
FROM information_schema.schemata
WHERE SCHEMA_NAME IN('raw', 'staging', 'analytics')
ORDER BY SCHEMA_NAME;

--Query3: what is postgreas version and server time 
SELECT 
	VERSION() AS postgreas_version,
	CURRENT_TIMESTAMP AS server_time;
SELECT 
    inet_server_addr() AS host_ip,
    inet_server_port() AS port;
