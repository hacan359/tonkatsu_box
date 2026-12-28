[← Back to README](../README.md)

# 📦 Collection File Formats

Tonkatsu Box supports two file formats for sharing collections.

## Formats Overview

| Extension | Version | Description |
|-----------|---------|-------------|
| `.xcoll` | v3 | Light export — metadata + element IDs |
| `.xcollx` | v3 | Full export — + canvas + base64 images |

> [!WARNING]
> **The legacy `.rcoll` (v1) format is deprecated and no longer supported.** Files in v1 format will be rejected with a `FormatException`. All collections should use `.xcoll` or `.xcollx` going forward.

> [!NOTE]
> **v3 supersedes v2:** `user_rating` is now a one-decimal number (e.g. `8.5`) instead of an integer. The current build reads both v2 and v3 (legacy integer ratings load as doubles); older builds reject v3 files cleanly.

---

## Format (`.xcoll` / `.xcollx`)

### Light Export (`.xcoll`)

```json
{
  "version": 3,
  "format": "light",
  "name": "My Collection",
  "author": "username",
  "created": "2025-02-02T12:00:00Z",
  "description": "Optional description",
  "items": [
    {
      "media_type": "game",
      "external_id": 1234,
      "platform_id": 19,
      "comment": "All-time favorite"
    },
    {
      "media_type": "movie",
      "external_id": 550
    },
    {
      "media_type": "tv_show",
      "external_id": 42987,
      "source": "tvmaze"
    },
    {
      "media_type": "animation",
      "external_id": 246,
      "platform_id": 1
    },
    {
      "media_type": "visual_novel",
      "external_id": 17
    },
    {
      "media_type": "manga",
      "external_id": 30002,
      "source": "anilist"
    },
    {
      "media_type": "anime",
      "external_id": 1535,
      "source": "anilist"
    },
    {
      "media_type": "book",
      "external_id": 8193465,
      "source": "openLibrary",
      "native_id": "OL8193465W"
    },
    {
      "media_type": "audio",
      "external_id": 6820149371025,
      "source": "musicBrainz",
      "native_id": "b1392450-e666-3926-a536-22c65589de3d"
    }
  ]
}
```

### Full Export (`.xcollx`)

Includes everything from light export plus `canvas`, `images`, and `media`:

