# Breed content catalogs

Each locale file is a JSON object keyed by the immutable Dogality `breedId`.
Only presentation fields may be overridden: `name`, `description`, and
`search_aliases`. Numeric specifications, IDs, image URLs, API keys and base
`tags` remain in `assets/json/breeds_data.json`, because they drive matching
and filtering. Tag labels are localized in the presentation layer.
