import { BackLink } from "@/components/app/BackLink";
import type { GmeaOverviewMetric } from "@/features/gmea-overview/types";
import { formatOverviewMetric, GMEA_OVERVIEW_METRICS } from "@/features/gmea-overview/utils/gmeaOverviewMetrics";

export default function GmeaOverviewDetailsHeader({ metric, value, count }: { metric: GmeaOverviewMetric; value: number; count: number }) {
  const definition = GMEA_OVERVIEW_METRICS.find((item) => item.id === metric)!;
  return <>
    <header className="workspace-page-header flex flex-wrap items-start justify-between gap-4 pb-5">
      <div className="min-w-0">
        <BackLink href="/gmea-overview" previous className="mb-5">Back</BackLink>
        <h1 className="text-[28px] font-semibold tracking-tight text-[#1d1d1f]">{definition.label}</h1>
        <p className="mt-1 text-sm text-[#53736f]">View the records behind this dashboard total.</p>
      </div>
    </header>
    <section aria-label={`${definition.label} summary`} className="space-y-2 py-1">
      <div className="flex flex-wrap items-baseline gap-x-4 gap-y-1">
        <p className={`text-[32px] font-semibold tracking-tight tabular-nums ${metric === "loss" ? "text-rose-700" : "text-primary"}`}>{formatOverviewMetric(value, metric)}</p>
        <p className="text-sm text-[#53736f]">{count} {count === 1 ? "record" : "records"}</p>
      </div>
      <p className="max-w-4xl text-[13px] leading-6 text-[#53736f]">{definition.description}</p>
    </section>
  </>;
}
