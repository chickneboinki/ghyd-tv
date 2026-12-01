import { describe, expect, it } from "vitest";
import { bingeApiUrl, orderServers, withPreferredServer } from "@/lib/server-order";

describe("player server order", () => {
  it("tries Super Barbarian first for movies, TV and anime sub", () => {
    expect(new URL(withPreferredServer("https://framextv.cc/embed/550?autoplay=1")).searchParams.get("provider")).toBe("super_barbarian");
    expect(new URL(withPreferredServer("https://framextv.cc/embed/1399/1/2?autoplay=1")).searchParams.get("provider")).toBe("super_barbarian");
  });
  it("keeps Royal Champion as the last server", () => {
    expect(orderServers([{ id: "royal_champion" }, { id: "headhunter" }, { id: "super_barbarian" }, { id: "miner" }]).map(s => s.id)).toEqual(["super_barbarian", "headhunter", "miner", "royal_champion"]);
  });
  it("builds BingeAPI embed URLs for movies and TV episodes", () => {
    expect(bingeApiUrl("movie", "693134")).toBe("https://bingeapi.st/embed/movie/693134");
    expect(bingeApiUrl("tv", "1399", 2, 5)).toBe("https://bingeapi.st/embed/tv/1399/2/5");
  });
});
