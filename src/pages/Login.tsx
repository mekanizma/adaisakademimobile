import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { ArrowLeft, Briefcase, Eye, EyeOff, User } from "lucide-react";
import { toast } from "sonner";

type Role = "individual" | "corporate";

const FloatingInput = ({
  id,
  label,
  type = "text",
  value,
  onChange,
  rightSlot,
}: {
  id: string;
  label: string;
  type?: string;
  value: string;
  onChange: (v: string) => void;
  rightSlot?: React.ReactNode;
}) => (
  <div className="relative">
    <input
      id={id}
      type={type}
      placeholder=" "
      value={value}
      onChange={(e) => onChange(e.target.value)}
      className="floating-input peer w-full h-14 rounded-2xl border border-input bg-card px-4 pt-2 text-base text-foreground placeholder-transparent outline-none transition-all focus:border-primary focus:ring-4 focus:ring-accent/10"
    />
    <label htmlFor={id} className="floating-label peer-focus:-top-2 peer-focus:left-3 peer-focus:text-xs peer-focus:bg-card peer-focus:px-1.5 peer-focus:text-primary">
      {label}
    </label>
    {rightSlot && <div className="absolute right-3 top-1/2 -translate-y-1/2">{rightSlot}</div>}
  </div>
);

const Login = () => {
  const navigate = useNavigate();
  const [role, setRole] = useState<Role>("individual");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPwd, setShowPwd] = useState(false);
  const [loading, setLoading] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!email || !password) {
      toast.error("Lütfen tüm alanları doldur.");
      return;
    }
    setLoading(true);
    setTimeout(() => {
      setLoading(false);
      toast.success(`${role === "individual" ? "Bireysel" : "Kurumsal"} giriş başarılı (demo)`);
      navigate(role === "individual" ? "/home" : "/corporate");
    }, 900);
  };

  return (
    <div className="flex flex-col h-full min-h-screen md:min-h-0 flex-1 bg-background overflow-y-auto">
      {/* Header */}
      <header className="flex items-center gap-3 px-6 pt-6 pb-2">
        <button
          onClick={() => navigate(-1)}
          aria-label="Geri"
          className="h-10 w-10 rounded-full bg-secondary flex items-center justify-center hover:bg-muted transition-colors"
        >
          <ArrowLeft className="h-5 w-5" />
        </button>
        <span className="font-display text-lg font-bold text-primary">WorkLink</span>
      </header>

      <div className="px-6 pt-6 pb-8 flex-1 flex flex-col">
        <div className="animate-fade-in">
          <h1 className="font-display text-3xl font-bold text-foreground leading-tight">
            Tekrar hoş geldin
          </h1>
          <p className="text-muted-foreground mt-2">
            Devam etmek için hesabına giriş yap.
          </p>
        </div>

        {/* Role toggle */}
        <div className="mt-6 grid grid-cols-2 gap-2 p-1.5 rounded-2xl bg-secondary border border-border">
          {(["individual", "corporate"] as Role[]).map((r) => {
            const active = role === r;
            const Icon = r === "individual" ? User : Briefcase;
            return (
              <button
                key={r}
                onClick={() => setRole(r)}
                className={`relative flex items-center justify-center gap-2 h-11 rounded-xl text-sm font-semibold transition-all duration-300 ${
                  active
                    ? "bg-card text-primary shadow-soft"
                    : "text-muted-foreground hover:text-foreground"
                }`}
              >
                <Icon className="h-4 w-4" />
                {r === "individual" ? "Bireysel" : "Kurumsal"}
              </button>
            );
          })}
        </div>

        {/* Form */}
        <form onSubmit={handleSubmit} className="mt-6 space-y-4 animate-fade-in">
          <FloatingInput
            id="email"
            label={role === "corporate" ? "Kurumsal e-posta" : "E-posta"}
            type="email"
            value={email}
            onChange={setEmail}
          />
          <FloatingInput
            id="password"
            label="Şifre"
            type={showPwd ? "text" : "password"}
            value={password}
            onChange={setPassword}
            rightSlot={
              <button
                type="button"
                onClick={() => setShowPwd((s) => !s)}
                aria-label="Şifreyi göster/gizle"
                className="h-9 w-9 rounded-lg flex items-center justify-center text-muted-foreground hover:text-foreground hover:bg-secondary transition-colors"
              >
                {showPwd ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
              </button>
            }
          />

          <div className="flex items-center justify-between text-sm">
            <label className="flex items-center gap-2 text-muted-foreground cursor-pointer">
              <input type="checkbox" className="h-4 w-4 rounded border-border accent-accent" />
              Beni hatırla
            </label>
            <button type="button" className="font-medium text-accent hover:underline">
              Şifremi unuttum
            </button>
          </div>

          <Button type="submit" variant="hero" size="lg" className="w-full" disabled={loading}>
            {loading ? "Giriş yapılıyor…" : "Giriş Yap"}
          </Button>
        </form>

        {/* Divider */}
        <div className="my-6 flex items-center gap-3">
          <div className="h-px flex-1 bg-border" />
          <span className="text-xs uppercase tracking-widest text-muted-foreground">veya</span>
          <div className="h-px flex-1 bg-border" />
        </div>

        {/* Social */}
        <div className="grid grid-cols-2 gap-3">
          <Button variant="outline" size="lg" className="font-medium">
            <svg className="h-5 w-5" viewBox="0 0 24 24">
              <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z"/>
              <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"/>
              <path fill="#FBBC05" d="M5.84 14.1c-.22-.66-.35-1.36-.35-2.1s.13-1.44.35-2.1V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l3.66-2.83z"/>
              <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.83C6.71 7.31 9.14 5.38 12 5.38z"/>
            </svg>
            Google
          </Button>
          <Button variant="outline" size="lg" className="font-medium">
            <svg className="h-5 w-5" viewBox="0 0 24 24" fill="currentColor">
              <path d="M17.05 20.28c-.98.95-2.05.8-3.08.35-1.09-.46-2.09-.48-3.24 0-1.44.62-2.2.44-3.06-.35C2.79 15.25 3.51 7.59 9.05 7.31c1.35.07 2.29.74 3.08.8 1.18-.24 2.31-.93 3.57-.84 1.51.12 2.65.72 3.4 1.8-3.12 1.87-2.38 5.98.48 7.13-.57 1.5-1.31 2.99-2.54 4.09l.01-.01zM12 7.25c-.15-2.23 1.66-4.07 3.74-4.25.29 2.58-2.34 4.5-3.74 4.25z"/>
            </svg>
            Apple
          </Button>
        </div>

        <p className="text-center text-sm text-muted-foreground mt-8">
          Hesabın yok mu?{" "}
          <Link to="/login" className="font-semibold text-primary hover:underline">
            Hemen kaydol
          </Link>
        </p>
      </div>
    </div>
  );
};

export default Login;
