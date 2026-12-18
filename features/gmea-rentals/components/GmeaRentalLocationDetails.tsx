"use client";
import { BackLink } from "@/components/app/BackLink";
import type { RentalLocation } from "@/features/gmea-rentals/utils/rentalPortfolioSelectors";
import type { GmeaRental, RentalOperationsData } from "@/features/gmea-rentals/types";
import GmeaRentalFinancialSummary from "@/features/gmea-rentals/components/GmeaRentalFinancialSummary";
import GmeaRentalTransactions from "@/features/gmea-rentals/components/GmeaRentalTransactions";
import { useRentalTransactions } from "@/features/gmea-rentals/hooks/useRentalTransactions";

export default function GmeaRentalLocationDetails({ location, operations, rentals, canEdit, onBack }: {
  location: RentalLocation; operations: RentalOperationsData; rentals: GmeaRental[]; canEdit: boolean; onBack: () => void;
}) {
  const transactions = useRentalTransactions(location.rentals, location.expenses);
  return <section aria-label="Rental location details" className="space-y-4">
    <BackLink href="/gmea-rentals" onBack={onBack}>Back</BackLink>
    <header><h2 className="wrap-break-word text-2xl font-semibold">{location.name}</h2><p className="mt-1 text-sm text-slate-500">{location.clients.join(", ")} · {location.rentals.length} {location.rentals.length === 1 ? "rental" : "rentals"}</p></header>
    <GmeaRentalFinancialSummary summary={location.summary} label="Location payment and expense totals" />
    <GmeaRentalTransactions state={transactions} operations={operations} rentals={rentals} canEdit={canEdit} />
  </section>;
}
