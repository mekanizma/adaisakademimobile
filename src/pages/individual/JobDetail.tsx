import { useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { ArrowLeft, Bookmark, Building2, Calendar, Check, MapPin, Share2, Users } from "lucide-react";
import { jobs } from "@/data/mockJobs";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { toast } from "sonner";

const JobDetail = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const [saved, setSaved] = useState(false);
  const [tab, setTab] = useState<"about" | "company">("about");
  const job = jobs.find((j) => j.id === id);

  if (!job) {
    return (
      <div className="p-8 text-center">
        <p className="font-semibold">İlan bulunamadı</p>
        <Link to="/home" className="text-accent text-sm mt-2 inline-block">Ana sayfaya dön</Link>
      </div>
    );
  }

  return (
    <div className="flex flex-col h-full min-h-screen md:min-h-0 md:h-[900px]">
      <main className="flex-1 overflow-y-auto pb-32">
        {/* Header */}
        <header className="sticky top-0 z-30 bg-background/90 backdrop-blur-xl">
          <div className="flex items-center justify-between px-5 pt-6 pb-3">
            <button onClick={() => navigate(-1)} className="h-10 w-10 rounded-xl border border-border grid place-items-center">
              <ArrowLeft className="h-4 w-4" />
            </button>
            <div className="flex gap-2">
              <button className="h-10 w-10 rounded-xl border border-border grid place-items-center">
                <Share2 className="h-4 w-4" />
              </button>
              <button
                onClick={() => setSaved((s) => !s)}
                className={cn("h-10 w-10 rounded-xl border grid place-items-center transition-all",
                  saved ? "bg-primary text-primary-foreground border-primary" : "border-border")}
              >
                <Bookmark className={cn("h-4 w-4", saved && "fill-current")} />
              </button>
            </div>
          </div>
        </header>

        {/* Hero */}
        <section className="px-5 pt-2 text-center">
          <div className={cn("mx-auto h-20 w-20 rounded-3xl grid place-items-center text-2xl font-bold shadow-soft", job.logoBg)}>
            {job.logo}
          </div>
          <h1 className="mt-4 text-xl font-bold">{job.title}</h1>
          <p className="text-sm text-muted-foreground mt-0.5">{job.company} • {job.location}</p>

          <div className="mt-5 grid grid-cols-3 gap-2">
            {[
              { icon: Building2, label: job.type },
              { icon: Users, label: `${job.applicants} başvuru` },
              { icon: Calendar, label: job.postedAt },
            ].map((s, i) => (
              <div key={i} className="rounded-2xl bg-secondary p-3">
                <s.icon className="h-4 w-4 mx-auto text-muted-foreground" />
                <p className="mt-1.5 text-[11px] font-semibold leading-tight">{s.label}</p>
              </div>
            ))}
          </div>
        </section>

        {/* Tabs */}
        <div className="px-5 mt-6">
          <div className="flex gap-1 rounded-2xl bg-secondary p-1">
            {(["about", "company"] as const).map((t) => (
              <button
                key={t}
                onClick={() => setTab(t)}
                className={cn(
                  "flex-1 h-10 rounded-xl text-sm font-medium transition-all",
                  tab === t ? "bg-card text-foreground shadow-sm" : "text-muted-foreground"
                )}
              >
                {t === "about" ? "İlan" : "Şirket"}
              </button>
            ))}
          </div>
        </div>

        {/* Content */}
        {tab === "about" ? (
          <div className="px-5 mt-5 space-y-6">
            <div>
              <h3 className="font-semibold mb-2">Açıklama</h3>
              <p className="text-sm text-muted-foreground leading-relaxed">{job.description}</p>
            </div>
            <div>
              <h3 className="font-semibold mb-2">Sorumluluklar</h3>
              <ul className="space-y-2">
                {job.responsibilities.map((r) => (
                  <li key={r} className="flex gap-2 text-sm text-muted-foreground">
                    <Check className="h-4 w-4 text-success shrink-0 mt-0.5" /> {r}
                  </li>
                ))}
              </ul>
            </div>
            <div>
              <h3 className="font-semibold mb-2">Aranan Nitelikler</h3>
              <ul className="space-y-2">
                {job.requirements.map((r) => (
                  <li key={r} className="flex gap-2 text-sm text-muted-foreground">
                    <Check className="h-4 w-4 text-success shrink-0 mt-0.5" /> {r}
                  </li>
                ))}
              </ul>
            </div>
            <div>
              <h3 className="font-semibold mb-2">Yetenekler</h3>
              <div className="flex flex-wrap gap-2">
                {job.tags.map((t) => (
                  <span key={t} className="rounded-full bg-accent/10 px-3 py-1.5 text-xs font-medium text-accent">{t}</span>
                ))}
              </div>
            </div>
          </div>
        ) : (
          <div className="px-5 mt-5 space-y-4">
            <div className="rounded-2xl border border-border bg-card p-4">
              <div className="flex items-center gap-3">
                <div className={cn("h-12 w-12 rounded-xl grid place-items-center font-bold", job.logoBg)}>{job.logo}</div>
                <div>
                  <h3 className="font-semibold">{job.company}</h3>
                  <p className="text-xs text-muted-foreground flex items-center gap-1">
                    <MapPin className="h-3 w-3" /> {job.location}
                  </p>
                </div>
              </div>
              <p className="text-sm text-muted-foreground mt-3 leading-relaxed">
                {job.company}, alanında lider, kullanıcı odaklı ürünler geliştiren global bir teknoloji şirketidir.
              </p>
            </div>
          </div>
        )}
      </main>

      {/* Sticky CTA */}
      <div className="absolute bottom-0 left-0 right-0 border-t border-border bg-card/95 backdrop-blur-xl p-4 pb-[max(1rem,env(safe-area-inset-bottom))]">
        <div className="flex items-center gap-3">
          <div>
            <p className="text-[11px] text-muted-foreground">Maaş Aralığı</p>
            <p className="text-sm font-bold text-foreground">{job.salary}</p>
          </div>
          <Button
            variant="hero"
            className="flex-1 h-12"
            onClick={() => toast.success("Başvurun alındı! 🎉")}
          >
            Hemen Başvur
          </Button>
        </div>
      </div>
    </div>
  );
};

export default JobDetail;
