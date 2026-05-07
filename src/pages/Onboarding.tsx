import { useState, useRef, TouchEvent } from "react";
import { useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { ArrowRight, ChevronRight } from "lucide-react";
import welcomeImg from "@/assets/onboarding-welcome.jpg";
import featuresImg from "@/assets/onboarding-features.jpg";
import startImg from "@/assets/onboarding-start.jpg";

interface Slide {
  image: string;
  eyebrow: string;
  title: string;
  description: string;
}

const slides: Slide[] = [
  {
    image: welcomeImg,
    eyebrow: "Hoş Geldin",
    title: "Yeni Nesil İş Platformu",
    description: "Binlerce ilan, hızlı başvuru ve akıllı eşleşme. Kariyerinin bir sonraki adımı cebinde.",
  },
  {
    image: featuresImg,
    eyebrow: "Özellikler",
    title: "Hepsi Tek Yerde",
    description: "İlan keşfet, tek dokunuşla başvur, vardiyanı yönet ve kazancını anlık takip et.",
  },
  {
    image: startImg,
    eyebrow: "Başla",
    title: "Hazırsan Hadi Başlayalım",
    description: "Bireysel ya da kurumsal — sana uygun deneyimi seç, saniyeler içinde içeride ol.",
  },
];

const Onboarding = () => {
  const navigate = useNavigate();
  const [index, setIndex] = useState(0);
  const touchStartX = useRef<number | null>(null);

  const goNext = () => {
    if (index < slides.length - 1) setIndex(index + 1);
    else navigate("/login");
  };

  const skip = () => navigate("/login");

  const onTouchStart = (e: TouchEvent) => {
    touchStartX.current = e.touches[0].clientX;
  };
  const onTouchEnd = (e: TouchEvent) => {
    if (touchStartX.current === null) return;
    const dx = e.changedTouches[0].clientX - touchStartX.current;
    if (dx < -50 && index < slides.length - 1) setIndex(index + 1);
    if (dx > 50 && index > 0) setIndex(index - 1);
    touchStartX.current = null;
  };

  const slide = slides[index];

  return (
    <div
      className="flex flex-col h-full min-h-screen md:min-h-0 flex-1 bg-gradient-hero"
      onTouchStart={onTouchStart}
      onTouchEnd={onTouchEnd}
    >
      {/* Top bar */}
      <header className="flex items-center justify-between px-6 pt-6 pb-2">
        <span className="font-display text-lg font-bold text-primary">WorkLink</span>
        <button
          onClick={skip}
          className="text-sm font-medium text-muted-foreground hover:text-foreground transition-colors"
        >
          Atla
        </button>
      </header>

      {/* Image */}
      <div className="flex-1 flex items-center justify-center px-8 py-4">
        <div key={index} className="relative w-full max-w-sm aspect-square animate-scale-in">
          <div className="absolute inset-6 rounded-[2.5rem] bg-gradient-accent opacity-20 blur-3xl" />
          <img
            src={slide.image}
            alt={slide.title}
            width={1024}
            height={1024}
            className="relative w-full h-full object-contain animate-float"
          />
        </div>
      </div>

      {/* Content */}
      <div key={`text-${index}`} className="px-8 pb-2 animate-fade-in">
        <span className="inline-block text-xs font-semibold tracking-widest uppercase text-accent mb-3">
          {slide.eyebrow}
        </span>
        <h1 className="font-display text-3xl font-bold text-foreground leading-tight mb-3">
          {slide.title}
        </h1>
        <p className="text-base text-muted-foreground leading-relaxed">
          {slide.description}
        </p>
      </div>

      {/* Dots */}
      <div className="flex items-center justify-center gap-2 py-6">
        {slides.map((_, i) => (
          <button
            key={i}
            onClick={() => setIndex(i)}
            aria-label={`Slayt ${i + 1}`}
            className={`h-2 rounded-full transition-all duration-300 ${
              i === index ? "w-8 bg-primary" : "w-2 bg-border"
            }`}
          />
        ))}
      </div>

      {/* CTA */}
      <div className="px-6 pb-8">
        <Button variant="hero" size="xl" className="w-full" onClick={goNext}>
          {index === slides.length - 1 ? "Hemen Başla" : "Devam Et"}
          {index === slides.length - 1 ? <ArrowRight /> : <ChevronRight />}
        </Button>
      </div>
    </div>
  );
};

export default Onboarding;
