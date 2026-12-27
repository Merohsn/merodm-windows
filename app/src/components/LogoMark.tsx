import arrow from "../assets/mero-arrow.png";
import icon from "../assets/mero-icon.png";

/**
 * MeroDM's arrow mark: his artwork without the wordmark, so it stays legible where it is drawn
 * small (13-28 px). From 48 px the wordmark reads, and the full artwork is used instead.
 */
export function LogoMark({ size = 22 }: { size?: number; glass?: "white" | "indigo" }) {
  return <img src={arrow} width={size} height={size} alt="" aria-hidden="true" className="logo-mark" draggable={false} />;
}

/** Mark on the rounded brand tile (reads the same in both themes). */
export function BrandTile({ size = 28 }: { size?: number }) {
  const art = size >= 48 ? icon : arrow;
  return (
    <span className="brand-tile" style={{ width: size, height: size, borderRadius: size * 0.29, background: "#fff", overflow: "hidden" }}>
      <img src={art} width={size} height={size} alt="" aria-hidden="true" draggable={false} />
    </span>
  );
}
