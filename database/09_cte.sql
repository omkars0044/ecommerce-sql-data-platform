-- E-Commerce Order Management & Business Analytics Data Platform
-- CTEs and Recursive CTEs

-- Recursive CTE: walk the Category hierarchy (parent -> subcategory)
-- Anchor: top-level categories (Parent_Category_ID IS NULL)
-- Recursive step: find children of categories already found, incrementing Level
WITH RECURSIVE Category_Tree AS (
    SELECT
        Category_ID,
        Category_name,
        Parent_Category_ID,
        0 AS Level
    FROM Category
    WHERE Parent_Category_ID IS NULL

    UNION ALL

    SELECT
        c.Category_ID,
        c.Category_name,
        c.Parent_Category_ID,
        ct.Level + 1
    FROM Category c
    JOIN Category_Tree ct ON c.Parent_Category_ID = ct.Category_ID
)
SELECT * FROM Category_Tree
ORDER BY Level, Category_ID;