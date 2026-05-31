// Знайти вузли з аномально великою кількістю ребер
MATCH (n)
WITH n, COUNT { (n)--() } AS degree
WHERE degree > 1000
RETURN labels(n) AS labels, n, degree
ORDER BY degree DESC
LIMIT 20;

