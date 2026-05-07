import { useState } from "react";
import { applications, jobs, statusMeta } from "@/data/mockJobs";
import { Link } from "react-router-dom";
import { cn } from "@/lib/utils";

const tabs = [
  { id: "active", label: "Aktif" },
  { id: "saved", label: "Kayıtlı" },
  { id: "archived", label: "Arşiv" },
] as const;

const Applications = () => {
  const [tab, setTab] = useState<(typeof tabs)[number]["id"]>("active");

  return (
    <div className="pb-6">
      <header className="px-5 pt-6 pb-3">
        <h1 className="text-2xl font-bold">Başvurularım</h1>
        <p className="text-sm text-muted-foreground mt-1">Süreçlerini takip et ve güncel kal</p>
      </header>

      <div className="px-5">
        <div className="flex gap-1 rounded-2xl bg-secondary p-1">
          {tabs.map((t) => (
            <button
              key={t.id}
              onClick={() => setTab(t.id)}
              className={cn(
                "flex-1 h-10 rounded-xl text-sm font-medium transition-all",
                tab === t.id ? "bg-card text-foreground shadow-sm" : "text-muted-foreground"
              )}
            >
              {t.label}
            </button>
          ))}
        </div>
      </div>

      <div className="px-5 mt-5 space-y-3">
        {tab === "active" && applications.map((a) => {
          const job = jobs.find((j) => j.id === a.jobId);
          if (!job) return null;
          const meta = statusMeta[a.status];
          return (
            <Link
              key={a.id}
              to={`/job/${job.id}`}
              className="block rounded-2xl border border-border bg-card p-4 shadow-sm hover:shadow-soft transition-all"
            >
              <div className="flex items-start gap-3">
                <div className={cn("h-12 w-12 rounded-xl grid place-items-center font-bold", job.logoBg)}>{job.logo}</div>
                <div className="flex-1 min-w-0">
                  <h3 className="font-semibold truncate">{job.title}</h3>
                  <p className="text-sm text-muted-foreground">{job.company} • {job.location}</p>
                  <div className="mt-3 flex items-center justify-between">
                    <span className={cn("rounded-full px-2.5 py-1 text-[11px] font-semibold", meta.color)}>
                      {meta.label}
                    </span>
                    <span className="text-xs text-muted-foreground">{a.appliedAt}</span>
                  </div>
                </div>
              </div>
            </Link>
          );
        })}

        {tab !== "active" && (
          <div className="mt-12 text-center">
            <div className="mx-auto h-20 w-20 rounded-3xl bg-muted grid place-items-center text-3xl">
              {tab === "saved" ? "🔖" : "📦"}
            </div>
            <p className="mt-4 font-semibold">{tab === "saved" ? "Kayıtlı ilan yok" : "Arşiv boş"}</p>
            <p className="text-sm text-muted-foreground">Beğendiğin ilanları kaydederek burada gör</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default Applications;
