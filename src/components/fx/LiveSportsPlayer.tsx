import { useEffect, useRef, useState } from "react";
import { Maximize, Minimize } from "lucide-react";
import { Button } from "@/components/ui/button";
import { isPlayerFullscreen, onFullscreenChange, togglePlayerFullscreen } from "@/lib/player-fullscreen";

// Sports embeds refuse sandboxed or relayed players, so they load directly.
// The URL is limited to the validated provider embed by parseSportsFeed.
export function LiveSportsPlayer({ src, title }: { src: string; title: string }) {
  const frameRef = useRef<HTMLIFrameElement | null>(null);
  const [isFull, setIsFull] = useState(false);
  useEffect(() => {
    const sync = () => setIsFull(isPlayerFullscreen(frameRef.current));
    sync();
    return onFullscreenChange(sync);
  }, []);
  const fullscreen = async () => {
    const result = await togglePlayerFullscreen(frameRef.current);
    if (result === "unsupported") setIsFull(false);
  };
  return <>
    <div data-player-wrapper className="relative aspect-video w-full overflow-hidden rounded-lg bg-background ring-1 ring-border">
      <iframe ref={frameRef} src={src} title={title} className="size-full border-0" allow="autoplay; fullscreen; encrypted-media; picture-in-picture" allowFullScreen />
    </div>
    <div className="mt-3">
      <Button variant="outline" onClick={() => void fullscreen()} aria-pressed={isFull} title={isFull ? "Exit fullscreen" : "Fullscreen player"}>
        {isFull ? <Minimize /> : <Maximize />}{isFull ? "Exit Fullscreen" : "Fullscreen"}
      </Button>
    </div>
  </>;
}
