import { type SportsFeed } from "./sports";
import { requestSportsFeed } from "./sports-feed";

let cached: SportsFeed | undefined;
let pending: Promise<SportsFeed> | undefined;
export async function fetchSportsFeed(): Promise<SportsFeed> {
  if (cached && Date.now() - cached.updatedAt < 60_000) return cached;
  if (pending) return pending;
  pending = (async () => {
    try {
      cached = await requestSportsFeed();
      return cached;
    } catch {
      console.warn("Sports provider request failed: network, HTTP, or invalid feed response");
      return { events: cached?.events ?? [], updatedAt: cached?.updatedAt ?? Date.now(), error: "The sports provider is unavailable right now. Please try again shortly." };
    } finally { pending = undefined; }
  })();
  return pending;
}