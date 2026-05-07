import { Bell, Filter, Search, Sparkles } from "lucide-react";
import { Link } from "react-router-dom";
import { categories, jobs } from "@/data/mockJobs";
import { JobCard } from "@/components/JobCard";

const Home = () => {
  const featured = jobs.filter((j) => j.featured);
  const recent = jobs;

  return (
    <div className="pb-6">
      {/* Header */}
      <header className="sticky top-0 z-30 bg-background/85 backdrop-blur-xl">
        <div className="flex items-center justify-between px-5 pt-6 pb-4">
          <div className="flex items-center gap-3">
            <div className="h-11 w-11 rounded-2xl bg-gradient-primary grid place-items-center text-primary-foreground font-bold shadow-soft">
              A
            </div>
            <div>
              <p className="text-xs text-muted-foreground">Hoş geldin,</p>
              <h2 className="text-base font-semibold leading-tight">Ahmet Yılmaz 👋</h2>
            </div>
          </div>
          <button className="relative h-11 w-11 rounded-2xl border border-border bg-card grid place-items-center">
            <Bell className="h-5 w-5 text-foreground" />
            <span className="absolute top-2.5 right-2.5 h-2 w-2 rounded-full bg-destructive ring-2 ring-card" />
          </button>
        </div>

        {/* Search */}
        <div className="px-5 pb-3">
          <Link to="/search" className="flex items-center gap-2 h-12 rounded-2xl border border-border bg-card px-4 shadow-sm">
            <Search className="h-5 w-5 text-muted-foreground" />
            <span className="flex-1 text-sm text-muted-foreground">İş, şirket veya yetenek ara...</span>
            <span className="h-7 w-7 rounded-lg bg-accent/15 grid place-items-center">
              <Filter className="h-3.5 w-3.5 text-accent" />
            </span>
          </Link>
        </div>
      </header>

      {/* Promo */}
      <section className="px-5 mt-2">
        <div className="relative overflow-hidden rounded-3xl bg-gradient-accent p-5 text-white shadow-elegant">
          <div className="absolute -right-6 -top-6 h-28 w-28 rounded-full bg-white/15 blur-2xl" />
          <Sparkles className="h-5 w-5 mb-2 opacity-90" />
          <h3 className="text-lg font-semibold leading-snug max-w-[220px]">CV'ni geliştir, %3x daha fazla mülakat al</h3>
          <button className="mt-3 inline-flex h-9 items-center rounded-full bg-white px-4 text-xs font-semibold text-primary">
            CV Doktoru
          </button>
        </div>
      </section>

      {/* Categories */}
      <section className="mt-7">
        <div className="px-5 flex items-center justify-between mb-3">
          <h3 className="text-base font-semibold">Kategoriler</h3>
          <button className="text-xs font-medium text-accent">Tümü</button>
        </div>
        <div className="flex gap-3 overflow-x-auto px-5 pb-2 -mx-1 scrollbar-none">
          {categories.map((c) => (
            <button
              key={c.id}
              className="shrink-0 w-[110px] rounded-2xl border border-border bg-card p-3 text-left hover:border-accent/40 transition-colors"
            >
              <div className="text-2xl">{c.icon}</div>
              <p className="mt-2 text-sm font-semibold">{c.label}</p>
              <p className="text-[11px] text-muted-foreground">{c.count} ilan</p>
            </button>
          ))}
        </div>
      </section>

      {/* Featured */}
      <section className="mt-7">
        <div className="px-5 flex items-center justify-between mb-3">
          <h3 className="text-base font-semibold">Öne Çıkanlar</h3>
          <button className="text-xs font-medium text-accent">Tümü</button>
        </div>
        <div className="flex gap-3 overflow-x-auto px-5 pb-2 scrollbar-none">
          {featured.map((j) => (
            <JobCard key={j.id} job={j} variant="featured" />
          ))}
        </div>
      </section>

      {/* Recent */}
      <section className="mt-7 px-5">
        <div className="flex items-center justify-between mb-3">
          <h3 className="text-base font-semibold">Senin için</h3>
          <button className="text-xs font-medium text-accent">Tümü</button>
        </div>
        <div className="space-y-3">
          {recent.map((j) => (
            <JobCard key={j.id} job={j} />
          ))}
        </div>
      </section>
    </div>
  );
};

export default Home;
