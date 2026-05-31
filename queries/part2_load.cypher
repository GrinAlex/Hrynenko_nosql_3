// 1. Індекси
CREATE INDEX user_id FOR (u:User) ON (u.userId);
CREATE INDEX movie_id FOR (m:Movie) ON (m.movieId);
CREATE INDEX genre_name FOR (g:Genre) ON (g.name);

// 2. Завантаження користувачів
LOAD CSV WITH HEADERS FROM 'file:///users.csv' AS row
MERGE (u:User {userId: toInteger(row.userId)})
SET u.gender = row.gender,
    u.age = toInteger(row.age),
    u.occupation = row.occupation;

// 3. Завантаження фільмів
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
MERGE (m:Movie {movieId: toInteger(row.movieId)})
SET m.title = row.title,
    m.year = toInteger(apoc.text.regexGroups(row.title, '\\((\\d{4})\\)')[0][0]);

// 4. Завантаження жанрів
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
WITH row, split(row.genres, '|') AS genres
UNWIND genres AS g
MERGE (genre:Genre {name: g})
WITH row, genre
MATCH (m:Movie {movieId: toInteger(row.movieId)})
MERGE (m)-[:HAS_GENRE]->(genre);

// 5. Завантаження оцінок батчами
CALL apoc.periodic.iterate(
  "LOAD CSV WITH HEADERS FROM 'file:///ratings.csv' AS row RETURN row",
  "MATCH (u:User {userId: toInteger(row.userId)})
   MATCH (m:Movie {movieId: toInteger(row.movieId)})
   MERGE (u)-[r:RATED]->(m)
   SET r.rating = toInteger(row.rating),
       r.timestamp = toInteger(row.timestamp)",
  {batchSize:10000, parallel:false}
);
