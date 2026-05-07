import { useNavigate, useParams } from "react-router-dom";
import { ArrowLeft, Calendar, Download, Mail, MapPin, MessageSquare, Phone, Star } from "lucide-react";
import { candidates, candidateStatusMeta, postings } from "@/data/mockCorporate";
import { Button } from "@/components/ui/button";
import MobileShell from "@/components/MobileShell";
import { cn } from "@/lib/utils";
import { toast } from "sonner";

const Skill = ({ name, level }: { name: string; level: number }) => (
  <div>
    <div className="flex items-center justify-between mb-1.5">
      <span className="text-sm font-medium">{name}</span>
      <span className="text-xs text-muted-foreground">{level}%</span>
    </div>
    <div className="h-1.5 rounded-full bg-secondary overflow-hidden">
      <div className="h-full bg-gradient-accent rounded-full" style={{ width: `${level}%` }} />
    </div>
  </div>
);

const CandidateDetail = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const c = candidates.find((x) => x.id === id);

  if (!c) {
    return (
      <MobileShell>
        <div className="p-8 text-center">Aday bulunamadı</div>
      </MobileShell>
    );
  }
  const posting = postings.find((p) => p.id === c.postingId);
  const meta = candidateStatusMeta[c.status];

  return (
    <MobileShell>
      <div className="flex flex-col h-full min-h-screen md:min-h-0 md:h-[900px]">
        <main className="flex-1 overflow-y-auto pb-32">
          <header className="bg-gradient-primary text-primary-foreground px-5 pt-6 pb-12 rounded-b-[2.5rem]">
            <button onClick={() => navigate(-1)} className="h-10 w-10 rounded-xl bg-white/15 backdrop-blur grid place-items-center">
              <ArrowLeft className="h-4 w-4" />
            </button>
            <div className="mt-6 text-center">
              <div className={cn("mx-auto h-20 w-20 rounded-3xl grid place-items-center text-2xl font-bold ring-4 ring-white/20", c.bg)}>
                {c.avatar}
              </div>
              <h1 className="mt-4 text-xl font-bold">{c.name}</h1>
              <p className="text-sm opacity-80">{c.title}</p>
              <p className="text-xs opacity-70 mt-1 inline-flex items-center gap-1">
                <MapPin className="h-3 w-3" /> {c.location}
              </p>
            </div>
          </header>

          {/* Match score card */}
          <div className="px-5 -mt-8">
            <div className="rounded-3xl border border-border bg-card p-5 shadow-soft">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-xs text-muted-foreground">Uyum Skoru</p>
                  <p className="text-3xl font-bold mt-1 bg-gradient-accent bg-clip-text text-transparent">%{c.matchScore}</p>
                </div>
                <div className="text-right">
                  <span className={cn("inline-block rounded-full px-3 py-1.5 text-xs font-semibold", meta.color)}>
                    {meta.label}
                  </span>
                  <p className="text-[11px] text-muted-foreground mt-1.5 truncate max-w-[140px]">{posting?.title}</p>
                </div>
              </div>
              <div className="mt-4 grid grid-cols-3 gap-2">
                <button className="h-10 rounded-xl bg-secondary grid place-items-center"><Mail className="h-4 w-4" /></button>
                <button className="h-10 rounded-xl bg-secondary grid place-items-center"><Phone className="h-4 w-4" /></button>
                <button className="h-10 rounded-xl bg-secondary grid place-items-center"><Calendar className="h-4 w-4" /></button>
              </div>
            </div>
          </div>

          <section className="px-5 mt-6">
            <div className="flex items-center justify-between mb-3">
              <h3 className="font-semibold">CV</h3>
              <button className="text-xs font-medium text-accent inline-flex items-center gap-1">
                <Download className="h-3 w-3" /> İndir
              </button>
            </div>
            <p className="text-sm text-muted-foreground leading-relaxed">
              8+ yıllık ürün tasarım deneyimi. Notion, Stripe ve Spotify gibi global SaaS ürünlerinde kullanıcı odaklı arayüzler tasarladı. Tasarım sistemleri, araştırma ve prototipleme konularında uzman.
            </p>
          </section>

          <section className="px-5 mt-6">
            <h3 className="font-semibold mb-3">Yetenek Eşleşmesi</h3>
            <div className="space-y-3">
              <Skill name="Figma" level={95} />
              <Skill name="Design Systems" level={90} />
              <Skill name="User Research" level={82} />
              <Skill name="Prototyping" level={88} />
            </div>
          </section>

          <section className="px-5 mt-6">
            <h3 className="font-semibold mb-3">Deneyim</h3>
            <div className="space-y-3">
              {[
                { role: "Senior Product Designer", company: "Stripe", period: "2021 — Bugün" },
                { role: "Product Designer", company: "Spotify", period: "2018 — 2021" },
                { role: "UI/UX Designer", company: "Trendyol", period: "2015 — 2018" },
              ].map((e) => (
                <div key={e.company} className="rounded-2xl border border-border bg-card p-4">
                  <p className="font-semibold text-sm">{e.role}</p>
                  <p className="text-xs text-muted-foreground">{e.company} • {e.period}</p>
                </div>
              ))}
            </div>
          </section>

          <section className="px-5 mt-6">
            <h3 className="font-semibold mb-3">Notlar</h3>
            <div className="rounded-2xl border border-border bg-card p-4">
              <div className="flex gap-2">
                <Star className="h-4 w-4 text-warning fill-warning shrink-0" />
                <p className="text-sm text-muted-foreground">Portfolyosu çok güçlü, mülakata çağırmaya değer.</p>
              </div>
            </div>
          </section>
        </main>

        <div className="absolute bottom-0 left-0 right-0 border-t border-border bg-card/95 backdrop-blur-xl p-4 pb-[max(1rem,env(safe-area-inset-bottom))]">
          <div className="flex items-center gap-2">
            <Button variant="outline" size="lg" className="flex-1" onClick={() => toast("Reddedildi")}>Reddet</Button>
            <Button variant="hero" size="lg" className="flex-1" onClick={() => toast.success("Mülakata çağrıldı 🎉")}>
              <MessageSquare className="h-4 w-4" /> Mülakat
            </Button>
          </div>
        </div>
      </div>
    </MobileShell>
  );
};

export default CandidateDetail;
