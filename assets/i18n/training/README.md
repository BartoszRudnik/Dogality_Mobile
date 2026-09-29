# Training content catalogs

Locale files are keyed by the immutable training `planId`, then by the
immutable session `id`. They may override only `title`, `description`, `tip`
and `steps`. The base file remains authoritative for IDs, ordering, premium
access and recommendation logic.

Every translated session must contain the same number of non-empty steps as
its base session. The loader rejects a partial step list and safely uses the
base copy instead.

The base English catalog is the `en` source. Three Premium paths are seven-day
programmes; the other twelve Premium plans are explicitly presented as
three-day focused routines in the UI. Session IDs for days 1–3 are immutable
because existing dog progress records refer to them. New days use new IDs.
Run `npm run test:dog-catalog` from `functions/` after editing the catalog;
the validator checks day order, unique IDs, backend authorization, and all
four translated asset catalogs.