```json
{
  "version": 3,
  "format": "full",
  "name": "My Collection",
  "author": "username",
  "created": "2025-02-02T12:00:00Z",
  "items": [
    {
      "media_type": "game",
      "external_id": 1234,
      "platform_id": 19,
      "_canvas": {
        "viewport": { "scale": 1.0, "offset_x": 0.0, "offset_y": 0.0 },
        "items": [ ... ],
        "connections": [ ... ]
      }
    }
  ],
  "canvas": {
    "viewport": { "scale": 1.5, "offset_x": -200.0, "offset_y": -100.0 },
    "items": [
      {
        "id": 1,
        "type": "game",
        "refId": 1234,
        "x": 0.0,
        "y": 0.0,
        "width": 160.0,
        "height": 220.0,
        "z_index": 0,
        "data": null,
        "created_at": 1706880000
      }
    ],
    "connections": [
      {
        "id": 1,
        "from_item_id": 1,
        "to_item_id": 2,
        "label": "sequel",
        "color": "#0000FF",
        "style": "arrow",
        "created_at": 1706880000
      }
    ]
  },
  "images": {
    "game_covers/1234": "iVBORw0KGgo...",
    "movie_posters/550": "iVBORw0KGgo...",
    "canvas_images/a1b2c3d4": "iVBORw0KGgo..."
  },
  "media": {
    "games": [
      { "id": 1234, "name": "Game Name", "summary": "...", "cover_url": "//images.igdb.com/...", "genres": "Action|RPG", "rating": 85.5, "external_url": "https://www.igdb.com/games/game-name", ... }
    ],
    "movies": [
      { "tmdb_id": 550, "title": "Movie Title", "overview": "...", "poster_url": "/poster.jpg", "genres": "[\"Action\",\"Drama\"]", "runtime": 139, ... }
    ],
    "tv_shows": [
      { "tmdb_id": 1399, "source": "tmdb", "title": "TV Show", "total_seasons": 8, "total_episodes": 73, "genres": "[\"Drama\"]", ... }
    ],
    "visual_novels": [
      { "id": "v17", "numeric_id": 17, "title": "Ever17", "alt_title": "Ever17 -the out of infinity-", "rating": 85.5, "vote_count": 1200, "released": "2002-08-29", "tags": "[\"Sci-fi\",\"Mystery\"]", ... }
    ],
    "mangas": [
      { "id": 30002, "source": "anilist", "title": "Berserk", "title_english": "Berserk", "title_native": "ベルセルク", "cover_url": "https://...", "genres": "[\"Action\",\"Drama\"]", "average_score": 93, "format": "MANGA", "country_of_origin": "JP", ... }
    ],
    "tv_seasons": [
      { "tmdb_show_id": 1399, "source": "tmdb", "season_number": 1, "name": "Season 1", "episode_count": 10, "poster_url": "https://image.tmdb.org/t/p/w500/...", "air_date": "2011-04-17" }
    ],
    "tv_episodes": [
      { "tmdb_show_id": 1399, "source": "tmdb", "season_number": 1, "episode_number": 1, "name": "Winter Is Coming", "overview": "...", "air_date": "2011-04-17", "still_url": "https://image.tmdb.org/t/p/w300/...", "runtime": 62 }
    ]
  }
}
```

---

### Top-Level Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| version | number | yes | Always `3` (v2 also accepted on import) |
| format | string | yes | `"light"` or `"full"` |
| name | string | yes | Collection name |
| author | string | yes | Creator name |
| created | string | yes | ISO 8601 date |
| description | string | no | Collection description |
| user_data | boolean | no | `true` if items include personal data (status, dates, notes). Absent or `false` for catalog-only exports |
| items | array | yes | List of collection items |
| canvas | object | no | Collection-level canvas (full only) |
| images | object | no | Base64 cover images (full only) |
| media | object | no | Embedded Game/Movie/TvShow/VisualNovel/Manga/Anime/Book/TvSeason/TvEpisode data for offline import (full only) |
| tags | array | no | Global tag definitions used by the collection's items (full only). Each: `{ name, color?, text_color?, sort_order, folder?, folder_color? }` |
| tracker_data | array | no | Tracker progress data for games (full + user_data only). Each entry is a `tracker_game_data` row: `{ tracker_type, game_id, tracker_game_id, achievements_earned, achievements_total, ... }` |

