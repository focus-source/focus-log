interface ComparisonRow {
  capability: string;
  focusLog: string;
  appBlockers: string;
  desktopTrackers: string;
  highlight?: boolean;
}

const COMPARISON_ROWS: ReadonlyArray<ComparisonRow> = [
  {
    capability: 'Real-world interruption capture (<300 ms voice)',
    focusLog: 'Yes — instant tap pauses timer & logs voice',
    appBlockers: 'No — silent when calls/people interrupt',
    desktopTrackers: 'No — passive app title logs only',
    highlight: true,
  },
  {
    capability: 'AI Re-Entry Brief to recover deep context',
    focusLog: 'Yes — restores anchor & remaining time',
    appBlockers: 'No — manual re-orientation',
    desktopTrackers: 'No — retroactive charts only',
    highlight: true,
  },
  {
    capability: 'Automatic open-loop to-do extraction',
    focusLog: 'Yes — calls, DMs & thoughts parsed into loops',
    appBlockers: 'No',
    desktopTrackers: 'No',
  },
  {
    capability: 'Cognitive-load & energy-adaptive focus windows',
    focusLog: 'Yes — tailored splits + -5m/+5m overrides',
    appBlockers: 'Fixed countdown or schedule',
    desktopTrackers: 'Tracks post-hoc only',
  },
  {
    capability: 'Non-screen restorative break coaching',
    focusLog: 'Yes — drain-scaled resets & anti-scroll nudge',
    appBlockers: 'Optional blanket unlock',
    desktopTrackers: 'Basic break reminders',
  },
  {
    capability: 'On-device privacy mode & auto-expiring audio',
    focusLog: 'Yes — full local mode + zero-telemetry redaction',
    appBlockers: 'Varies',
    desktopTrackers: 'Always-on cloud screen/app logs',
  },
];

export function ComparisonMatrix() {
  return (
    <section
      id="comparison"
      aria-labelledby="comparison-heading"
      className="border-y border-[var(--border-hairline)] bg-[var(--bg-sand)]/70 py-16 sm:py-24"
    >
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="max-w-2xl">
          <p className="text-xs font-semibold uppercase tracking-widest text-[var(--moss-container-ink)]">
            Why Focus Log Wins the Moment Focus Breaks
          </p>
          <h2
            id="comparison-heading"
            className="font-display mt-3 text-3xl font-medium text-[var(--ink-primary)] sm:text-4xl"
          >
            Beyond simple app blockers and passive trackers.
          </h2>
          <p className="mt-3 text-base text-[var(--ink-secondary)]">
            Tools like Opal lock apps; trackers like Rize log desktop windows afterward. Focus Log
            owns the critical 15 seconds when real life interrupts deep work.
          </p>
        </div>

        <div className="paper-card mt-10 overflow-hidden rounded-3xl">
          <div className="overflow-x-auto">
            <table className="w-full min-w-[680px] border-collapse text-left text-sm">
              <thead>
                <tr className="border-b border-[var(--border-hairline)] bg-[var(--bg-paper)]">
                  <th
                    scope="col"
                    className="px-6 py-4 text-xs font-semibold uppercase tracking-wider text-[var(--ink-secondary)]"
                  >
                    Capability
                  </th>
                  <th
                    scope="col"
                    className="bg-[var(--moss-100)] px-6 py-4 text-xs font-bold uppercase tracking-wider text-[var(--moss-container-ink)]"
                  >
                    Focus Log
                  </th>
                  <th
                    scope="col"
                    className="px-6 py-4 text-xs font-semibold uppercase tracking-wider text-[var(--ink-secondary)]"
                  >
                    App Blockers (e.g. Opal)
                  </th>
                  <th
                    scope="col"
                    className="px-6 py-4 text-xs font-semibold uppercase tracking-wider text-[var(--ink-secondary)]"
                  >
                    Passive Trackers (e.g. Rize)
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[var(--border-hairline)]">
                {COMPARISON_ROWS.map((row) => (
                  <tr
                    key={row.capability}
                    className={row.highlight ? 'bg-[var(--bg-surface)]' : 'bg-[var(--bg-paper)]/50'}
                  >
                    <th scope="row" className="px-6 py-4 font-semibold text-[var(--ink-primary)]">
                      {row.capability}
                    </th>
                    <td className="bg-[var(--moss-100)]/45 px-6 py-4 font-semibold text-[var(--moss-container-ink)]">
                      {row.focusLog}
                    </td>
                    <td className="px-6 py-4 text-[var(--ink-secondary)]">{row.appBlockers}</td>
                    <td className="px-6 py-4 text-[var(--ink-secondary)]">{row.desktopTrackers}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </section>
  );
}
