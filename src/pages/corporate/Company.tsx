import { Building2, ChevronRight, CreditCard, Globe, LogOut, Settings, Shield, Users } from "lucide-react";
import { Link } from "react-router-dom";

const stats = [
  { label: "Aktif İlan", value: 12 },
  { label: "Toplam Aday", value: "1.4K" },
  { label: "Çalışan", value: 248 },
];

const menu = [
  { icon: Users, label: "Ekip Üyeleri", desc: "8 üye", to: "#" },
  { icon: CreditCard, label: "Plan & Faturalandırma", desc: "Premium · 24 Ara'da yenilenir", to: "#" },
  { icon: Globe, label: "Şirket Sayfası", desc: "Halka açık profili düzenle", to: "#" },
  { icon: Shield, label: "Güvenlik", desc: "2FA aktif", to: "#" },
  { icon: Settings, label: "Ayarlar", desc: "Bildirim, dil ve daha fazlası", to: "#" },
];

const Company = () => {
  return (
    <div className="pb-6">
      <div className="relative">
        <div className="h-32 bg-gradient-primary" />
        <div className="px-5 -mt-12">
          <div className="rounded-3xl border border-border bg-card p-5 shadow-soft">
            <div className="flex items-end justify-between -mt-12">
              <div className="h-20 w-20 rounded-2xl bg-zinc-900 grid place-items-center text-white text-2xl font-bold ring-4 ring-card shadow-elegant">
                N
              </div>
              <button className="rounded-full border border-border px-3 py-1.5 text-xs font-medium">
                Profili Düzenle
              </button>
            </div>
            <div className="mt-3">
              <h2 className="text-xl font-bold">Notion HR</h2>
              <p className="text-sm text-muted-foreground">Productivity Software · 250-1000 çalışan</p>
              <p className="text-xs text-muted-foreground mt-0.5 inline-flex items-center gap-1">
                <Building2 className="h-3 w-3" /> San Francisco · İstanbul
              </p>
            </div>

            <div className="mt-5 grid grid-cols-3 gap-2">
              {stats.map((s) => (
                <div key={s.label} className="rounded-2xl bg-secondary p-3 text-center">
                  <p className="text-lg font-bold">{s.value}</p>
                  <p className="text-[11px] text-muted-foreground">{s.label}</p>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>

      <div className="px-5 mt-5">
        <div className="rounded-3xl border border-border bg-card divide-y divide-border overflow-hidden">
          {menu.map((m) => (
            <Link key={m.label} to={m.to} className="flex items-center gap-3 px-4 py-3.5 hover:bg-secondary/40 transition-colors">
              <span className="h-10 w-10 rounded-xl bg-secondary grid place-items-center">
                <m.icon className="h-4 w-4 text-foreground" />
              </span>
              <div className="flex-1 min-w-0">
                <p className="text-sm font-medium">{m.label}</p>
                <p className="text-[11px] text-muted-foreground truncate">{m.desc}</p>
              </div>
              <ChevronRight className="h-4 w-4 text-muted-foreground" />
            </Link>
          ))}
        </div>

        <Link
          to="/login"
          className="mt-5 flex items-center justify-center gap-2 h-12 rounded-2xl border border-destructive/20 text-destructive text-sm font-semibold"
        >
          <LogOut className="h-4 w-4" /> Çıkış Yap
        </Link>

        <p className="mt-4 text-center text-[11px] text-muted-foreground">WorkLink Business · v1.0.0</p>
      </div>
    </div>
  );
};

export default Company;
