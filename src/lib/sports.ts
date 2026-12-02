import { z } from "zod";

const embed = z.string().url().refine(value => {
  const url = new URL(value);
  return url.protocol === "https:" && !url.username && !url.password && url.hostname === "taifood-blog.asia" && url.pathname.startsWith("/embed/");
});
const sourceSchema = z.object({ id: z.number(), source_tag: z.string().optional(), locale: z.string().optional(), iframe: embed });
const eventSchema = sourceSchema.extend({
  name: z.string(), tag: z.string().default(""), starts_at: z.number(), ends_at: z.number(),
  always_live: z.union([z.number(), z.boolean()]), substreams: z.array(sourceSchema).default([]),
});
const feedSchema = z.object({ success: z.literal(true), streams: z.array(z.object({ category: z.string(), streams: z.array(z.unknown()) })) });
export type SportsSource = { id: string; label: string; language: string; url: string };
export type SportsEvent = { id: string; title: string; category: string; league: string; startsAt: number; endsAt: number; channel: boolean; sources: SportsSource[] };
export type SportsFeed = { events: SportsEvent[]; updatedAt: number; error: string | null };
export const sportsFeedSchema = z.object({
  events: z.array(z.object({
    id: z.string(), title: z.string(), category: z.string(), league: z.string(),
    startsAt: z.number().finite(), endsAt: z.number().finite(), channel: z.boolean(),
    sources: z.array(z.object({ id: z.string(), label: z.string(), language: z.string(), url: embed })),
  })),
  updatedAt: z.number().finite(), error: z.string().nullable(),
});
export type SportsView = "live" | "upcoming" | "channels";

export function parseSportsFeed(raw: unknown): SportsEvent[] {
  const feed = feedSchema.parse(raw);
  return feed.streams.flatMap(group => {
    // This category also includes cartoons and news, not just sport.
    if (group.category === "24/7 Streams") return [];
    return group.streams.flatMap(rawEvent => {
      const parsed = eventSchema.safeParse(rawEvent);
      if (!parsed.success) return [];
      const event = parsed.data;
      return [{ id: String(event.id), title: event.name, category: group.category, league: event.tag,
        startsAt: event.starts_at * 1000, endsAt: event.ends_at * 1000, channel: Boolean(event.always_live),
        sources: [event, ...event.substreams].map(source => ({ id: String(source.id), label: source.source_tag ?? "Alternative stream", language: source.locale ?? "en", url: source.iframe })),
      }];
    });
  });
}

export function sportsStatus(event: SportsEvent, now: number): "live" | "upcoming" | "ended" | "channel" {
  if (event.channel) return "channel";
  if (event.startsAt > now) return "upcoming";
  if (event.endsAt <= now) return "ended";
  return "live";
}

export function filterSports(events: SportsEvent[], view: SportsView, category: string, search: string, now: number) {
  return events.filter(event => sportsStatus(event, now) === (view === "channels" ? "channel" : view)
    && (!category || event.category === category)
    && `${event.title} ${event.league}`.toLowerCase().includes(search.trim().toLowerCase()))
    .sort((a, b) => a.startsAt - b.startsAt || a.title.localeCompare(b.title));
}