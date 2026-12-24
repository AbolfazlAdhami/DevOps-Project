-- Queue Report schema, the same in every lab database.
CREATE TABLE jobs (
    id       text    PRIMARY KEY,
    status   text    NOT NULL CHECK (status IN ('done', 'flagged')),
    attempts integer NOT NULL CHECK (attempts > 0)
);
