"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft } from "lucide-react";
import { canGoBackInApp } from "@/components/app/NavigationHistory";
import { cn } from "@/lib/utils";

/**
 * "Back" link with an arrow icon, used above page titles (owner, 2026-12-07).
 * - `onBack`: an in-page step back (e.g. close a detail view); `href` is then only the link target.
 * - `previous`: return to the page the user came from; `href` is used when there is none (D-155).
 */
export function BackLink({
  href,
  children,
  className,
  previous = false,
  onBack,
}: {
  href: string;
  children: React.ReactNode;
  className?: string;
  previous?: boolean;
  onBack?: () => void;
}) {
  const router = useRouter();
  return (
    <Link
      href={href}
      prefetch={false}
      onClick={(event) => {
        if (event.metaKey || event.ctrlKey || event.shiftKey || event.button !== 0) return;
        if (onBack) {
          event.preventDefault();
          onBack();
        } else if (previous && canGoBackInApp()) {
          event.preventDefault();
          router.back();
        }
      }}
      className={cn(
        "inline-flex w-fit items-center gap-1.5 rounded-sm text-sm text-muted-foreground hover:text-primary focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-none",
        className,
      )}
    >
      <ArrowLeft aria-hidden className="size-4" />
      {children}
    </Link>
  );
}
