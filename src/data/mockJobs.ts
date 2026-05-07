export type Job = {
  id: string;
  title: string;
  company: string;
  logo: string; // emoji or initial
  logoBg: string; // tailwind color class
  location: string;
  type: "Tam Zamanlı" | "Yarı Zamanlı" | "Uzaktan" | "Stajyer" | "Sözleşmeli";
  salary: string;
  tags: string[];
  postedAt: string;
  featured?: boolean;
  description: string;
  responsibilities: string[];
  requirements: string[];
  applicants: number;
};

export const categories = [
  { id: "design", label: "Tasarım", icon: "🎨", count: 1240 },
  { id: "tech", label: "Yazılım", icon: "💻", count: 3210 },
  { id: "marketing", label: "Pazarlama", icon: "📣", count: 890 },
  { id: "finance", label: "Finans", icon: "💼", count: 540 },
  { id: "sales", label: "Satış", icon: "📈", count: 1120 },
  { id: "hr", label: "İK", icon: "🤝", count: 320 },
];

export const jobs: Job[] = [
  {
    id: "1",
    title: "Senior Product Designer",
    company: "Notion",
    logo: "N",
    logoBg: "bg-zinc-900 text-white",
    location: "İstanbul, Türkiye",
    type: "Uzaktan",
    salary: "₺75K – ₺110K",
    tags: ["Figma", "Design Systems", "B2B SaaS"],
    postedAt: "2 saat önce",
    featured: true,
    description:
      "Notion'da kullanıcı deneyimini bir üst seviyeye taşıyacak deneyimli bir Product Designer arıyoruz. Ürün ekipleriyle yakın çalışacak, tasarım sistemini büyüteceksiniz.",
    responsibilities: [
      "Yeni ürün özelliklerini uçtan uca tasarlamak",
      "Tasarım sistemine katkı sağlamak",
      "Kullanıcı araştırmalarını yönlendirmek",
    ],
    requirements: [
      "5+ yıl ürün tasarım deneyimi",
      "Figma'da ileri seviye yetkinlik",
      "B2B SaaS ürünlerinde tecrübe",
    ],
    applicants: 124,
  },
  {
    id: "2",
    title: "Frontend Engineer (React)",
    company: "Stripe",
    logo: "S",
    logoBg: "bg-indigo-600 text-white",
    location: "Remote",
    type: "Tam Zamanlı",
    salary: "$90K – $140K",
    tags: ["React", "TypeScript", "Next.js"],
    postedAt: "5 saat önce",
    featured: true,
    description:
      "Stripe Dashboard takımına performans ve erişilebilirliğe odaklı bir Frontend Engineer arıyoruz.",
    responsibilities: [
      "Dashboard arayüzlerini geliştirmek",
      "Erişilebilirlik standartlarını uygulamak",
      "Performansı sürekli optimize etmek",
    ],
    requirements: [
      "4+ yıl React deneyimi",
      "TypeScript hakimiyeti",
      "İyi seviye İngilizce",
    ],
    applicants: 312,
  },
  {
    id: "3",
    title: "Mobil Uygulama Geliştirici",
    company: "Trendyol",
    logo: "T",
    logoBg: "bg-orange-500 text-white",
    location: "İstanbul, Maslak",
    type: "Tam Zamanlı",
    salary: "₺60K – ₺95K",
    tags: ["Flutter", "Dart", "Firebase"],
    postedAt: "1 gün önce",
    description:
      "Milyonlarca kullanıcının kullandığı mobil uygulamamızda yer alacak mühendisler arıyoruz.",
    responsibilities: ["Yeni özellik geliştirmek", "CI/CD süreçlerine katkı", "Code review"],
    requirements: ["3+ yıl Flutter", "App Store / Play Store yayınlama"],
    applicants: 87,
  },
  {
    id: "4",
    title: "Performance Marketing Lead",
    company: "Getir",
    logo: "G",
    logoBg: "bg-violet-600 text-white",
    location: "İstanbul",
    type: "Tam Zamanlı",
    salary: "₺80K – ₺120K",
    tags: ["Meta Ads", "Google Ads", "Analytics"],
    postedAt: "2 gün önce",
    description: "Performans pazarlama stratejimizi yönetecek bir lider arıyoruz.",
    responsibilities: ["Kampanya stratejisi", "Bütçe yönetimi", "Ekip yönetimi"],
    requirements: ["5+ yıl deneyim", "Veri odaklı yaklaşım"],
    applicants: 56,
  },
  {
    id: "5",
    title: "Data Analyst",
    company: "Hepsiburada",
    logo: "H",
    logoBg: "bg-rose-500 text-white",
    location: "Uzaktan",
    type: "Uzaktan",
    salary: "₺45K – ₺70K",
    tags: ["SQL", "Python", "Tableau"],
    postedAt: "3 gün önce",
    description: "Ürün ekibine içgörü sağlayacak bir analist arıyoruz.",
    responsibilities: ["Dashboard'lar geliştirmek", "A/B testleri analiz etmek"],
    requirements: ["SQL", "Python (pandas)"],
    applicants: 201,
  },
];

export type Application = {
  id: string;
  jobId: string;
  status: "pending" | "reviewed" | "interview" | "rejected" | "offer";
  appliedAt: string;
};

export const applications: Application[] = [
  { id: "a1", jobId: "1", status: "interview", appliedAt: "2 gün önce" },
  { id: "a2", jobId: "2", status: "reviewed", appliedAt: "5 gün önce" },
  { id: "a3", jobId: "4", status: "pending", appliedAt: "1 hafta önce" },
  { id: "a4", jobId: "5", status: "rejected", appliedAt: "2 hafta önce" },
];

export const statusMeta: Record<
  Application["status"],
  { label: string; color: string }
> = {
  pending: { label: "Beklemede", color: "bg-amber-100 text-amber-700 dark:bg-amber-500/15 dark:text-amber-400" },
  reviewed: { label: "İncelendi", color: "bg-sky-100 text-sky-700 dark:bg-sky-500/15 dark:text-sky-400" },
  interview: { label: "Mülakat", color: "bg-violet-100 text-violet-700 dark:bg-violet-500/15 dark:text-violet-400" },
  offer: { label: "Teklif", color: "bg-emerald-100 text-emerald-700 dark:bg-emerald-500/15 dark:text-emerald-400" },
  rejected: { label: "Reddedildi", color: "bg-rose-100 text-rose-700 dark:bg-rose-500/15 dark:text-rose-400" },
};
