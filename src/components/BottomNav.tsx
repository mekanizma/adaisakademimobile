import { NavLink, useLocation } from "react-router-dom";
import { Briefcase, Home, Search, User } from "lucide-react";
import { cn } from "@/lib/utils";

const tabs = [
  { to: "/home", icon: Home, label: "Ana Sayfa" },
  { to: "/search", icon: Search, label: "Keşfet" },
  { to: "/applications", icon: Briefcase, label: "Başvurular" },
  { to: "/profile", icon: User, label: "Profil" },
];

export const BottomNav = () => {
  const { pathname } = useLocation();
  return (
    <nav className="sticky bottom-0 left-0 right-0 z-40 border-t border-border bg-card/90 backdrop-blur-xl">
      <ul className="grid grid-cols-4 px-2 pt-2 pb-[max(0.5rem,env(safe-area-inset-bottom))]">
        {tabs.map((t) => {
          const active = pathname.startsWith(t.to);
          const Icon = t.icon;
          return (
            <li key={t.to}>
              <NavLink
                to={t.to}
                className="group flex flex-col items-center gap-1 rounded-2xl py-2 transition-colors"
              >
                <span
                  className={cn(
                    "grid h-9 w-12 place-items-center rounded-xl transition-all",
                    active ? "bg-accent/15 text-accent" : "text-muted-foreground"
                  )}
                >
                  <Icon className={cn("h-5 w-5 transition-transform", active && "scale-110")} />
                </span>
                <span className={cn("text-[10px] font-medium", active ? "text-foreground" : "text-muted-foreground")}>
                  {t.label}
                </span>
              </NavLink>
            </li>
          );
        })}
      </ul>
    </nav>
  );
};
