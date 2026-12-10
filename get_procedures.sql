CREATE OR REPLACE FUNCTION sp_GetClients(
    p_ClientID      INT          DEFAULT NULL,
    p_Name          VARCHAR(50)  DEFAULT NULL,
    p_PageSize      INT          DEFAULT 20,
    p_PageNumber    INT          DEFAULT 1,
    p_SortColumn    VARCHAR(128) DEFAULT 'client_id',
    p_SortDirection INT          DEFAULT 0
)
RETURNS TABLE (
    client_id  INT,
    last_name  VARCHAR,
    first_name VARCHAR,
    phone      VARCHAR,
    email      VARCHAR
)
AS '
BEGIN
    IF p_ClientID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM clients WHERE clients.client_id = p_ClientID
    ) THEN
        RAISE NOTICE ''Incorrect value of p_ClientID'';
        RETURN;
    END IF;

    IF p_PageSize <= 0 OR p_PageNumber <= 0 THEN
        RAISE EXCEPTION ''Incorrect value of pagination parameters'';
    END IF;

    RETURN QUERY
    SELECT 
        c.client_id,
        c.last_name::VARCHAR,
        c.first_name::VARCHAR,
        c.phone::VARCHAR,
        c.email::VARCHAR
    FROM clients c
    WHERE (c.client_id = p_ClientID OR p_ClientID IS NULL)
      AND (
          c.last_name ILIKE p_Name || ''%''
          OR c.first_name ILIKE p_Name || ''%''
          OR p_Name IS NULL
      )
    ORDER BY
        CASE WHEN p_SortDirection = 0 THEN
            CASE p_SortColumn
                WHEN ''client_id''  THEN RIGHT(''          '' || CAST(c.client_id AS VARCHAR(50)), 10)
                WHEN ''last_name''  THEN c.last_name
                WHEN ''first_name'' THEN c.first_name
            END
        END ASC,
        CASE WHEN p_SortDirection = 1 THEN
            CASE p_SortColumn
                WHEN ''client_id''  THEN RIGHT(''          '' || CAST(c.client_id AS VARCHAR(50)), 10)
                WHEN ''last_name''  THEN c.last_name
                WHEN ''first_name'' THEN c.first_name
            END
        END DESC
    LIMIT p_PageSize
    OFFSET (p_PageNumber - 1) * p_PageSize;
END;
' LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION sp_GetParts(
    p_PartID        INT          DEFAULT NULL,
    p_PartName      VARCHAR(100) DEFAULT NULL,
    p_PageSize      INT          DEFAULT 20,
    p_PageNumber    INT          DEFAULT 1,
    p_SortColumn    VARCHAR(128) DEFAULT 'part_id',
    p_SortDirection INT          DEFAULT 0
)
RETURNS TABLE (
    part_id        INT,
    part_name      VARCHAR,
    article_number VARCHAR,
    price          NUMERIC
)
AS '
BEGIN
    IF p_PartID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM parts WHERE parts.part_id = p_PartID
    ) THEN
        RAISE NOTICE ''Incorrect value of p_PartID'';
        RETURN;
    END IF;

    IF p_PageSize <= 0 OR p_PageNumber <= 0 THEN
        RAISE EXCEPTION ''Incorrect value of pagination parameters'';
    END IF;

    RETURN QUERY
    SELECT 
        p.part_id,
        p.part_name::VARCHAR,
        p.article_number::VARCHAR,
        p.price
    FROM parts p
    WHERE (p.part_id = p_PartID OR p_PartID IS NULL)
      AND (
          p.part_name ILIKE p_PartName || ''%''
          OR p.article_number ILIKE p_PartName || ''%''
          OR p_PartName IS NULL
      )
    ORDER BY
        CASE WHEN p_SortDirection = 0 THEN
            CASE p_SortColumn
                WHEN ''part_id''        THEN RIGHT(''          '' || CAST(p.part_id AS VARCHAR(50)), 10)
                WHEN ''part_name''      THEN p.part_name
                WHEN ''article_number'' THEN p.article_number
                WHEN ''price''          THEN RIGHT(''               '' || CAST(p.price AS VARCHAR(50)), 15)
            END
        END ASC,
        CASE WHEN p_SortDirection = 1 THEN
            CASE p_SortColumn
                WHEN ''part_id''        THEN RIGHT(''          '' || CAST(p.part_id AS VARCHAR(50)), 10)
                WHEN ''part_name''      THEN p.part_name
                WHEN ''article_number'' THEN p.article_number
                WHEN ''price''          THEN RIGHT(''               '' || CAST(p.price AS VARCHAR(50)), 15)
            END
        END DESC
    LIMIT p_PageSize
    OFFSET (p_PageNumber - 1) * p_PageSize;
