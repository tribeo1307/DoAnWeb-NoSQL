// Neo4j Browser: http://localhost:7474. Dataset used by the main website.
:param dataset => 'doanweb';

// See the graph with SQL IDs, without any passwords, email addresses or review content.
MATCH (c:Customer {dataset:$dataset})-[r:VIEWED|PURCHASED|REVIEWED]->(p:Product)-[:BELONGS_TO]->(category:Category)
RETURN c,r,p,category LIMIT 100;

// Replace 31 with an existing SQL product ID to inspect category neighbors.
:param productId => 31;
MATCH (p:Product {dataset:$dataset,sqlId:$productId})-[:BELONGS_TO]->(c:Category)<-[:BELONGS_TO]-(related:Product)
WHERE related.sqlId<>p.sqlId AND related.available=true
RETURN p,c,related LIMIT 20;

// Replace 1 with an existing logged-in SQL account ID.
:param customerId => 1;
MATCH (c:Customer {dataset:$dataset,sqlId:$customerId})-[r:VIEWED|PURCHASED|REVIEWED]->(p:Product)
RETURN c.sqlId AS customerId,type(r) AS action,p.sqlId AS productId,p.name AS product,
       r.quantity AS quantity,r.rating AS rating,r.lastViewedAt AS lastViewedAt;

// Confirm the three node labels and four relationship types exist in this dataset.
MATCH (n {dataset:$dataset}) RETURN labels(n) AS labels,count(*) AS nodes;
MATCH (n {dataset:$dataset})-[r]->() RETURN type(r) AS relationship,count(*) AS relationships;
