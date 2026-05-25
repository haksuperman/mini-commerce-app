-- Mini Commerce — MySQL initialization script
-- This file is executed by MySQL when the container first starts.
-- Alembic handles schema migrations; this file only ensures DB/user existence.

-- (MySQL docker image already creates DB and user from env vars)
-- Nothing needed here — kept as a hook for future init logic.
SELECT 'Mini Commerce DB initialized' AS status;
