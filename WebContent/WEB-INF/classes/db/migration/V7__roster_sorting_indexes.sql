-- Phase 5 (Tests / Roster Sorting): Composite B-Tree indexes on users(division, prn) and users(academic_year, division, prn)
CREATE INDEX idx_users_div_prn ON users (division, prn);
CREATE INDEX idx_users_yr_div_prn ON users (academic_year, division, prn);
