<!-- LOVABLE:BEGIN -->
> [!IMPORTANT]
> This project is connected to [Lovable](https://lovable.dev). Avoid rewriting
> published git history — force pushing, or rebasing/amending/squashing commits
> that are already pushed — as it rewrites history on Lovable's side and the
> user will likely lose their project history.
>
> Commits you push to the connected branch sync back to Lovable and show up in
> the editor, so keep the branch in a working state.

## What Lovable manages

Rules outside this block are the project's own. Change the pieces below in
Lovable, not by hand. With the [Lovable MCP](https://mcp.lovable.dev)
connected, `send_message` asks Lovable to do it; otherwise ask the user to
use the editor.

- **Database.** Do not add or edit `supabase/migrations/` or `drizzle/`.
  Ask Lovable to change the schema.
- **Generated files.** Do not edit a file whose header says it is automatically
  generated.
- **AI gateway.** Keep model calls on Lovable's gateway, and keep
  `LOVABLE_API_KEY` out of browser code.
- **Connectors.** Lovable provides native connectors. `list_connectors` shows
  which are enabled; `add_connector` only returns the dashboard link. When a
  connector is enabled, calls go through the connector gateway and need
  `LOVABLE_API_KEY`. When Lovable does not provide one, users can bring their
  own key and store it in Secrets.
- **Secrets.** Lovable manages them. Do not put secret values in the repo.
<!-- LOVABLE:END -->

## Import and playback architecture
- Keep the target framework and generated Cloud bindings when importing repository updates; source backend identifiers must not replace this project's connection.
- Preserve the established content routes and use the authenticated layout for new server-loaded pages; this avoids duplicate home routes and unauthenticated SSR reads.
- Resolve DUB episodes with the season-aware MAL resolver and merge provider/API skip timestamps; raw AniList IDs and season-local offsets cannot identify every correct stream.
- Normalize TMDB episode numbers to season positions (toSeasonRelative) before adding prior-season offsets; One Piece-style seasons use absolute numbers and were double-counted.
- Bind playback and skip events to the current stream and dispose relay listeners on source changes; obsolete frames must not advance or seek the new episode.
- Auto-skip by timestamp seeking rather than synthetic provider clicks; provider click handlers can launch ads.
- Retain ghyd's bounded per-stream recovery and validated sports embeds; use direct sports playback by default and Birch Relay when the separate sports preference is selected, without external browser feed fallback in relay mode because provider restrictions differ.
- Sports pages and players share the public read-only sports-feed API route, not a client-only route's server function; recover rejected requests and error feeds through the public provider and validated browser schedule cache without refreshing stale timestamps.
- Auto re-fullscreen uses the persisted playback preference and a stable episode player host; make only one restore attempt per automatic episode change and offer a manual fullscreen button if browser gesture rules reject it.
- Fullscreen hosts explicitly size their player descendants and hide logs; serialize native fullscreen requests to avoid collapsed or overlapping fullscreen states.
- Outro skips advance through the shared once-per-episode navigation handler; relay skip events must identify the current stream to prevent stale episode changes.
- Watch Party Dub waits for the season-aware resolver, never stored AniList playback guesses; hosts share audio changes and guests may override audio locally without changing the shared clock.
- Relay document failures share the existing bounded stream recovery budget because iframe load events do not report provider HTTP errors.
- Party playback must never mute a viewer to bypass autoplay restrictions; request a local sound-enabling tap instead, preserving the shared clock and viewer volume during sync.
