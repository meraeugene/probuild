"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

// In-app page trail for this tab. Lets "Back" return to the page the user came from,
// and fall back to a fixed page when they opened the link directly (D-155).
const trail: string[] = [];

export function canGoBackInApp() {
  return trail.length > 1;
}

/** Mounted once in the app layout; records each page the user moves to. */
export function NavigationHistory() {
  const pathname = usePathname();
  useEffect(() => {
    if (trail.at(-1) === pathname) return;
    // Landing on the page before the current one means the user went back: drop the last step.
    if (trail.at(-2) === pathname) trail.pop();
    else trail.push(pathname);
  }, [pathname]);
  return null;
}
