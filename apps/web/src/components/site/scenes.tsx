/** The palm of the app icon (design/app-icon/app-icon.svg), without its beach. */
function Palm({ className }: { className?: string }) {
  return (
    <svg aria-hidden="true" viewBox="20 40 640 900" className={className}>
      <path d="M235 905 C 250 760 245 560 330 330" stroke="#8A4B2A" strokeWidth="52" fill="none" strokeLinecap="round"/>

      <path d="M226 840 h40 M226 760 h40 M232 680 h40 M245 600 h40 M262 520 h40 M282 440 h40" stroke="#6B3820" strokeWidth="10" strokeLinecap="round" transform="translate(-6 0)"/>

      <g transform="translate(330 330)">
      <path d="M0 0 C 75 -70 210 -3 300 120 C 195 62 90 24 0 0 Z" fill="#0A6B49" transform="rotate(-160)"/>
      <path d="M0 0 C 65 -60 182 -19 260 70 C 169 33 78 21 0 0 Z" fill="#0E8A5F" transform="rotate(-120)"/>
      <path d="M0 0 C 65 -60 182 -19 260 70 C 169 33 78 21 0 0 Z" fill="#0E8A5F" transform="rotate(-60)"/>
      <path d="M0 0 C 75 -70 210 -3 300 120 C 195 62 90 24 0 0 Z" fill="#0A6B49" transform="rotate(-20)"/>
      <path d="M0 0 C 62 -55 175 20 250 140 C 162 76 75 19 0 0 Z" fill="#0E8A5F" transform="rotate(-195)"/>
      <path d="M0 0 C 62 -55 175 20 250 140 C 162 76 75 19 0 0 Z" fill="#0E8A5F" transform="rotate(15)"/>
      <path d="M0 0 C 48 -50 133 -40 190 10 C 124 -2 57 18 0 0 Z" fill="#0A6B49" transform="rotate(-90)"/>
      <circle r="26" fill="#0A6B49"/>
      </g>

      <circle cx="345" cy="360" r="26" fill="#8A4B2A"/>
      <circle cx="305" cy="365" r="24" fill="#6B3820"/>
    </svg>
  );
}

/*
 * The scenes keep their own scale and stay centered; on a screen wider than the drawing the sea and
 * the sand run on past its edges. The page clips what sticks out sideways.
 */
const CENTERED = "absolute left-1/2 w-auto max-w-none -translate-x-1/2 overflow-visible";

/**
 * The beach at sunset behind the top of the home page. It is taller on a phone, where the sun and
 * the palm show between the text and the phone picture. The parent is `relative`.
 */
export function SunsetBeach() {
  return (
    <>
      <svg aria-hidden="true" viewBox="0 0 1440 420"
        className={`${CENTERED} bottom-0 h-[max(420px,calc(1000px-60vw))]`}>
        <circle cx="700" cy="170" r="118" className="fill-site-sun" />
        <rect x="-2000" y="170" width="5440" height="250" className="fill-site-violet" />
        <path d="M630 212h140M660 246h80M682 278h36" className="stroke-site-sun" strokeWidth="13" strokeLinecap="round" opacity=".75" />
        <path d="M-2000 400C-1000 400-250 381 0 345C420 285 980 285 1440 350C1690 386 2440 400 3440 400V420H-2000Z" className="fill-site-sun" />
        <path d="M-2000 400C-1000 400-250 381 0 345C420 285 980 285 1440 350C1690 386 2440 400 3440 400" fill="none" className="stroke-site-ground" strokeWidth="13" />
      </svg>
      <Palm className="absolute bottom-4 start-[clamp(-70px,-2vw,20px)] h-[max(310px,calc(780px-60vw))] w-auto overflow-visible" />
    </>
  );
}

/** Stars for the top of a night section. */
export function Stars() {
  return (
    <svg aria-hidden="true" viewBox="0 0 1440 240" preserveAspectRatio="xMidYMin slice"
      className="absolute inset-x-0 top-0 h-[92px] w-full fill-site-sun">
      <circle cx="120" cy="70" r="3" /><circle cx="420" cy="50" r="3" /><circle cx="760" cy="60" r="2" />
      <circle cx="1190" cy="60" r="2" /><circle cx="1390" cy="40" r="2" />
    </svg>
  );
}

/** The same beach at night, running into the footer. */
export function NightBeach() {
  return (
    <svg aria-hidden="true" viewBox="0 0 1440 190" className={`${CENTERED} -bottom-px h-[191px]`}>
      <circle cx="980" cy="70" r="44" className="fill-site-ground" />
      <rect x="-2000" y="90" width="5440" height="100" fill="#3a1a85" />
      <path d="M930 112h100M955 130h50" className="stroke-site-ground" strokeWidth="7" strokeLinecap="round" opacity=".5" />
      <path d="M-2000 180C-1000 180-250 171 0 150C420 115 980 115 1440 152C1690 174 2440 180 3440 180V190H-2000Z" className="fill-site-dusk" />
    </svg>
  );
}

/** A low strip of the beach, for the top of an inner page. */
export function Horizon() {
  return (
    <div className="relative -mb-px h-[120px]">
      <svg aria-hidden="true" viewBox="0 0 1440 120" className={`${CENTERED} bottom-0 h-[120px]`}>
        <circle cx="800" cy="60" r="56" className="fill-site-sun" />
        <rect x="-2000" y="60" width="5440" height="60" className="fill-site-deep" />
        <path d="M-2000 114C-1000 114-250 115 0 98C420 70 980 70 1440 100C1690 118 2440 114 3440 114V120H-2000Z" className="fill-site-ground" />
      </svg>
    </div>
  );
}
