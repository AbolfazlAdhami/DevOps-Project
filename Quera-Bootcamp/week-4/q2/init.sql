CREATE TABLE jobs (
    id text PRIMARY KEY,
    status text NOT NULL CHECK (status IN ('done', 'flagged')),
    attempts integer NOT NULL CHECK (attempts > 0)
);
INSERT INTO jobs VALUES
    ('J01', 'done', 1), ('J02', 'done', 1), ('J03', 'done', 1),
    ('J04', 'flagged', 2), ('J05', 'flagged', 3), ('J06', 'done', 1);
