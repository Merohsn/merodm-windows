import mark from "../assets/mero-mark.png";
import icon from "../assets/mero-icon.png";

/** MeroDM's arrow mark (the artwork from the MeroDM launcher icon), drawn from the shipped PNGs. */
export function LogoMark({ size = 22 }: { size?: number; glass?: "white" | "indigo" }) {
  return <img src={mark} width={size} height={size} alt="" aria-hidden="true" className="logo-mark" draggable={false} />;
}

/** Mark on the rounded brand tile (reads the same in both themes). */
export function BrandTile({ size = 28 }: { size?: number }) {
  return (
    <span className="brand-tile" style={{ width: size, height: size, borderRadius: size * 0.29, background: "#fff", overflow: "hidden" }}>
      <img src={icon} width={Math.round(size * 0.92)} height={Math.round(size * 0.92)} alt="" aria-hidden="true" draggable={false} />
    </span>
  );
}