END;
' LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION sp_GetOrders(
    p_OrderID       INT          DEFAULT NULL,
    p_Status        VARCHAR(50)  DEFAULT NULL,
    p_PageSize      INT          DEFAULT 20,
    p_PageNumber    INT          DEFAULT 1,
    p_SortColumn    VARCHAR(128) DEFAULT 'order_id',
    p_SortDirection INT          DEFAULT 0
)
RETURNS TABLE (
    order_id     INT,
    client_id    INT,
    employee_id  INT,
    status       VARCHAR,
    total_amount NUMERIC
)
AS '
BEGIN
    IF p_OrderID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM orders WHERE orders.order_id = p_OrderID
    ) THEN
        RAISE NOTICE ''Incorrect value of p_OrderID'';
        RETURN;
    END IF;

    IF p_PageSize <= 0 OR p_PageNumber <= 0 THEN
        RAISE EXCEPTION ''Incorrect value of pagination parameters'';
    END IF;

    RETURN QUERY
    SELECT
        o.order_id,
        o.client_id,
        o.employee_id,
        o.status::VARCHAR,
        o.total_amount
    FROM orders o
    WHERE (o.order_id = p_OrderID OR p_OrderID IS NULL)
      AND (o.status = p_Status OR p_Status IS NULL)
    ORDER BY
        CASE WHEN p_SortDirection = 0 THEN
            CASE p_SortColumn
                WHEN ''order_id''     THEN RIGHT(''          '' || CAST(o.order_id AS VARCHAR(50)), 10)
                WHEN ''status''       THEN o.status
                WHEN ''total_amount'' THEN RIGHT(''               '' || CAST(o.total_amount AS VARCHAR(50)), 15)
            END
        END ASC,
        CASE WHEN p_SortDirection = 1 THEN
            CASE p_SortColumn
                WHEN ''order_id''     THEN RIGHT(''          '' || CAST(o.order_id AS VARCHAR(50)), 10)
                WHEN ''status''       THEN o.status
                WHEN ''total_amount'' THEN RIGHT(''               '' || CAST(o.total_amount AS VARCHAR(50)), 15)
            END
        END DESC
    LIMIT p_PageSize
    OFFSET (p_PageNumber - 1) * p_PageSize;
END;
' LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION sp_GetCars(
    p_CarID         INT          DEFAULT NULL,
    p_Brand         VARCHAR(50)  DEFAULT NULL,
    p_PageSize      INT          DEFAULT 20,
    p_PageNumber    INT          DEFAULT 1,
    p_SortColumn    VARCHAR(128) DEFAULT 'car_id',
    p_SortDirection INT          DEFAULT 0
)
RETURNS TABLE (
    car_id      INT,
    client_id   INT,
    brand       VARCHAR,
    model       VARCHAR,
    year_issued INT,
    vin_code    VARCHAR
)
AS '
BEGIN
    IF p_CarID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM cars WHERE cars.car_id = p_CarID
    ) THEN
        RAISE NOTICE ''Incorrect value of p_CarID'';
        RETURN;
    END IF;

    IF p_PageSize <= 0 OR p_PageNumber <= 0 THEN
        RAISE EXCEPTION ''Incorrect value of pagination parameters'';
    END IF;

    RETURN QUERY
    SELECT
        c.car_id,
        c.client_id,
        c.brand::VARCHAR,
        c.model::VARCHAR,
        c.year_issued,
        c.vin_code::VARCHAR
    FROM cars c
    WHERE (c.car_id = p_CarID OR p_CarID IS NULL)
      AND (c.brand ILIKE p_Brand || ''%'' OR p_Brand IS NULL)
    ORDER BY
        CASE WHEN p_SortDirection = 0 THEN
            CASE p_SortColumn
                WHEN ''car_id''      THEN RIGHT(''          '' || CAST(c.car_id AS VARCHAR(50)), 10)
                WHEN ''brand''       THEN c.brand
                WHEN ''year_issued'' THEN RIGHT(''          '' || CAST(c.year_issued AS VARCHAR(50)), 10)
            END
        END ASC,
        CASE WHEN p_SortDirection = 1 THEN
            CASE p_SortColumn
                WHEN ''car_id''      THEN RIGHT(''          '' || CAST(c.car_id AS VARCHAR(50)), 10)
                WHEN ''brand''       THEN c.brand
                WHEN ''year_issued'' THEN RIGHT(''          '' || CAST(c.year_issued AS VARCHAR(50)), 10)
            END
        END DESC
    LIMIT p_PageSize
    OFFSET (p_PageNumber - 1) * p_PageSize;
END;
' LANGUAGE plpgsql;
