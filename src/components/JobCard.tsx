import { Link } from "react-router-dom";
import { Bookmark, MapPin } from "lucide-react";
import { Job } from "@/data/mockJobs";
import { useState } from "react";
import { cn } from "@/lib/utils";

export const JobCard = ({ job, variant = "default" }: { job: Job; variant?: "default" | "featured" }) => {
  const [saved, setSaved] = useState(false);

  if (variant === "featured") {
    return (
      <Link
        to={`/job/${job.id}`}
        className="group relative block min-w-[280px] rounded-3xl bg-gradient-primary p-5 text-primary-foreground shadow-elegant overflow-hidden"
      >
        <div className="absolute -right-8 -top-8 h-32 w-32 rounded-full bg-accent/30 blur-2xl" />
        <div className="relative flex items-center justify-between">
          <div className={cn("h-12 w-12 rounded-2xl grid place-items-center text-lg font-bold", job.logoBg)}>
            {job.logo}
          </div>
          <button
            onClick={(e) => { e.preventDefault(); setSaved((s) => !s); }}
            className="h-9 w-9 grid place-items-center rounded-full bg-white/15 backdrop-blur"
          >
            <Bookmark className={cn("h-4 w-4", saved && "fill-current")} />
          </button>
        </div>
        <div className="relative mt-6">
          <p className="text-xs/relaxed opacity-70">{job.company}</p>
          <h3 className="mt-1 text-lg font-semibold leading-snug line-clamp-2">{job.title}</h3>
        </div>
        <div className="relative mt-6 flex items-center justify-between">
          <span className="text-sm font-semibold">{job.salary}</span>
          <span className="text-xs opacity-80">/ay</span>
        </div>
      </Link>
    );
  }

  return (
    <Link
      to={`/job/${job.id}`}
      className="group block rounded-2xl border border-border bg-card p-4 shadow-sm transition-all hover:shadow-soft hover:-translate-y-0.5"
    >
      <div className="flex items-start gap-3">
        <div className={cn("h-12 w-12 shrink-0 rounded-xl grid place-items-center text-base font-bold", job.logoBg)}>
          {job.logo}
        </div>
        <div className="flex-1 min-w-0">
          <div className="flex items-start justify-between gap-2">
            <div className="min-w-0">
              <h3 className="font-semibold text-foreground truncate">{job.title}</h3>
              <p className="text-sm text-muted-foreground">{job.company}</p>
            </div>
            <button
              onClick={(e) => { e.preventDefault(); setSaved((s) => !s); }}
              className="text-muted-foreground hover:text-primary transition-colors"
            >
              <Bookmark className={cn("h-4 w-4", saved && "fill-current text-primary")} />
            </button>
          </div>
          <div className="mt-2 flex items-center gap-3 text-xs text-muted-foreground">
            <span className="inline-flex items-center gap-1"><MapPin className="h-3 w-3" />{job.location}</span>
            <span>•</span>
            <span>{job.postedAt}</span>
          </div>
          <div className="mt-3 flex items-center justify-between">
            <div className="flex flex-wrap gap-1.5">
              <span className="rounded-full bg-secondary px-2.5 py-1 text-[11px] font-medium text-secondary-foreground">{job.type}</span>
              {job.tags.slice(0, 1).map((t) => (
                <span key={t} className="rounded-full bg-accent/10 px-2.5 py-1 text-[11px] font-medium text-accent">{t}</span>
              ))}
            </div>
            <span className="text-sm font-semibold text-primary">{job.salary.split(" – ")[0]}</span>
          </div>
        </div>
      </div>
    </Link>
  );
};
