import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Route, Routes } from "react-router-dom";
import { Toaster as Sonner } from "@/components/ui/sonner";
import { Toaster } from "@/components/ui/toaster";
import { TooltipProvider } from "@/components/ui/tooltip";
import Index from "./pages/Index.tsx";
import Login from "./pages/Login.tsx";
import MobileShell from "./components/MobileShell.tsx";
import AppLayout from "./layouts/AppLayout.tsx";
import Home from "./pages/individual/Home.tsx";
import Search from "./pages/individual/Search.tsx";
import Applications from "./pages/individual/Applications.tsx";
import Profile from "./pages/individual/Profile.tsx";
import JobDetail from "./pages/individual/JobDetail.tsx";
import CorporateLayout from "./layouts/CorporateLayout.tsx";
import Dashboard from "./pages/corporate/Dashboard.tsx";
import Postings from "./pages/corporate/Postings.tsx";
import Candidates from "./pages/corporate/Candidates.tsx";
import Company from "./pages/corporate/Company.tsx";
import PostingDetail from "./pages/corporate/PostingDetail.tsx";
import CandidateDetail from "./pages/corporate/CandidateDetail.tsx";
import NewPosting from "./pages/corporate/NewPosting.tsx";
import NotFound from "./pages/NotFound.tsx";

const queryClient = new QueryClient();

const App = () => (
  <QueryClientProvider client={queryClient}>
    <TooltipProvider>
      <Toaster />
      <Sonner />
      <BrowserRouter>
        <Routes>
          <Route path="/" element={<Index />} />
          <Route path="/login" element={<MobileShell><Login /></MobileShell>} />

          {/* Individual */}
          <Route element={<AppLayout />}>
            <Route path="/home" element={<Home />} />
            <Route path="/search" element={<Search />} />
            <Route path="/applications" element={<Applications />} />
            <Route path="/profile" element={<Profile />} />
          </Route>
          <Route path="/job/:id" element={<MobileShell><JobDetail /></MobileShell>} />

          {/* Corporate */}
          <Route element={<CorporateLayout />}>
            <Route path="/corporate" element={<Dashboard />} />
            <Route path="/corporate/postings" element={<Postings />} />
            <Route path="/corporate/candidates" element={<Candidates />} />
            <Route path="/corporate/company" element={<Company />} />
          </Route>
          <Route path="/corporate/postings/new" element={<NewPosting />} />
          <Route path="/corporate/postings/:id" element={<PostingDetail />} />
          <Route path="/corporate/candidates/:id" element={<CandidateDetail />} />

          {/* ADD ALL CUSTOM ROUTES ABOVE THE CATCH-ALL "*" ROUTE */}
          <Route path="*" element={<NotFound />} />
        </Routes>
      </BrowserRouter>
    </TooltipProvider>
  </QueryClientProvider>
);

export default App;
