import { ReactNode } from "react";

interface MobileShellProps {
  children: ReactNode;
}

/**
 * MobileShell — phone-frame on desktop, full-screen on mobile.
 * Centers the app at a max-width of 430px (iPhone Pro Max width).
 */
const MobileShell = ({ children }: MobileShellProps) => {
  return (
    <div className="min-h-screen w-full bg-gradient-hero flex items-center justify-center md:p-6">
      <div className="relative w-full md:max-w-[430px] md:h-[900px] md:rounded-[3rem] md:shadow-elegant md:border md:border-border bg-background overflow-hidden flex flex-col min-h-screen md:min-h-0">
        {children}
      </div>
    </div>
  );
};

export default MobileShell;
