DO
$$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_database WHERE datname = 'portal_test') THEN
      CREATE DATABASE portal_test;
   END IF;
END
$$;
