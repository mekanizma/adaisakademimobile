import { Award, Briefcase, ChevronRight, Download, FileText, LogOut, Settings, Shield } from "lucide-react";
import { Link } from "react-router-dom";

const stats = [
  { label: "Başvuru", value: 24 },
  { label: "Görüntülenme", value: 312 },
  { label: "Kayıtlı", value: 18 },
];

const menu = [
  { icon: FileText, label: "CV'lerim", to: "#" },
  { icon: Award, label: "Yeteneklerim", to: "#" },
  { icon: Briefcase, label: "Deneyim", to: "#" },
  { icon: Shield, label: "Gizlilik", to: "#" },
  { icon: Settings, label: "Ayarlar", to: "#" },
];

const Profile = () => {
  return (
    <div className="pb-6">
      <div className="relative">
        <div className="h-32 bg-gradient-primary" />
        <div className="px-5 -mt-12">
          <div className="rounded-3xl border border-border bg-card p-5 shadow-soft">
            <div className="flex items-end justify-between -mt-12">
              <div className="h-20 w-20 rounded-2xl bg-gradient-accent grid place-items-center text-white text-2xl font-bold ring-4 ring-card shadow-elegant">
                A
              </div>
              <button className="rounded-full border border-border px-3 py-1.5 text-xs font-medium">
                Profili Düzenle
              </button>
            </div>
            <div className="mt-3">
              <h2 className="text-xl font-bold">Ahmet Yılmaz</h2>
              <p className="text-sm text-muted-foreground">Senior Product Designer</p>
              <p className="text-xs text-muted-foreground mt-0.5">İstanbul, Türkiye</p>
            </div>

            <div className="mt-5 grid grid-cols-3 gap-2">
              {stats.map((s) => (
                <div key={s.label} className="rounded-2xl bg-secondary p-3 text-center">
                  <p className="text-lg font-bold text-foreground">{s.value}</p>
                  <p className="text-[11px] text-muted-foreground">{s.label}</p>
                </div>
              ))}
            </div>

            <button className="mt-4 w-full h-11 rounded-xl bg-accent/10 text-accent font-medium text-sm inline-flex items-center justify-center gap-2">
              <Download className="h-4 w-4" /> CV İndir (PDF)
            </button>
          </div>
        </div>
      </div>

      <div className="px-5 mt-5">
        <div className="rounded-3xl border border-border bg-card divide-y divide-border overflow-hidden">
          {menu.map((m) => (
            <Link key={m.label} to={m.to} className="flex items-center gap-3 px-4 py-3.5 hover:bg-secondary/40 transition-colors">
              <span className="h-9 w-9 rounded-xl bg-secondary grid place-items-center">
                <m.icon className="h-4 w-4 text-foreground" />
              </span>
              <span className="flex-1 text-sm font-medium">{m.label}</span>
              <ChevronRight className="h-4 w-4 text-muted-foreground" />
            </Link>
          ))}
        </div>

        <Link
          to="/login"
          className="mt-5 flex items-center justify-center gap-2 h-12 rounded-2xl border border-destructive/20 text-destructive text-sm font-semibold"
        >
          <LogOut className="h-4 w-4" /> Çıkış Yap
        </Link>

        <p className="mt-4 text-center text-[11px] text-muted-foreground">WorkLink • v1.0.0</p>
      </div>
    </div>
  );
};

export default Profile;
