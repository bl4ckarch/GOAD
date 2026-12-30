// Simple red work-jumpsuit silhouette. No face, no mask.
export default function Jumpsuit({ size = 64, title = 'The Mint' }) {
  return (
    <svg width={size} height={size * 1.5} viewBox="0 0 80 120" role="img" aria-label={title} className="jumpsuit">
      <title>{title}</title>
      <g fill="#b30000">
        <circle cx="40" cy="14" r="11" />
        <path d="M30 28 H50 L66 40 L62 70 L54 66 L54 116 H43 L40 82 L37 116 H26 L26 66 L18 70 L14 40 Z" />
      </g>
      <path d="M40 30 V82" stroke="#0b0b0b" strokeWidth="1.5" fill="none" />
      <rect x="30" y="52" width="9" height="8" fill="none" stroke="#0b0b0b" strokeWidth="1.2" />
    </svg>
  );
}
