import { useMemo, useState } from "react";
import { ArrowLeft, Search as SearchIcon, SlidersHorizontal, X } from "lucide-react";
import { Link } from "react-router-dom";
import { jobs } from "@/data/mockJobs";
import { JobCard } from "@/components/JobCard";

const filters = ["Hepsi", "Uzaktan", "Tam Zamanlı", "Yarı Zamanlı", "Stajyer"];

const Search = () => {
  const [q, setQ] = useState("");
  const [active, setActive] = useState("Hepsi");

  const results = useMemo(() => {
    return jobs.filter((j) => {
      const matchQ = !q || (j.title + j.company + j.tags.join(" ")).toLowerCase().includes(q.toLowerCase());
      const matchF = active === "Hepsi" || j.type === active;
      return matchQ && matchF;
    });
  }, [q, active]);

  return (
    <div className="pb-6">
      <header className="sticky top-0 z-30 bg-background/90 backdrop-blur-xl px-5 pt-6 pb-4 border-b border-border/60">
        <div className="flex items-center gap-3">
          <Link to="/home" className="h-10 w-10 rounded-xl border border-border grid place-items-center">
            <ArrowLeft className="h-4 w-4" />
          </Link>
          <div className="flex-1 flex items-center gap-2 h-12 rounded-2xl border border-border bg-card px-4">
            <SearchIcon className="h-5 w-5 text-muted-foreground" />
            <input
              autoFocus
              value={q}
              onChange={(e) => setQ(e.target.value)}
              placeholder="Pozisyon, şirket, yetenek..."
              className="flex-1 bg-transparent outline-none text-sm placeholder:text-muted-foreground"
            />
            {q && (
              <button onClick={() => setQ("")} className="h-6 w-6 rounded-full bg-muted grid place-items-center">
                <X className="h-3 w-3" />
              </button>
            )}
          </div>
          <button className="h-10 w-10 rounded-xl bg-primary text-primary-foreground grid place-items-center shadow-soft">
            <SlidersHorizontal className="h-4 w-4" />
          </button>
        </div>

        <div className="mt-4 flex gap-2 overflow-x-auto scrollbar-none -mx-5 px-5">
          {filters.map((f) => (
            <button
              key={f}
              onClick={() => setActive(f)}
              className={`shrink-0 h-8 rounded-full px-3.5 text-xs font-medium transition-all ${
                active === f
                  ? "bg-primary text-primary-foreground shadow-soft"
                  : "bg-secondary text-secondary-foreground"
              }`}
            >
              {f}
            </button>
          ))}
        </div>
      </header>

      <div className="px-5 mt-4">
        <p className="text-xs text-muted-foreground mb-3">
          <span className="font-semibold text-foreground">{results.length}</span> sonuç bulundu
        </p>
        {results.length === 0 ? (
          <div className="mt-12 text-center">
            <div className="mx-auto h-20 w-20 rounded-3xl bg-muted grid place-items-center text-3xl">🔍</div>
            <p className="mt-4 font-semibold">Sonuç bulunamadı</p>
            <p className="text-sm text-muted-foreground">Filtreleri değiştirip tekrar dene</p>
          </div>
        ) : (
          <div className="space-y-3">
            {results.map((j) => (
              <JobCard key={j.id} job={j} />
            ))}
          </div>
        )}
      </div>
    </div>
  );
};

export default Search;
