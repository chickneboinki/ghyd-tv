import { parseSportsFeed, type SportsFeed } from "./sports";

// Public schedule only: never send account credentials to the provider.
export async function requestSportsFeed(): Promise<SportsFeed> {
  const response = await fetch("https://api.ppv.st/api/streams", {
    headers: { Accept: "application/json" },
    credentials: "omit",
    redirect: "follow",
    signal: AbortSignal.timeout(10_000),
  });
  if (!response.ok) throw new Error(`Sports feed returned ${response.status}`);
  return { events: parseSportsFeed(await response.json()), updatedAt: Date.now(), error: null };
}

export async function recoverSportsFeed(feed: SportsFeed): Promise<SportsFeed> {
  if (!feed.error || typeof window === "undefined") return feed;
  try {
    return await requestSportsFeed();
  } catch {
    // Retain any cached matches if both connections fail.
    return feed;
  }
}