import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { ArrowLeft, Building2, Calendar, Check, CheckCircle2, Eye, MapPin, Plus, Sparkles, X } from "lucide-react";
import MobileShell from "@/components/MobileShell";
import { Button } from "@/components/ui/button";
import { toast } from "sonner";
import { cn } from "@/lib/utils";

const types = ["Tam Zamanlı", "Yarı Zamanlı", "Uzaktan", "Stajyer", "Sözleşmeli"];
const departments = ["Engineering", "Design", "Marketing", "Sales", "Finance", "HR"];
const seniorityLevels = ["Junior", "Mid", "Senior", "Lead", "Director"];
const suggestedSkills = ["React", "TypeScript", "Figma", "Node.js", "Python", "SQL", "Product Strategy", "UX Research"];

const Field = ({
  label,
  children,
  hint,
}: {
  label: string;
  children: React.ReactNode;
  hint?: string;
}) => (
  <div>
    <div className="flex items-center justify-between mb-1.5">
      <label className="text-xs font-semibold text-foreground">{label}</label>
      {hint && <span className="text-[10px] text-muted-foreground">{hint}</span>}
    </div>
    {children}
  </div>
);

const stepsMeta = [
  { n: 1, label: "Pozisyon" },
  { n: 2, label: "Detaylar" },
  { n: 3, label: "Önizleme" },
];

type View = "form" | "success";

