interface TrustCard {
  badge: string;
  title: string;
  description: string;
}

const PILLARS: ReadonlyArray<TrustCard> = [
  {
    badge: 'Attention Restoration',
    title: 'Real recovery between blocks—never passive feed scrolling',
    description:
      'Grounded in attention restoration theory: after demanding deep work, Focus Log nudges you away from "hard fascination" feeds toward brief offline resets so directed focus replenishes.',
  },
  {
    badge: 'User Agency & Non-Punitive',
    title: 'Adjustable experiments instead of rigid guilt streaks',
    description:
      'Life shifts mid-morning. Adjust focus/break splits with one tap (-5m / +5m), log interruptions without shame, or end a window early cleanly with zero streak-breaking punishment.',
  },
  {
    badge: 'Privacy-First Architecture',
    title: 'On-device modes, transparent permissions & auto-expiring audio',
    description:
      'Run local-only heuristics that block cloud audio/AI calls completely, choose when shields or mic are active, inspect every open permission, and purge audio captures automatically.',
  },
];

export function PsychologyPrivacyStrip() {
  return (
    <section
      id="psychology-privacy"
      aria-labelledby="psychology-heading"
      className="mx-auto max-w-6xl px-4 py-16 sm:px-6 sm:py-24"
    >
      <div className="max-w-2xl">
        <p className="text-xs font-semibold uppercase tracking-widest text-[#244B41]">
          Psychology &amp; Privacy Pillars
        </p>
        <h2
          id="psychology-heading"
          className="font-display mt-3 text-3xl font-medium text-[#1C1917] sm:text-4xl"
        >
          Built to respect human cognition and your boundaries.
        </h2>
      </div>

      <div className="mt-10 grid gap-6 md:grid-cols-3">
        {PILLARS.map((pillar) => (
          <article
            key={pillar.badge}
            className="paper-card flex flex-col justify-between rounded-3xl p-6"
          >
            <div>
              <span className="inline-block rounded-full border border-[#E6E0D5] bg-[#FAF8F4] px-3 py-1 text-xs font-semibold text-[#244B41]">
                {pillar.badge}
              </span>
              <h3 className="font-display mt-4 text-xl font-medium leading-snug text-[#1C1917]">
                {pillar.title}
              </h3>
              <p className="mt-3 text-sm leading-relaxed text-[#57534E]">{pillar.description}</p>
            </div>
          </article>
        ))}
      </div>
    </section>
  );
}
