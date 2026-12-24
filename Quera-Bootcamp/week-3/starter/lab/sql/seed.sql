-- The six baseline jobs: 6 processed, J04 and J05 flagged.
INSERT INTO jobs (id, status, attempts) VALUES
    ('J01', 'done',    1),
    ('J02', 'done',    1),
    ('J03', 'done',    1),
    ('J04', 'flagged', 2),
    ('J05', 'flagged', 3),
    ('J06', 'done',    1);
