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
      className="border-y border-[#E6E0D5] bg-[#F2EDE4]/70 py-16 sm:py-24"
    >
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="max-w-2xl">
          <p className="text-xs font-semibold uppercase tracking-widest text-[#244B41]">
            Why Focus Log Wins the Moment Focus Breaks
          </p>
          <h2
            id="comparison-heading"
            className="font-display mt-3 text-3xl font-medium text-[#1C1917] sm:text-4xl"
          >
            Beyond simple app blockers and passive trackers.
          </h2>
          <p className="mt-3 text-base text-[#57534E]">
            Tools like Opal lock apps; trackers like Rize log desktop windows afterward. Focus Log
            owns the critical 15 seconds when real life interrupts deep work.
          </p>
        </div>

        <div className="paper-card mt-10 overflow-hidden rounded-3xl">
          <div className="overflow-x-auto">
            <table className="w-full min-w-[680px] border-collapse text-left text-sm">
              <thead>
                <tr className="border-b border-[#E6E0D5] bg-[#FAF8F4]">
                  <th
                    scope="col"
                    className="px-6 py-4 text-xs font-semibold uppercase tracking-wider text-[#57534E]"
                  >
                    Capability
                  </th>
                  <th
                    scope="col"
                    className="bg-[#E6F0EC]/70 px-6 py-4 text-xs font-bold uppercase tracking-wider text-[#244B41]"
                  >
                    Focus Log
                  </th>
                  <th
                    scope="col"
                    className="px-6 py-4 text-xs font-semibold uppercase tracking-wider text-[#57534E]"
                  >
                    App Blockers (e.g. Opal)
                  </th>
                  <th
                    scope="col"
                    className="px-6 py-4 text-xs font-semibold uppercase tracking-wider text-[#57534E]"
                  >
                    Passive Trackers (e.g. Rize)
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#E6E0D5]">
                {COMPARISON_ROWS.map((row) => (
                  <tr
                    key={row.capability}
                    className={row.highlight ? 'bg-white' : 'bg-[#FAF8F4]/40'}
                  >
                    <th scope="row" className="px-6 py-4 font-semibold text-[#1C1917]">
                      {row.capability}
                    </th>
                    <td className="bg-[#E6F0EC]/40 px-6 py-4 font-semibold text-[#244B41]">
                      {row.focusLog}
                    </td>
                    <td className="px-6 py-4 text-[#57534E]">{row.appBlockers}</td>
                    <td className="px-6 py-4 text-[#57534E]">{row.desktopTrackers}</td>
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