### Item Object

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| media_type | string | yes | `"game"`, `"movie"`, `"tv_show"`, `"animation"`, `"visual_novel"`, `"manga"`, `"anime"`, `"book"`, `"audio"`, or `"custom"` |
| external_id | number | yes | The catalogue id, a number by contract: IGDB (games), TMDB (movies, TV, animation), VNDB (visual novels), AniList / MangaBaka / MangaDex / Kitsu (manga, anime), the five book providers (OpenLibrary, Fantlab, Google Books, ComicVine, Hardcover), MusicBrainz or Podcast Index (audio). A catalogue that keys by a string does not fit this field: OpenLibrary keeps the digits of `OL8193465W`, while Google Books, MangaDex and MusicBrainz store an fnv hash of the id. Neither reverses, so those items refetch by `native_id` |
| source | string | no | Provider discriminator for multi-source media (manga, anime, book, tv_show, audio): identity is `(external_id, source)`. Absent/`null` for single-source media and legacy files; defaults per type: manga/anime `"anilist"`, books `"openLibrary"`, TV shows `"tmdb"`, audio `"musicBrainz"` |
| native_id | string | no | The provider's own id, when `external_id` can't reproduce it: books (`"OL8193465W"`, `"4050-86463"`), MangaDex manga (its UUID) and MusicBrainz albums (the release-group MBID). Podcasts need none, Podcast Index keying a feed by a number. A light import needs it to refetch the item; files written before it exist leave those items unresolved |
| platform_id | number | no | IGDB platform ID (games) or AnimationSource (animation: 0=movie, 1=tvShow) |
| comment | string | no | Author's comment |
| user_rating | number | no | User rating (1.0–10.0, one decimal). Integers from v2 files load as doubles |
| _canvas | object | no | Per-item canvas data (full only) |
| override_cover_url | string | no | The user's replacement cover (full only): a link as is, or `local://cover/<token>` for an uploaded picture that travels as `cover_overrides/<token>` in `images`. Restored on import with or without `user_data`; a light `.xcoll` never writes it and its reader ignores it |
| tag_names | array | no | Names of all assigned tags in the item's display order — manual per-item order when set, global tag order otherwise (full only, resolved into the global tag set on import) |
| tag_name | string | no | First assigned tag name (full only). Legacy single-tag field kept for older app versions; readers prefer `tag_names` |
| _marks | array | no | Per-unit likes/notes/ratings. Present only when `user_data` is `true`; re-anchored to the new item id on import (see Item Marks) |
| _watched_episodes | array | no | Watched-episode marks of a TV/animation item (full + `user_data` only). Each entry: `{season, episode, watched_at}` with `watched_at` in Unix seconds or `null`. Re-scoped to the target collection on import; conflict-ignoring, so re-import merges. Absent in older files |
| _listened_tracks | array | no | Listened-track marks of an audio item (full + `user_data` only). Each entry: `{disc, track, listened_at}` with `listened_at` in Unix seconds or `null`; podcast episodes store `disc = 0` and the Podcast Index episode id as `track`. Re-scoped to the target collection on import; conflict-ignoring, so re-import merges. Absent in older files |

The app writes `platform_id`, `source`, `comment` and `user_rating` on every
item whether they hold anything or not, so a real file carries explicit
`null`s. A reader has to treat a missing key and a `null` the same way.

`user_data` is not the full export's privilege: a light export made with it
carries the fields below too, and the reader restores them from either
variant.

**User data fields** (present only when top-level `user_data` is `true`):

| Field | Type | Description |
|-------|------|-------------|
| status | string | `"not_started"`, `"in_progress"`, `"completed"`, `"dropped"`, `"planned"`, `"replaying"` or `"ignored"` |
| user_comment | string | User's personal notes |
| is_favorite | number | `1` if the user marked the item a favorite; absent or `0` otherwise |
| current_season | number | Current season (TV shows) |
| current_episode | number | Current episode (TV shows) |
| added_at | number | Unix timestamp (seconds) when item was added |
| sort_order | number | Manual sort position |
| started_at | number | Unix timestamp (seconds) when started |
| completed_at | number | Unix timestamp (seconds) when completed |
| last_activity_at | number | Unix timestamp (seconds) of last activity |
| rewatch_count | number | Rewatch counter (MAL/AniList semantics: `0` = completed once, `N` = repeats). Absent/`null` = not tracked; never overwrites a locally tracked value on re-import |

### Source Values

Which catalogues a `media_type` accepts in `source`. A writer outside the app
needs the keyless column: those APIs answer an id lookup with no registration,
so an exporter can fill the field for those types without asking its user for
credentials.

