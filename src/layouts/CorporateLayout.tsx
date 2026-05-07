import { Link, Outlet, useLocation } from "react-router-dom";
import { Plus } from "lucide-react";
import MobileShell from "@/components/MobileShell";
import { CorporateBottomNav } from "@/components/CorporateBottomNav";

const CorporateLayout = () => {
  const { pathname } = useLocation();
  const showFab = pathname === "/corporate" || pathname.startsWith("/corporate/postings");

  return (
    <MobileShell>
      <div className="relative flex flex-col h-full min-h-screen md:min-h-0 md:h-[900px]">
        <main className="flex-1 overflow-y-auto">
          <Outlet />
        </main>
        {showFab && (
          <Link
            to="/corporate/postings/new"
            className="absolute bottom-24 right-5 h-14 w-14 rounded-2xl bg-gradient-accent text-white grid place-items-center shadow-elegant hover:-translate-y-0.5 transition-transform z-30"
            aria-label="Yeni ilan"
          >
            <Plus className="h-6 w-6" />
          </Link>
        )}
        <CorporateBottomNav />
      </div>
    </MobileShell>
  );
};

export default CorporateLayout;
