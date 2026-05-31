// Базові запити

// Запит 1. Знайти всі фільми жанру «Thriller» із середнім рейтингом вище 4.0
MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre {name:"Thriller"})
MATCH (m)<-[r:RATED]-(:User)
WITH m, avg(r.rating) AS avgRating
WHERE avgRating > 4.0
RETURN m.title, avgRating
ORDER BY avgRating DESC;

// Запит 2. Знайти користувачів, які поставили оцінку 5 більш ніж 50 фільмам
MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.rating = 5
WITH u, count(m) AS cnt
WHERE cnt > 50
RETURN u.userId, cnt
ORDER BY cnt DESC;

// Запити середнього рівня

// Запит 3. Знайти фільми, які обидва користувачі (наприклад, userId=1 і userId=2) оцінили високо (рейтинг ≥ 4)
MATCH (u1:User {userId:1})-[r1:RATED]->(m:Movie),
      (u2:User {userId:2})-[r2:RATED]->(m)
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN m.title;

// Запит 4. Знайти жанри, чиї фільми стабільно отримують високі оцінки — середній рейтинг і кількість оцінок

MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre)
MATCH (m)<-[r:RATED]-(:User)
WITH g, avg(r.rating) AS avgRating, count(r) AS cnt
RETURN g.name, avgRating, cnt
ORDER BY avgRating DESC, cnt DESC;

// Складні запити

// Запит 5. Рекомендація «користувачі зі схожими смаками також дивилися»: для заданого користувача знайти фільми, які він ще не дивився, але високо оцінили користувачі з подібними смаками
MATCH (u:User {userId:1})-[r:RATED]->(m:Movie)
WHERE r.rating >= 4
WITH u, collect(m) AS likedMovies

MATCH (other:User)-[r2:RATED]->(m2:Movie)
WHERE other <> u AND r2.rating >= 4 AND m2 IN likedMovies
WITH u, other

MATCH (other)-[r3:RATED]->(rec:Movie)
WHERE r3.rating >= 4 AND NOT (u)-[:RATED]->(rec)
RETURN DISTINCT rec.title, avg(r3.rating) AS avgRating
ORDER BY avgRating DESC
LIMIT 10;

// Запит 6. Знайти найкоротший ланцюжок зв’язку між двома користувачами через спільні фільми
MATCH p=shortestPath(
  (u1:User {userId:1})-[:RATED*]-(u2:User {userId:2})
)
RETURN p, length(p) AS pathLength;