| media_type | Accepted `source` | Default | Keyless |
|------------|-------------------|---------|---------|
| game | `igdb` | `igdb` | no (Twitch OAuth) |
| movie | `tmdb`, `tvdb` | `tmdb` | no |
| tv_show | `tmdb`, `tvmaze`, `tvdb` | `tmdb` | `tvmaze` only |
| animation | same as movie / tv_show, picked by `platform_id` | `tmdb` | `tvmaze` only |
| visual_novel | `vndb` | `vndb` | yes |
| manga | `anilist`, `mangabaka`, `mangadex`, `kitsu` | `anilist` | yes |
| anime | `anilist`, `kitsu` | `anilist` | yes |
| book | `openLibrary`, `fantlab`, `googleBooks`, `comicVine`, `hardcover` | `openLibrary` | `openLibrary`, `fantlab` |
| audio | `musicBrainz`, `podcastIndex` | `musicBrainz` | `musicBrainz` only |
| custom | none, light import skips these items | | |

Spelling is the enum name, case included: `openLibrary`, not `openlibrary`. An
unknown value falls back to the type's default rather than failing the import,
so a typo silently resolves the id against the wrong catalogue.

> [!IMPORTANT]
> `anime` is Japanese anime on AniList or Kitsu. `animation` is a TMDB cartoon
> (Pixar, Disney) and carries `platform_id` `0` for a film or `1` for a series.
> Filing Naruto under `animation` puts a TMDB show where the anime belongs, and
> its AniList metadata never arrives.

### Numeric Ids from String Keys

`external_id` is a number by contract, but half the catalogues key their
records by a string. Three conversions cover every provider, and only the
third one loses the original, which is what `native_id` exists for.

| Source | `external_id` | `native_id` | Example |
|--------|---------------|-------------|---------|
| `igdb`, `tmdb`, `tvdb`, `tvmaze`, `vndb`, `anilist`, `mangabaka`, `kitsu` | the catalogue's own number | absent | IGDB `1234` |
| `fantlab` | `work_id` as-is | the same number as a string | work `4050` → `4050` / `"4050"` |
| `comicVine` | the volume number | prefixed with the entity type | volume `86463` → `86463` / `"4050-86463"` |
| `podcastIndex` | the feed id | the feed's GUID, unused on import | feed `920666` → `920666` |
| `openLibrary` | first run of digits in the OLID | the whole OLID | `/works/OL27448W` → `27448` / `"OL27448W"` |
| `hardcover` | the book id when numeric, else `fnv1a64` | the id as a string | `42` → `42` / `"42"` |
| `googleBooks` | `fnv1a64(volumeId)` | the volume id | `"zyTCAlFPjgYC"` → `1287593495342004525` |
| `mangadex` | `fnv1a64(uuid)` | the UUID | `"a1b2c3d4-…"` → `58456258415466591` |
| `musicBrainz` | `fnv1a53(mbid)` | the release-group MBID | `"b1a9c0e4-…"` → `381424520416013` |

A hash does not reverse, so an item from the last three rows is unresolvable
without `native_id`: the import declines it rather than guessing (see the
`native_id` row above). Digits pulled out of an OLID do not reverse either,
since the `OL…W` shape is not reconstructible from `27448`.

Both hashes are FNV-1a over the id's UTF-16 code units, offset basis
`0xcbf29ce484222325`, prime `0x100000001b3`, multiply wrapping mod 2^64:

- `fnv1a64` masks the result to 63 bits (`& 0x7fffffffffffffff`) so it fits
  SQLite's signed INTEGER.
- `fnv1a53` xor-folds that down to 53 bits (`(h ^ (h >>> 53)) & 0x1fffffffffffff`),
  which a JS double holds exactly. Every id source added since uses this one.

Vectors to check an implementation against, including the three ids used as
examples above:

| Input | `fnv1a64` | `fnv1a53` |
|-------|-----------|-----------|
| `""` | `5472609002491880229` | `5239054864097658` |
| `"OL123"` | `7112701132336913138` | `6020920346270183` |
| `"Тонкацу"` | `5074763067217480705` | `3709886798302770` |
| `"zyTCAlFPjgYC"` | `1287593495342004525` | `8571201168783779` |
| `"a1b2c3d4-e5f6-7890-abcd-ef1234567890"` | `58456258415466591` | `4413062887020633` |
| `"b1a9c0e4-1f0e-4c6b-8e2a-77e5b3b9f2f1"` | `6350456899112815052` | `381424520416013` |

