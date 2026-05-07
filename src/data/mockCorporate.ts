export type Posting = {
  id: string;
  title: string;
  department: string;
  location: string;
  type: string;
  status: "active" | "paused" | "closed";
  applicants: number;
  views: number;
  newToday: number;
  postedAt: string;
};

export const postings: Posting[] = [
  { id: "p1", title: "Senior Product Designer", department: "Design", location: "İstanbul", type: "Tam Zamanlı", status: "active", applicants: 124, views: 2840, newToday: 12, postedAt: "3 gün önce" },
  { id: "p2", title: "Frontend Engineer (React)", department: "Engineering", location: "Uzaktan", type: "Tam Zamanlı", status: "active", applicants: 312, views: 5120, newToday: 28, postedAt: "1 hafta önce" },
  { id: "p3", title: "Performance Marketing Lead", department: "Marketing", location: "İstanbul", type: "Tam Zamanlı", status: "paused", applicants: 56, views: 980, newToday: 0, postedAt: "2 hafta önce" },
  { id: "p4", title: "Mobil Geliştirici", department: "Engineering", location: "Ankara", type: "Tam Zamanlı", status: "closed", applicants: 87, views: 1420, newToday: 0, postedAt: "1 ay önce" },
];

export type Candidate = {
  id: string;
  name: string;
  title: string;
  avatar: string;
  bg: string;
  postingId: string;
  matchScore: number;
  status: "new" | "shortlist" | "interview" | "rejected" | "offer";
  appliedAt: string;
  location: string;
};

export const candidates: Candidate[] = [
  { id: "c1", name: "Elif Demir", title: "Senior Product Designer", avatar: "ED", bg: "bg-rose-500 text-white", postingId: "p1", matchScore: 96, status: "interview", appliedAt: "2s", location: "İstanbul" },
  { id: "c2", name: "Mert Aksoy", title: "Product Designer", avatar: "MA", bg: "bg-indigo-600 text-white", postingId: "p1", matchScore: 89, status: "shortlist", appliedAt: "5s", location: "Remote" },
  { id: "c3", name: "Zeynep Kaya", title: "Senior FE Engineer", avatar: "ZK", bg: "bg-emerald-600 text-white", postingId: "p2", matchScore: 94, status: "new", appliedAt: "1g", location: "İzmir" },
  { id: "c4", name: "Burak Çetin", title: "Frontend Developer", avatar: "BÇ", bg: "bg-amber-500 text-white", postingId: "p2", matchScore: 78, status: "new", appliedAt: "1g", location: "Ankara" },
  { id: "c5", name: "Ayşe Şahin", title: "UX Researcher", avatar: "AŞ", bg: "bg-violet-600 text-white", postingId: "p1", matchScore: 71, status: "rejected", appliedAt: "3g", location: "İstanbul" },
  { id: "c6", name: "Can Yıldız", title: "Growth Marketer", avatar: "CY", bg: "bg-sky-600 text-white", postingId: "p3", matchScore: 85, status: "offer", appliedAt: "1h", location: "İstanbul" },
];

export const candidateStatusMeta: Record<Candidate["status"], { label: string; color: string }> = {
  new: { label: "Yeni", color: "bg-sky-100 text-sky-700 dark:bg-sky-500/15 dark:text-sky-400" },
  shortlist: { label: "Kısa Liste", color: "bg-violet-100 text-violet-700 dark:bg-violet-500/15 dark:text-violet-400" },
  interview: { label: "Mülakat", color: "bg-amber-100 text-amber-700 dark:bg-amber-500/15 dark:text-amber-400" },
  offer: { label: "Teklif", color: "bg-emerald-100 text-emerald-700 dark:bg-emerald-500/15 dark:text-emerald-400" },
  rejected: { label: "Red", color: "bg-rose-100 text-rose-700 dark:bg-rose-500/15 dark:text-rose-400" },
};

export const postingStatusMeta: Record<Posting["status"], { label: string; dot: string }> = {
  active: { label: "Aktif", dot: "bg-success" },
  paused: { label: "Durduruldu", dot: "bg-warning" },
  closed: { label: "Kapalı", dot: "bg-muted-foreground" },
};

export const weeklyStats = [
  { day: "Pzt", value: 12 },
  { day: "Sal", value: 19 },
  { day: "Çar", value: 14 },
  { day: "Per", value: 28 },
  { day: "Cum", value: 22 },
  { day: "Cmt", value: 8 },
  { day: "Paz", value: 5 },
];
