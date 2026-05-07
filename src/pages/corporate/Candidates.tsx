import { useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { MapPin, Search, SlidersHorizontal } from "lucide-react";
import { candidates, candidateStatusMeta, postings } from "@/data/mockCorporate";
import { cn } from "@/lib/utils";

const tabs = [
  { id: "all", label: "Tümü" },
  { id: "new", label: "Yeni" },
  { id: "shortlist", label: "Kısa Liste" },
  { id: "interview", label: "Mülakat" },
  { id: "offer", label: "Teklif" },
] as const;

const Candidates = () => {
  const [tab, setTab] = useState<(typeof tabs)[number]["id"]>("all");
  const [q, setQ] = useState("");

  const filtered = useMemo(
    () =>
      candidates.filter(
        (c) =>
          (tab === "all" || c.status === tab) &&
          (!q || (c.name + c.title).toLowerCase().includes(q.toLowerCase()))
      ),
    [tab, q]
  );

  return (
    <div className="pb-24">
      <header className="px-5 pt-6 pb-3">
        <h1 className="text-2xl font-bold">Adaylar</h1>
        <p className="text-sm text-muted-foreground mt-1">{candidates.length} aday • 28 yeni</p>

        <div className="mt-4 flex items-center gap-2">
          <div className="flex-1 flex items-center gap-2 h-11 rounded-2xl border border-border bg-card px-4">
            <Search className="h-4 w-4 text-muted-foreground" />
            <input
              value={q}
              onChange={(e) => setQ(e.target.value)}
              placeholder="Aday ara..."
              className="flex-1 bg-transparent outline-none text-sm placeholder:text-muted-foreground"
            />
          </div>
          <button className="h-11 w-11 rounded-2xl bg-primary text-primary-foreground grid place-items-center shadow-soft">
            <SlidersHorizontal className="h-4 w-4" />
          </button>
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
        {filtered.map((c) => {
          const posting = postings.find((p) => p.id === c.postingId);
          const meta = candidateStatusMeta[c.status];
          return (
            <Link
              key={c.id}
              to={`/corporate/candidates/${c.id}`}
              className="block rounded-2xl border border-border bg-card p-4 shadow-sm hover:shadow-soft transition-all"
            >
              <div className="flex items-start gap-3">
                <div className={cn("h-12 w-12 rounded-xl grid place-items-center font-bold text-sm shrink-0", c.bg)}>
                  {c.avatar}
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-start justify-between gap-2">
                    <div className="min-w-0">
                      <h3 className="font-semibold truncate">{c.name}</h3>
                      <p className="text-xs text-muted-foreground truncate">{c.title}</p>
                    </div>
                    <div className="text-right shrink-0">
                      <div className="inline-flex items-center gap-1 rounded-full bg-gradient-accent px-2 py-0.5 text-[10px] font-bold text-white">
                        %{c.matchScore}
                      </div>
                    </div>
                  </div>
                  <div className="mt-2 flex items-center gap-3 text-[11px] text-muted-foreground">
                    <span className="inline-flex items-center gap-1"><MapPin className="h-3 w-3" />{c.location}</span>
                    <span>•</span>
                    <span className="truncate">{posting?.title}</span>
                  </div>
                  <div className="mt-3 flex items-center justify-between">
                    <span className={cn("rounded-full px-2.5 py-1 text-[11px] font-semibold", meta.color)}>{meta.label}</span>
                    <span className="text-[11px] text-muted-foreground">{c.appliedAt} önce</span>
                  </div>
                </div>
              </div>
            </Link>
          );
        })}

        {filtered.length === 0 && (
          <div className="mt-12 text-center">
            <div className="mx-auto h-20 w-20 rounded-3xl bg-muted grid place-items-center text-3xl">👥</div>
            <p className="mt-4 font-semibold">Aday yok</p>
            <p className="text-sm text-muted-foreground">Bu filtreye uygun aday bulunamadı</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default Candidates;
