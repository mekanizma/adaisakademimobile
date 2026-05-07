import { useNavigate, useParams } from "react-router-dom";
import { ArrowLeft, Edit, Eye, MoreVertical, Share2, Users } from "lucide-react";
import { candidates, candidateStatusMeta, postings, postingStatusMeta } from "@/data/mockCorporate";
import { Button } from "@/components/ui/button";
import MobileShell from "@/components/MobileShell";
import { Link } from "react-router-dom";
import { cn } from "@/lib/utils";

const PostingDetail = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const p = postings.find((x) => x.id === id);

  if (!p) {
    return (
      <MobileShell>
        <div className="p-8 text-center">İlan bulunamadı</div>
      </MobileShell>
    );
  }

  const list = candidates.filter((c) => c.postingId === p.id);
  const meta = postingStatusMeta[p.status];

  return (
    <MobileShell>
      <div className="flex flex-col h-full min-h-screen md:min-h-0 md:h-[900px]">
        <main className="flex-1 overflow-y-auto pb-32">
          <header className="px-5 pt-6 pb-3 flex items-center justify-between">
            <button onClick={() => navigate(-1)} className="h-10 w-10 rounded-xl border border-border grid place-items-center">
              <ArrowLeft className="h-4 w-4" />
            </button>
            <div className="flex gap-2">
              <button className="h-10 w-10 rounded-xl border border-border grid place-items-center">
                <Share2 className="h-4 w-4" />
              </button>
              <button className="h-10 w-10 rounded-xl border border-border grid place-items-center">
                <MoreVertical className="h-4 w-4" />
              </button>
            </div>
          </header>

          <section className="px-5 mt-2">
            <div className="flex items-center gap-2">
              <span className={cn("h-2 w-2 rounded-full", meta.dot)} />
              <span className="text-xs font-semibold">{meta.label}</span>
              <span className="text-xs text-muted-foreground">• {p.postedAt}</span>
            </div>
            <h1 className="mt-2 text-2xl font-bold leading-tight">{p.title}</h1>
            <p className="text-sm text-muted-foreground mt-1">{p.department} • {p.location} • {p.type}</p>
          </section>

          <section className="px-5 mt-5">
            <div className="grid grid-cols-3 gap-2">
              {[
                { icon: Users, label: "Başvuru", value: p.applicants },
                { icon: Eye, label: "Görüntülenme", value: p.views.toLocaleString("tr-TR") },
                { icon: Users, label: "Bugün", value: `+${p.newToday}` },
              ].map((s, i) => (
                <div key={i} className="rounded-2xl border border-border bg-card p-3">
                  <s.icon className="h-4 w-4 text-accent" />
                  <p className="mt-2 text-lg font-bold leading-tight">{s.value}</p>
                  <p className="text-[10px] text-muted-foreground">{s.label}</p>
                </div>
              ))}
            </div>
          </section>

          <section className="px-5 mt-6">
            <div className="flex items-center justify-between mb-3">
              <h3 className="font-semibold">Adaylar ({list.length})</h3>
              <Link to="/corporate/candidates" className="text-xs font-medium text-accent">Tümü</Link>
            </div>
            <div className="space-y-2.5">
              {list.map((c) => {
                const cm = candidateStatusMeta[c.status];
                return (
                  <Link
                    key={c.id}
                    to={`/corporate/candidates/${c.id}`}
                    className="flex items-center gap-3 rounded-2xl border border-border bg-card p-3"
                  >
                    <div className={cn("h-11 w-11 rounded-xl grid place-items-center font-bold text-sm", c.bg)}>{c.avatar}</div>
                    <div className="flex-1 min-w-0">
                      <p className="font-semibold text-sm truncate">{c.name}</p>
                      <span className={cn("inline-block mt-0.5 rounded-full px-2 py-0.5 text-[10px] font-semibold", cm.color)}>
                        {cm.label}
                      </span>
                    </div>
                    <div className="text-right">
                      <div className="rounded-full bg-accent/10 px-2 py-0.5 text-[10px] font-bold text-accent">%{c.matchScore}</div>
                    </div>
                  </Link>
                );
              })}
              {list.length === 0 && <p className="text-center text-sm text-muted-foreground py-6">Henüz aday yok</p>}
            </div>
          </section>
        </main>

        <div className="absolute bottom-0 left-0 right-0 border-t border-border bg-card/95 backdrop-blur-xl p-4 pb-[max(1rem,env(safe-area-inset-bottom))]">
          <div className="flex gap-2">
            <Button variant="outline" size="lg" className="flex-1"><Edit className="h-4 w-4" /> Düzenle</Button>
            <Button variant="hero" size="lg" className="flex-1">İlanı Yönet</Button>
          </div>
        </div>
      </div>
    </MobileShell>
  );
};

export default PostingDetail;
