-- Each party's reputation when this solver took the dispute, from the take's
-- SolverDisputeInfo (initiator / counterpart mapped to buyer / seller by their
-- trade keys): the rating (0 to 5), how many ratings it is built from, and the
-- UTC day the party started on the node (Unix seconds). A party's three are
-- NULL when the node gave none (full privacy mode) or the take did not keep
-- it. *_full_privacy is 1 when the party trades in full privacy mode, 0 when
-- not, NULL when not known (a take stored before these columns; a recovery
-- reads them).
ALTER TABLE disputes ADD COLUMN buyer_rating REAL;
ALTER TABLE disputes ADD COLUMN buyer_reviews INTEGER;
ALTER TABLE disputes ADD COLUMN buyer_since INTEGER;
ALTER TABLE disputes ADD COLUMN buyer_full_privacy INTEGER;
ALTER TABLE disputes ADD COLUMN seller_rating REAL;
ALTER TABLE disputes ADD COLUMN seller_reviews INTEGER;
ALTER TABLE disputes ADD COLUMN seller_since INTEGER;
ALTER TABLE disputes ADD COLUMN seller_full_privacy INTEGER;