> [!WARNING]
> An `fnv1a64` value exceeds 2^53, so a JSON reader that parses numbers as
> doubles (any browser, `JSON.parse`) rounds it and the id stops matching.
> Read those files with a 64-bit integer parser, or the Google Books and
> MangaDex items land under an id nothing resolves.

### Item Marks

Each element of an item's `_marks` array is one like, note and/or rating on a
single unit of that title. Marks carry no item id — they are nested inside
their item and re-anchored to the freshly assigned `collection_item_id` on
import. Empty marks (no like, no note, no rating) are never exported. Timestamps are Unix seconds.

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| unit_type | string | yes | `"episode"`, `"season"`, `"chapter"`, `"volume"`, `"page"`, `"part"`, or a custom string |
| parent_number | number | yes | Season / volume number, or `0` |
| unit_number | number | yes | Episode / chapter / page number, or `0` for a season/volume-level mark |
| is_favorite | number | yes | `1` if liked, else `0` |
| user_comment | string | no | Free-text note |
| user_rating | number | no | Personal rating of the unit, 1.0–10.0 (one decimal); absent when not rated. Older builds ignore it |
| liked_at | number | no | When the like was set |
| updated_at | number | yes | Last modification time |

### Canvas Object

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| viewport | object | no | Zoom and offset: `{scale, offset_x, offset_y}` |
| items | array | yes | Canvas items |
| connections | array | yes | Canvas connections |

### Images Object

Key format: `{ImageType.folder}/{imageId}`

**Cover images** — `imageId` is the external ID (IGDB/TMDB):
- `game_covers/1234` — game cover for IGDB ID 1234
- `movie_posters/550` — movie poster for TMDB ID 550
- `tv_show_posters/tmdb_1399` — TV show poster, namespaced by provider (`tmdb_` / `tvmaze_`). Pre-0.40 files use a bare `tv_show_posters/1399`; they are restored under that key and the poster is re-downloaded on first display, because animation posters share this folder and keep the bare id
- `vn_covers/17` — visual novel cover for VNDB numeric ID 17
- `manga_covers/anilist_123` — manga cover, namespaced by provider (`anilist_` / `mangabaka_`). Pre-v44 files use a bare `manga_covers/123` and are remapped to `anilist_` on import
- `anime_covers/anilist_123` — anime cover, namespaced by provider (`anilist_` / `kitsu_`). Pre-v60 files use a bare `anime_covers/123` and are remapped to `anilist_` on import

**Cover overrides** — an item with `override_cover_url` ships that picture instead of its API cover:
- `cover_overrides/1700000000000` — an uploaded picture, keyed by the token of its `local://cover/<token>` marker
- `cover_overrides/u3k9x2m1q` — a linked picture, keyed by `u` + base-36 FNV-1a 53-bit hash of the link

**Canvas images** — `imageId` is FNV-1a 32-bit hash of the image URL:
- `canvas_images/a1b2c3d4` — image added to the canvas board

**Collection hero image** — at most one entry, `imageId` is the original file extension:
- `collection_hero/jpg` — hero banner for the collection (rich view cover)

Values are base64-encoded PNG image data.

### Media Object

Contains full Game/Movie/TvShow/TvSeason/TvEpisode data for offline import. Each entry uses the same format as the corresponding model's `toDb()` output (without `cached_at`).

