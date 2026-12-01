import { queryOptions } from "@tanstack/react-query";
import { getSportsFeed } from "./sports.functions";
import { recoverSportsFeed } from "./sports-feed";

export const sportsQueryOptions = () => queryOptions({
  queryKey: ["sports", "schedule"], queryFn: async () => recoverSportsFeed(await getSportsFeed()),
  staleTime: 60_000, refetchInterval: 60_000, retry: 1,
});