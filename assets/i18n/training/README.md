# Training content catalogs

Locale files are keyed by the immutable training `planId`, then by the
immutable session `id`. They may override only `title`, `description`, `tip`
and `steps`. The base file remains authoritative for IDs, ordering, premium
access and recommendation logic.

Every translated session must contain the same number of non-empty steps as
its base session. The loader rejects a partial step list and safely uses the
base copy instead.