| Field | Type | Description |
|-------|------|-------------|
| games | array | Game objects from IGDB (id, name, summary, cover_url, genres, rating, developers, publishers, external_url, ...) |
| movies | array | Movie objects from TMDB (tmdb_id, title, overview, poster_url, genres, runtime, directors, studios, external_url, ...) |
| tv_shows | array | TvShow objects from TMDB (tmdb_id, title, total_seasons, total_episodes, genres, creators, studios, external_url, ...) |
| visual_novels | array | VisualNovel objects from VNDB (id, numeric_id, title, alt_title, description, image_url, rating, vote_count, released, length_minutes, length, tags, developers, platforms, external_url) |
| mangas | array | Manga objects from AniList (id, title, title_english, title_native, cover_url, cover_medium_url, description, genres, average_score, mean_score, popularity, status, start_year, chapters, volumes, format, country_of_origin, staff) |
| tv_seasons | array | TvSeason objects of series, animated series and Kitsu anime (tmdb_show_id, season_number, name, episode_count, poster_url, air_date) |
| tv_episodes | array | TvEpisode objects of series, animated series and Kitsu anime (tmdb_show_id, season_number, episode_number, name, overview, air_date, still_url, runtime) |
| audio_items | array | AudioItem objects (id, source, kind, native_id, title, artists, description, language, primary_type, release_year, genres, rating, release_mbid, track_count, disc_count, cover_url, external_url, ...); albums hash the release-group MBID into `id` (fnv1a53 — 53 bits, so a JS double holds it exactly), podcasts store the Podcast Index feed id as-is — both stable across devices |
| audio_tracks | array | AudioTrack objects (source, audio_id, disc_number, position, title, native_id, length_ms, artists, date_published); album tracks of the picked release or podcast episodes — lets an offline import restore the list without a provider round-trip |
| custom_items | array | CustomMedia objects (id, title, display_type, alt_title, description, cover_url, year, genres, authors, platform_name, platform_id, format, unit_total, unit_group_total, external_url); `id` is local to the exporting database, items of type `custom` point at it through `external_id` |

All arrays are optional — only non-empty categories are included.

### Tier Lists Object

Contains tier list data for the exported collection. Only present when the collection has associated tier lists.

| Field | Type | Description |
|-------|------|-------------|
| id | int | Tier list ID (not preserved on import — new ID assigned) |
| name | string | Tier list name |
| collection_id | int? | Source collection ID (null for global) |
| definitions | array | Tier definitions: `{ tier_key, label, color (0xAARRGGBB int), sort_order }` |
| entries | array | Items placed in tiers: `{ collection_item_id, tier_key, sort_order, external_id, media_type, platform_id?, source? }` |

Entries include `external_id`, `media_type`, and optional `platform_id` / `source` fields for cross-collection resolution on import. The import process builds an `itemIdMapping` (`"media_type:external_id[:platform_id][@source]" → newItemId`) and resolves entries via this map rather than raw collection_item_id values. For games, the key includes `platform_id` to distinguish the same game on different platforms; for multi-source media it includes `source`, without which two titles sharing a numeric id across providers (an AniList and a Kitsu anime) would collapse onto one item. Lookup falls back to the keys without platform and source for backward compatibility with older exports. Animation items are stored in `movies` (animated films) or `tv_shows` (animated series) based on their `AnimationSource`. Visual novel items are stored in `visual_novels` with VNDB string IDs (e.g. "v17"). Manga items are stored in `mangas` with AniList integer IDs. Seasons are preloaded when a TV show or animation series is added to a collection. Episodes are included from the local cache for each TV show in the collection.

### Tags Object

Contains the global tag definitions used by the exported collection's items. Only present in full exports when at least one item is tagged.

| Field | Type | Description |
|-------|------|-------------|
| name | string | Tag name (unique app-wide, case-insensitive) |
| color | int? | Tag background color (0xAARRGGBB int), null for default |
| text_color | int? | Tag label text color (0xAARRGGBB int), null for default |
| sort_order | int | Display order |
| folder | string? | Name of the tag's folder; absent when the tag sits outside any folder |
| folder_color | int? | Folder color (0xAARRGGBB int), written together with `folder` |

A tag created on import lands in its `folder`, which is created with `folder_color` when missing (matched case-insensitively). A tag that already exists keeps the folder it has.

