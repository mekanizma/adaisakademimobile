import { ArrowUpRight, Bell, Eye, MessageSquare, Plus, TrendingUp, Users } from "lucide-react";
import { Link } from "react-router-dom";
import { candidates, postings, weeklyStats, postingStatusMeta } from "@/data/mockCorporate";
import { cn } from "@/lib/utils";

const Dashboard = () => {
  const totalApplicants = postings.reduce((s, p) => s + p.applicants, 0);
  const totalViews = postings.reduce((s, p) => s + p.views, 0);
  const activePostings = postings.filter((p) => p.status === "active").length;
  const max = Math.max(...weeklyStats.map((s) => s.value));
  const recentCandidates = candidates.slice(0, 4);

  return (
    <div className="pb-6">
      {/* Header */}
      <header className="bg-gradient-primary text-primary-foreground px-5 pt-6 pb-20 rounded-b-[2.5rem]">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="h-11 w-11 rounded-2xl bg-white/15 backdrop-blur grid place-items-center font-bold">
              N
            </div>
            <div>
              <p className="text-xs opacity-70">Kurumsal Panel</p>
              <h2 className="text-base font-semibold leading-tight">Notion HR</h2>
            </div>
          </div>
          <div className="flex gap-2">
            <button className="relative h-11 w-11 rounded-2xl bg-white/10 backdrop-blur grid place-items-center">
              <MessageSquare className="h-5 w-5" />
              <span className="absolute top-2.5 right-2.5 h-2 w-2 rounded-full bg-accent ring-2 ring-primary" />
            </button>
            <button className="relative h-11 w-11 rounded-2xl bg-white/10 backdrop-blur grid place-items-center">
              <Bell className="h-5 w-5" />
              <span className="absolute top-2.5 right-2.5 h-2 w-2 rounded-full bg-warning ring-2 ring-primary" />
            </button>
          </div>
        </div>
        <div className="mt-6">
          <p className="text-sm opacity-75">İyi günler, Burak</p>
          <h1 className="font-display text-2xl font-bold mt-1">Bugün 28 yeni başvuru var 🎯</h1>
        </div>
      </header>

      {/* Stat cards (overlap) */}
      <div className="px-5 -mt-14">
        <div className="grid grid-cols-3 gap-2">
          {[
            { icon: Users, label: "Başvuru", value: totalApplicants, trend: "+18%" },
            { icon: Eye, label: "Görüntülenme", value: totalViews.toLocaleString("tr-TR"), trend: "+24%" },
            { icon: TrendingUp, label: "Aktif İlan", value: activePostings, trend: "+2" },
          ].map((s, i) => (
            <div key={i} className="rounded-2xl bg-card border border-border p-3 shadow-soft">
              <div className="h-8 w-8 rounded-lg bg-accent/10 grid place-items-center">
                <s.icon className="h-4 w-4 text-accent" />
              </div>
              <p className="mt-2 text-lg font-bold leading-tight">{s.value}</p>
              <div className="flex items-center justify-between mt-0.5">
                <p className="text-[10px] text-muted-foreground">{s.label}</p>
                <span className="text-[10px] font-semibold text-success">{s.trend}</span>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Weekly chart */}
      <section className="px-5 mt-6">
        <div className="rounded-3xl border border-border bg-card p-5 shadow-soft">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="font-semibold">Haftalık Başvurular</h3>
              <p className="text-xs text-muted-foreground mt-0.5">Son 7 gün</p>
            </div>
            <button className="text-xs font-medium text-accent inline-flex items-center gap-1">
              Detay <ArrowUpRight className="h-3 w-3" />
            </button>
          </div>
          <div className="mt-5 flex items-end justify-between gap-2 h-32">
            {weeklyStats.map((s, i) => (
              <div key={s.day} className="flex-1 flex flex-col items-center gap-2">
                <div className="w-full flex-1 flex items-end">
                  <div
                    className={cn(
                      "w-full rounded-lg transition-all",
                      i === 3 ? "bg-gradient-accent" : "bg-secondary"
                    )}
                    style={{ height: `${(s.value / max) * 100}%` }}
                  />
                </div>
                <span className="text-[10px] text-muted-foreground">{s.day}</span>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Quick actions */}
      <section className="px-5 mt-6">
        <h3 className="font-semibold mb-3">Hızlı İşlemler</h3>
        <div className="grid grid-cols-2 gap-3">
          <Link to="/corporate/postings/new" className="rounded-2xl bg-gradient-accent text-white p-4 shadow-soft">
            <Plus className="h-5 w-5" />
            <p className="mt-2 font-semibold text-sm">Yeni İlan</p>
            <p className="text-[11px] opacity-80">Pozisyon yayınla</p>
          </Link>
          <Link to="/corporate/candidates" className="rounded-2xl border border-border bg-card p-4">
            <Users className="h-5 w-5 text-primary" />
            <p className="mt-2 font-semibold text-sm">Adayları İncele</p>
            <p className="text-[11px] text-muted-foreground">28 yeni başvuru</p>
          </Link>
        </div>
      </section>

      {/* Recent candidates */}
      <section className="px-5 mt-6">
        <div className="flex items-center justify-between mb-3">
          <h3 className="font-semibold">Son Başvurular</h3>
          <Link to="/corporate/candidates" className="text-xs font-medium text-accent">Tümü</Link>
        </div>
        <div className="space-y-2.5">
          {recentCandidates.map((c) => {
            const posting = postings.find((p) => p.id === c.postingId);
            return (
              <Link
                key={c.id}
                to={`/corporate/candidates/${c.id}`}
                className="flex items-center gap-3 rounded-2xl border border-border bg-card p-3 shadow-sm"
              >
                <div className={cn("h-11 w-11 rounded-xl grid place-items-center font-semibold text-sm", c.bg)}>
                  {c.avatar}
                </div>
                <div className="flex-1 min-w-0">
                  <p className="font-semibold text-sm truncate">{c.name}</p>
                  <p className="text-xs text-muted-foreground truncate">{posting?.title}</p>
                </div>
                <div className="text-right">
                  <div className="inline-flex items-center gap-1 rounded-full bg-accent/10 px-2 py-0.5 text-[10px] font-bold text-accent">
                    %{c.matchScore}
                  </div>
                  <p className="text-[10px] text-muted-foreground mt-0.5">{c.appliedAt} önce</p>
                </div>
              </Link>
            );
          })}
        </div>
      </section>

      {/* Active postings */}
      <section className="px-5 mt-6">
        <div className="flex items-center justify-between mb-3">
          <h3 className="font-semibold">Aktif İlanlar</h3>
          <Link to="/corporate/postings" className="text-xs font-medium text-accent">Tümü</Link>
        </div>
        <div className="space-y-2.5">
          {postings.filter((p) => p.status === "active").map((p) => {
            const meta = postingStatusMeta[p.status];
            return (
              <Link
                key={p.id}
                to={`/corporate/postings/${p.id}`}
                className="block rounded-2xl border border-border bg-card p-4 shadow-sm"
              >
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <h4 className="font-semibold text-sm">{p.title}</h4>
                    <p className="text-xs text-muted-foreground">{p.department} • {p.location}</p>
                  </div>
                  <div className="flex items-center gap-1.5 text-[11px]">
                    <span className={cn("h-2 w-2 rounded-full", meta.dot)} />
                    <span className="font-medium text-foreground">{meta.label}</span>
                  </div>
                </div>
                <div className="mt-3 flex items-center justify-between text-xs">
                  <div className="flex gap-4">
                    <span><b className="text-foreground">{p.applicants}</b> <span className="text-muted-foreground">başvuru</span></span>
                    <span><b className="text-foreground">{p.views}</b> <span className="text-muted-foreground">görüntülenme</span></span>
                  </div>
                  {p.newToday > 0 && (
                    <span className="rounded-full bg-success/15 text-success px-2 py-0.5 text-[10px] font-bold">
                      +{p.newToday} yeni
                    </span>
                  )}
                </div>
              </Link>
            );
          })}
        </div>
      </section>
    </div>
  );
};

export default Dashboard;