const NewPosting = () => {
  const navigate = useNavigate();
  const [view, setView] = useState<View>("form");
  const [step, setStep] = useState(1);
  const [publishing, setPublishing] = useState(false);

  // Step 1
  const [title, setTitle] = useState("");
  const [department, setDepartment] = useState(departments[0]);
  const [location, setLocation] = useState("");
  const [remote, setRemote] = useState(false);
  const [type, setType] = useState(types[0]);
  const [seniority, setSeniority] = useState("Mid");

  // Step 2
  const [salaryMin, setSalaryMin] = useState("");
  const [salaryMax, setSalaryMax] = useState("");
  const [description, setDescription] = useState("");
  const [skills, setSkills] = useState<string[]>(["React"]);
  const [skillInput, setSkillInput] = useState("");
  const [deadline, setDeadline] = useState("");

  const toggleSkill = (s: string) =>
    setSkills((prev) => (prev.includes(s) ? prev.filter((x) => x !== s) : [...prev, s]));

  const addCustomSkill = () => {
    const v = skillInput.trim();
    if (!v || skills.includes(v)) return setSkillInput("");
    setSkills((p) => [...p, v]);
    setSkillInput("");
  };

  const validateStep = (s: number) => {
    if (s === 1) {
      if (!title.trim()) return "İlan başlığı zorunlu";
      if (!location.trim() && !remote) return "Konum gir veya uzaktan çalışmayı işaretle";
    }
    if (s === 2) {
      if (!description.trim() || description.trim().length < 30)
        return "Görev tanımı en az 30 karakter olmalı";
      if (skills.length === 0) return "En az bir yetenek ekle";
    }
    return null;
  };

  const next = () => {
    const err = validateStep(step);
    if (err) return toast.error(err);
    if (step < 3) return setStep(step + 1);
    publish();
  };

  const publish = () => {
    setPublishing(true);
    setTimeout(() => {
      setPublishing(false);
      setView("success");
    }, 1100);
  };

  const salaryLabel =
    salaryMin && salaryMax ? `${salaryMin} – ${salaryMax}` : salaryMin || salaryMax || "";

  // ---------- SUCCESS VIEW ----------
  if (view === "success") {
    return (
      <MobileShell>
        <div className="flex flex-col h-full min-h-screen md:min-h-0 md:h-[900px] bg-gradient-hero">
          <main className="flex-1 overflow-y-auto px-6 pt-12 pb-32">
            <div className="text-center animate-fade-in">
              <div className="relative mx-auto h-28 w-28">
                <div className="absolute inset-0 rounded-full bg-gradient-accent opacity-20 blur-2xl animate-pulse" />
                <div className="relative h-28 w-28 rounded-full bg-gradient-accent grid place-items-center shadow-elegant">
                  <CheckCircle2 className="h-14 w-14 text-white" strokeWidth={2.2} />
                </div>
              </div>
              <h1 className="mt-8 font-display text-2xl font-bold">İlanın Yayında 🎉</h1>
              <p className="mt-2 text-sm text-muted-foreground max-w-xs mx-auto">
                İlanın WorkLink'te yayınlandı. Adaylar dakikalar içinde başvurmaya başlayacak.
              </p>
            </div>

            {/* Posting summary */}
            <div className="mt-8 rounded-3xl border border-border bg-card p-5 shadow-soft animate-fade-in">
              <div className="flex items-center gap-2 text-[11px] text-success font-semibold">
                <span className="h-2 w-2 rounded-full bg-success animate-pulse" /> Aktif
              </div>
              <h3 className="mt-2 text-lg font-bold leading-tight">{title}</h3>
              <p className="text-xs text-muted-foreground mt-0.5">
                {department} • {remote ? "Uzaktan" : location} • {type}
              </p>

              <div className="mt-4 grid grid-cols-3 gap-2">
                {[
                  { icon: Eye, label: "Görüntülenme", v: "0" },
                  { icon: Building2, label: "Başvuru", v: "0" },
                  { icon: Calendar, label: "Süre", v: deadline ? "30g" : "∞" },
                ].map((s, i) => (
                  <div key={i} className="rounded-xl bg-secondary py-2.5 text-center">
                    <s.icon className="h-3.5 w-3.5 mx-auto text-muted-foreground" />
                    <p className="mt-1 text-sm font-bold">{s.v}</p>
                    <p className="text-[10px] text-muted-foreground">{s.label}</p>
                  </div>
                ))}
              </div>
            </div>

            {/* Next steps */}
            <div className="mt-6 space-y-2.5 animate-fade-in">
              <p className="text-xs font-semibold text-muted-foreground uppercase tracking-wide px-1">
                Sıradaki Adımlar
              </p>
              {[
                { icon: Sparkles, title: "İlanı boost et", desc: "%4x daha fazla görüntülenme al" },
                { icon: Building2, title: "Şirket profilini güçlendir", desc: "Adayların güvenini kazan" },
                { icon: Eye, title: "Performansı izle", desc: "Panelden istatistikleri takip et" },
              ].map((s) => (
                <div key={s.title} className="flex items-center gap-3 rounded-2xl border border-border bg-card p-3.5">
                  <div className="h-10 w-10 rounded-xl bg-accent/10 grid place-items-center">
                    <s.icon className="h-4 w-4 text-accent" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-semibold">{s.title}</p>
                    <p className="text-[11px] text-muted-foreground">{s.desc}</p>
                  </div>
                </div>
              ))}
            </div>
          </main>

          <div className="absolute bottom-0 left-0 right-0 border-t border-border bg-card/95 backdrop-blur-xl p-4 pb-[max(1rem,env(safe-area-inset-bottom))]">
            <div className="flex gap-2">
              <Button
                variant="outline"
                size="lg"
                className="flex-1"
                onClick={() => navigate("/corporate")}
              >
                Panele Dön
              </Button>
              <Button
                variant="hero"
                size="lg"
                className="flex-1"
                onClick={() => navigate("/corporate/postings")}
              >
                İlanları Gör
              </Button>
            </div>
          </div>
        </div>
      </MobileShell>
    );
  }

  // ---------- FORM VIEW ----------
  return (
    <MobileShell>
      <div className="flex flex-col h-full min-h-screen md:min-h-0 md:h-[900px]">
        <header className="px-5 pt-6 pb-4 flex items-center gap-3">
          <button
            onClick={() => (step === 1 ? navigate(-1) : setStep(step - 1))}
            className="h-10 w-10 rounded-xl border border-border grid place-items-center"
          >
            <ArrowLeft className="h-4 w-4" />
          </button>
          <div className="flex-1">
            <p className="text-[11px] text-muted-foreground">Adım {step} / 3</p>
            <h1 className="text-base font-semibold">Yeni İlan Oluştur</h1>
          </div>
        </header>

        {/* Step indicator */}
        <div className="px-5">
          <div className="flex items-center gap-2">
            {stepsMeta.map((s, i) => {
              const done = step > s.n;
              const active = step === s.n;
              return (
                <div key={s.n} className="flex-1 flex items-center gap-2">
                  <div className="flex-1">
                    <div
                      className={cn(
                        "h-1.5 rounded-full transition-all",
                        done || active ? "bg-gradient-accent" : "bg-secondary"
                      )}
                    />
                    <p
                      className={cn(
                        "mt-1.5 text-[10px] font-medium transition-colors",
                        active ? "text-foreground" : "text-muted-foreground"
                      )}
                    >
                      {s.label}
                    </p>
                  </div>
                  {i < stepsMeta.length - 1 && (
                    <div
                      className={cn(
                        "h-5 w-5 -mt-4 rounded-full grid place-items-center text-[10px] font-bold",
                        done
                          ? "bg-accent text-accent-foreground"
                          : "bg-secondary text-muted-foreground"
                      )}
                    >
                      {done ? <Check className="h-3 w-3" /> : s.n + 1}
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        </div>

        <main className="flex-1 overflow-y-auto px-5 pt-6 pb-32">
          {/* STEP 1 */}
          {step === 1 && (
            <div className="space-y-5 animate-fade-in">
              <div>
                <h2 className="text-xl font-bold">Pozisyon bilgileri</h2>
                <p className="text-sm text-muted-foreground mt-0.5">
                  Adayların ilk göreceği temel detaylar
                </p>
              </div>

              <Field label="İlan başlığı" hint={`${title.length}/80`}>
                <input
                  value={title}
                  maxLength={80}
                  onChange={(e) => setTitle(e.target.value)}
                  placeholder="ör. Senior Frontend Engineer"
                  className="w-full h-12 rounded-xl border border-input bg-card px-4 text-sm outline-none focus:border-primary focus:ring-4 focus:ring-accent/10 transition-all"
                />
              </Field>

              <Field label="Departman">
                <div className="flex flex-wrap gap-2">
                  {departments.map((d) => (
                    <button
                      key={d}
                      onClick={() => setDepartment(d)}
                      className={cn(
                        "h-9 rounded-full px-3.5 text-xs font-medium border transition-all",
                        department === d
                          ? "bg-primary text-primary-foreground border-primary shadow-soft"
                          : "bg-card border-border text-foreground hover:border-primary/30"
                      )}
                    >
                      {d}
                    </button>
                  ))}
                </div>
              </Field>

              <Field label="Seniorite">
                <div className="grid grid-cols-5 gap-1.5">
                  {seniorityLevels.map((l) => (
                    <button
                      key={l}
                      onClick={() => setSeniority(l)}
                      className={cn(
                        "h-10 rounded-xl text-[11px] font-semibold border transition-all",
                        seniority === l
                          ? "bg-accent text-accent-foreground border-accent"
                          : "bg-card border-border text-muted-foreground"
                      )}
                    >
                      {l}
                    </button>
                  ))}
                </div>
              </Field>

              <Field label="Konum">
                <div className="relative">
                  <MapPin className="absolute left-4 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
                  <input
                    value={location}
                    onChange={(e) => setLocation(e.target.value)}
                    disabled={remote}
                    placeholder="ör. İstanbul, Maslak"
                    className="w-full h-12 rounded-xl border border-input bg-card pl-11 pr-4 text-sm outline-none focus:border-primary focus:ring-4 focus:ring-accent/10 transition-all disabled:opacity-50"
                  />
                </div>
                <label className="mt-2.5 flex items-center justify-between rounded-xl bg-secondary/60 px-3.5 py-2.5 cursor-pointer">
                  <span className="text-xs font-medium">🌍 Tamamen uzaktan</span>
                  <button
                    type="button"
                    onClick={() => setRemote((r) => !r)}
                    className={cn(
                      "relative h-6 w-11 rounded-full transition-colors",
                      remote ? "bg-accent" : "bg-muted"
                    )}
                  >
                    <span
                      className={cn(
                        "absolute top-0.5 h-5 w-5 rounded-full bg-white shadow transition-all",
                        remote ? "left-[22px]" : "left-0.5"
                      )}
                    />
                  </button>
                </label>
              </Field>

              <Field label="Çalışma şekli">
                <div className="flex flex-wrap gap-2">
                  {types.map((t) => (
                    <button
                      key={t}
                      onClick={() => setType(t)}
                      className={cn(
                        "h-9 rounded-full px-3.5 text-xs font-medium border transition-all",
                        type === t
                          ? "bg-primary text-primary-foreground border-primary shadow-soft"
                          : "bg-card border-border text-foreground hover:border-primary/30"
                      )}
                    >
                      {t}
                    </button>
                  ))}
                </div>
              </Field>
            </div>
          )}

          {/* STEP 2 */}
          {step === 2 && (
            <div className="space-y-5 animate-fade-in">
              <div>
                <h2 className="text-xl font-bold">Detaylar</h2>
                <p className="text-sm text-muted-foreground mt-0.5">
                  Maaş, görev tanımı ve aranan yetenekler
                </p>
              </div>

              <Field label="Maaş aralığı (opsiyonel)">
                <div className="grid grid-cols-2 gap-2">
                  <div className="relative">
                    <span className="absolute left-4 top-1/2 -translate-y-1/2 text-sm text-muted-foreground">₺</span>
                    <input
                      value={salaryMin}
                      onChange={(e) => setSalaryMin(e.target.value)}
                      placeholder="Min"
                      className="w-full h-12 rounded-xl border border-input bg-card pl-9 pr-4 text-sm outline-none focus:border-primary focus:ring-4 focus:ring-accent/10 transition-all"
                    />
                  </div>
                  <div className="relative">
                    <span className="absolute left-4 top-1/2 -translate-y-1/2 text-sm text-muted-foreground">₺</span>
                    <input
                      value={salaryMax}
                      onChange={(e) => setSalaryMax(e.target.value)}
                      placeholder="Max"
                      className="w-full h-12 rounded-xl border border-input bg-card pl-9 pr-4 text-sm outline-none focus:border-primary focus:ring-4 focus:ring-accent/10 transition-all"
                    />
                  </div>
                </div>
              </Field>

              <Field label="Görev tanımı" hint={`${description.length} karakter`}>
                <textarea
                  value={description}
                  onChange={(e) => setDescription(e.target.value)}
                  rows={6}
                  placeholder="Pozisyon, sorumluluklar, aranan nitelikler..."
                  className="w-full rounded-xl border border-input bg-card px-4 py-3 text-sm outline-none focus:border-primary focus:ring-4 focus:ring-accent/10 transition-all resize-none"
                />
              </Field>

              <Field label="Aranan yetenekler">
                <div className="flex items-center gap-2">
                  <input
                    value={skillInput}
                    onChange={(e) => setSkillInput(e.target.value)}
                    onKeyDown={(e) => {
                      if (e.key === "Enter") {
                        e.preventDefault();
                        addCustomSkill();
                      }
                    }}
                    placeholder="Yetenek ekle..."
                    className="flex-1 h-11 rounded-xl border border-input bg-card px-4 text-sm outline-none focus:border-primary focus:ring-4 focus:ring-accent/10 transition-all"
                  />
                  <button
                    onClick={addCustomSkill}
                    className="h-11 w-11 rounded-xl bg-primary text-primary-foreground grid place-items-center"
                  >
                    <Plus className="h-4 w-4" />
                  </button>
                </div>

                {skills.length > 0 && (
                  <div className="mt-3 flex flex-wrap gap-2">
                    {skills.map((s) => (
                      <span
                        key={s}
                        className="inline-flex items-center gap-1.5 rounded-full bg-accent/15 text-accent pl-3 pr-1 h-8 text-xs font-semibold"
                      >
                        {s}
                        <button
                          onClick={() => toggleSkill(s)}
                          className="h-5 w-5 rounded-full bg-accent/20 grid place-items-center hover:bg-accent/30"
                        >
                          <X className="h-3 w-3" />
                        </button>
                      </span>
                    ))}
                  </div>
                )}

                <p className="mt-3 text-[11px] text-muted-foreground">Önerilenler</p>
                <div className="mt-1.5 flex flex-wrap gap-1.5">
                  {suggestedSkills
                    .filter((s) => !skills.includes(s))
                    .map((s) => (
                      <button
                        key={s}
                        onClick={() => toggleSkill(s)}
                        className="h-7 rounded-full border border-dashed border-border px-2.5 text-[11px] text-muted-foreground hover:border-accent hover:text-accent transition-colors"
                      >
                        + {s}
                      </button>
                    ))}
                </div>
              </Field>

              <Field label="Son başvuru tarihi (opsiyonel)">
                <input
                  type="date"
                  value={deadline}
                  onChange={(e) => setDeadline(e.target.value)}
                  className="w-full h-12 rounded-xl border border-input bg-card px-4 text-sm outline-none focus:border-primary focus:ring-4 focus:ring-accent/10 transition-all"
                />
              </Field>
            </div>
          )}

          {/* STEP 3 — PREVIEW */}
          {step === 3 && (
            <div className="space-y-4 animate-fade-in">
              <div>
                <h2 className="text-xl font-bold">Önizleme</h2>
                <p className="text-sm text-muted-foreground mt-0.5">
                  Adayların göreceği şekilde son bir kontrol
                </p>
              </div>

              <div className="rounded-3xl border border-border bg-card p-5 shadow-soft">
                <div className="flex items-start justify-between">
                  <div className="h-12 w-12 rounded-xl bg-zinc-900 text-white grid place-items-center font-bold">
                    N
                  </div>
                  <div className="flex items-center gap-1 text-[11px] text-success font-semibold">
                    <span className="h-2 w-2 rounded-full bg-success" /> Hazır
                  </div>
                </div>
                <h3 className="mt-4 text-lg font-bold leading-tight">
                  {title || "İlan başlığı"}
                </h3>
                <p className="text-xs text-muted-foreground mt-0.5">Notion HR</p>

                <div className="mt-3 flex flex-wrap gap-1.5">
                  <span className="rounded-full bg-secondary px-2.5 py-1 text-[11px] font-medium">
                    {seniority}
                  </span>
                  <span className="rounded-full bg-secondary px-2.5 py-1 text-[11px] font-medium">
                    {department}
                  </span>
                  <span className="rounded-full bg-secondary px-2.5 py-1 text-[11px] font-medium">
                    {type}
                  </span>
                </div>

                <div className="mt-4 grid grid-cols-2 gap-2 text-xs">
                  <div className="flex items-center gap-2 text-muted-foreground">
                    <MapPin className="h-3.5 w-3.5" />
                    {remote ? "Uzaktan" : location || "—"}
                  </div>
                  {salaryLabel && (
                    <div className="text-right font-bold text-primary">{salaryLabel}</div>
                  )}
                </div>

                {description && (
                  <p className="mt-4 text-sm text-muted-foreground leading-relaxed line-clamp-5 whitespace-pre-line">
                    {description}
                  </p>
                )}

                {skills.length > 0 && (
                  <div className="mt-4 pt-4 border-t border-border">
                    <p className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide mb-2">
                      Yetenekler
                    </p>
                    <div className="flex flex-wrap gap-1.5">
                      {skills.map((s) => (
                        <span
                          key={s}
                          className="rounded-full bg-accent/10 px-2.5 py-1 text-[11px] font-medium text-accent"
                        >
                          {s}
                        </span>
                      ))}
                    </div>
                  </div>
                )}
              </div>

              <div className="rounded-2xl bg-accent/10 border border-accent/20 p-4 flex gap-3">
                <Sparkles className="h-5 w-5 text-accent shrink-0" />
                <p className="text-xs text-foreground">
                  Yayınladıktan sonra ilan dakikalar içinde adaylar tarafından görülmeye başlar. Dilediğin zaman düzenleyebilir veya durdurabilirsin.
                </p>
              </div>
            </div>
          )}
        </main>

        <div className="absolute bottom-0 left-0 right-0 border-t border-border bg-card/95 backdrop-blur-xl p-4 pb-[max(1rem,env(safe-area-inset-bottom))]">
          <div className="flex gap-2">
            {step > 1 && (
              <Button
                variant="outline"
                size="lg"
                className="flex-1"
                onClick={() => setStep(step - 1)}
              >
                Geri
              </Button>
            )}
            <Button
              variant="hero"
              size="lg"
              className="flex-[2]"
              onClick={next}
              disabled={publishing}
            >
              {publishing ? "Yayınlanıyor…" : step < 3 ? "Devam Et" : "İlanı Yayınla 🚀"}
            </Button>
          </div>
        </div>
      </div>
    </MobileShell>
  );
};

export default NewPosting;