Item-tag assignments are stored per-item via the `tag_names` array (see Item Object); the legacy single `tag_name` field is still written and accepted. On import, names are resolved case-insensitively into the global tag set (missing tags are created with the exported colors), then item links are written into the `item_tags` junction. The `tag_names` order carries the item's manual tag arrangement: when it differs from the global tag order, explicit per-item positions are written on import, otherwise the item keeps following the global sort.

### Tracker Data Object

Contains RetroAchievements (or other tracker) progress data for games in the collection. Only present in full exports when "Include user data" is enabled and games have tracker data.

| Field | Type | Description |
|-------|------|-------------|
| tracker_type | string | Tracker identifier: `"ra"`, `"steam"`, `"trakt"` |
| game_id | int | IGDB game ID (links to `games.id`) |
| tracker_game_id | string | Game ID in the tracker (RA GameID, Steam AppID) |
| tracker_game_title | string? | Game title in the tracker |
| achievements_earned | int? | Number of earned achievements |
| achievements_total | int? | Total achievements |
| achievements_earned_hardcore | int? | Hardcore achievements (RA) |
| award_kind | string? | Award type: `"mastered-hardcore"`, `"beaten-softcore"`, etc. |
| award_date | int? | Unix timestamp of award |
| last_played_at | int? | Unix timestamp of last activity |
| last_synced_at | int | Unix timestamp of last sync |

On import, tracker data is upserted into `tracker_game_data` via `TrackerDao.upsertGameDataBatch()`. This preserves the RA achievements section in game detail cards without requiring a re-import from RetroAchievements.

When `media` is present during import, data is restored directly from the file via `fromDb()` — no API calls to IGDB/TMDB/VNDB are needed. TV seasons and episodes are also restored if present.

When `media` is absent (light export or older full exports), the app refetches each item from the provider named by its `source`: TMDB or TVmaze for shows, AniList or Kitsu for anime, AniList / MangaBaka / MangaDex / Kitsu for manga, and the five book providers. A missing `source` falls back to the media type's default (`tmdb` for shows, `anilist` for manga and anime), which is what pre-0.40 files carry. Books and MangaDex manga also need `native_id`; without it the item is left unresolved rather than fetched from the wrong provider. One provider failing only drops its own items — the rest of the import continues.

---

## How Import Works

### Light (`.xcoll`)

1. App reads the file and creates a collection
2. Inserts items with their metadata (comments)
3. Fetches full game/movie/TV/VN/manga data from IGDB/TMDB/VNDB/AniList using IDs

### Full (`.xcollx`)

1. If `media` section is present — restores Game/Movie/TvShow/VisualNovel/Manga/TvSeason/TvEpisode data from embedded data (offline)
2. If `media` section is absent — fetches data from IGDB/TMDB/VNDB/AniList APIs (online, same as light import)
3. Creates collection and inserts items with metadata
4. Restores collection-level canvas (viewport, items, connections)
5. Restores per-item canvases (embedded in `_canvas` field of each item)
   and watched-episode marks (embedded in `_watched_episodes`, when
   `user_data` is present)
6. Restores cover images and canvas images from base64 to local disk cache
7. Restores tier lists — creates tier list, saves definitions, resolves entries via `itemIdMapping` (`media_type:external_id` → new item ID)
8. Restores tracker data (RA progress) if present — upserts into `tracker_game_data`
9. Restores per-item marks (embedded in `_marks` field of each item, when `user_data` is present) — re-anchored to the new item ID; idempotent on re-import

Custom cards (`media.custom_items`) keep their `id` when nothing in the target
database uses it — no card, no `custom` item, board card or mood grid cell.
A taken id gets a new one, and items, board cards and `custom_covers/<id>…`
images follow it. A `custom` item whose card is missing from the file is not
imported; a light `.xcoll` carries no cards, so it imports none of them.
