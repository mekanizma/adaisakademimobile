import { Outlet } from "react-router-dom";
import MobileShell from "@/components/MobileShell";
import { BottomNav } from "@/components/BottomNav";

const AppLayout = () => (
  <MobileShell>
    <div className="flex flex-col h-full min-h-screen md:min-h-0 md:h-[900px]">
      <main className="flex-1 overflow-y-auto">
        <Outlet />
      </main>
      <BottomNav />
    </div>
  </MobileShell>
);

export default AppLayout;
