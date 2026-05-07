import { useState } from "react";
import { Link } from "react-router-dom";
import { ChevronRight, MoreVertical, Search } from "lucide-react";
import { postings, postingStatusMeta } from "@/data/mockCorporate";
import { cn } from "@/lib/utils";

const tabs = [
  { id: "all", label: "Tümü" },
  { id: "active", label: "Aktif" },
  { id: "paused", label: "Durdu" },
  { id: "closed", label: "Kapalı" },
] as const;

const Postings = () => {
  const [tab, setTab] = useState<(typeof tabs)[number]["id"]>("all");
  const [q, setQ] = useState("");
  const filtered = postings.filter(
    (p) => (tab === "all" || p.status === tab) && (!q || p.title.toLowerCase().includes(q.toLowerCase()))
  );

  return (
    <div className="pb-24">
      <header className="px-5 pt-6 pb-3">
        <h1 className="text-2xl font-bold">İlanlar</h1>
        <p className="text-sm text-muted-foreground mt-1">Yayınladığın pozisyonları yönet</p>

        <div className="mt-4 flex items-center gap-2 h-11 rounded-2xl border border-border bg-card px-4">
          <Search className="h-4 w-4 text-muted-foreground" />
          <input
            value={q}
            onChange={(e) => setQ(e.target.value)}
            placeholder="İlan ara..."
            className="flex-1 bg-transparent outline-none text-sm placeholder:text-muted-foreground"
          />
        </div>

        <div className="mt-4 flex gap-2 overflow-x-auto scrollbar-none -mx-5 px-5">
          {tabs.map((t) => (
            <button
              key={t.id}
              onClick={() => setTab(t.id)}
              className={cn(
                "shrink-0 h-8 rounded-full px-3.5 text-xs font-medium transition-all",
                tab === t.id ? "bg-primary text-primary-foreground shadow-soft" : "bg-secondary text-secondary-foreground"
              )}
            >
              {t.label}
            </button>
          ))}
        </div>
      </header>

      <div className="px-5 mt-3 space-y-3">
        {filtered.map((p) => {
          const meta = postingStatusMeta[p.status];
          return (
            <Link
              key={p.id}
              to={`/corporate/postings/${p.id}`}
              className="block rounded-2xl border border-border bg-card p-4 shadow-sm hover:shadow-soft transition-all"
            >
              <div className="flex items-start justify-between">
                <div className="flex-1 min-w-0">
                  <div className="flex items-center gap-2">
                    <span className={cn("h-2 w-2 rounded-full", meta.dot)} />
                    <span className="text-[11px] font-semibold text-foreground">{meta.label}</span>
                    <span className="text-[11px] text-muted-foreground">• {p.postedAt}</span>
                  </div>
                  <h3 className="mt-1.5 font-semibold leading-tight">{p.title}</h3>
                  <p className="text-xs text-muted-foreground mt-0.5">{p.department} • {p.location} • {p.type}</p>
                </div>
                <button onClick={(e) => e.preventDefault()} className="h-8 w-8 rounded-lg grid place-items-center text-muted-foreground">
                  <MoreVertical className="h-4 w-4" />
                </button>
              </div>

              <div className="mt-4 grid grid-cols-3 gap-2">
                {[
                  { label: "Başvuru", value: p.applicants },
                  { label: "Görüntülenme", value: p.views },
                  { label: "Bugün", value: `+${p.newToday}` },
                ].map((s) => (
                  <div key={s.label} className="rounded-xl bg-secondary py-2 text-center">
                    <p className="text-sm font-bold text-foreground">{s.value}</p>
                    <p className="text-[10px] text-muted-foreground">{s.label}</p>
                  </div>
                ))}
              </div>

              <div className="mt-3 flex items-center justify-end text-xs font-medium text-accent">
                Adayları gör <ChevronRight className="h-3 w-3" />
              </div>
            </Link>
          );
        })}

        {filtered.length === 0 && (
          <div className="mt-12 text-center">
            <div className="mx-auto h-20 w-20 rounded-3xl bg-muted grid place-items-center text-3xl">📭</div>
            <p className="mt-4 font-semibold">İlan bulunamadı</p>
            <p className="text-sm text-muted-foreground">Filtreyi değiştir veya yeni ilan oluştur</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default Postings;
