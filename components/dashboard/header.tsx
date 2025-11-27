"use client";

import { useState } from "react";
import { usePathname, useRouter } from "next/navigation";
import { Menu, ChevronRight, LogOut, User } from "lucide-react";
import { createClient } from "@/utils/supabase/client";
import { MobileSidebar } from "./mobile-sidebar";

interface DashboardHeaderProps {
  userName: string;
  userAvatar?: string | null;
  userRole?: string;
}

export function DashboardHeader({
  userName,
  userAvatar,
  userRole,
}: DashboardHeaderProps) {
  const pathname = usePathname();
  const router = useRouter();
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
  const [isProfileOpen, setIsProfileOpen] = useState(false);

  // Generate breadcrumbs
  const breadcrumbs = pathname
    .split("/")
    .filter(Boolean)
    .map((segment, index, array) => {
      const href = `/${array.slice(0, index + 1).join("/")}`;
      const label = segment.charAt(0).toUpperCase() + segment.slice(1);
      return { label, href };
    });

  const handleLogout = async () => {
    const supabase = createClient();
    await supabase.auth.signOut();
    router.push("/login");
    router.refresh();
  };

  return (
    <>
      <header className="sticky top-0 z-40 flex h-16 items-center gap-4 border-b border-gray-200 bg-white px-4 md:px-6">
        {/* Mobile Menu Button */}
        <button
          onClick={() => setIsMobileMenuOpen(true)}
          className="flex h-10 w-10 items-center justify-center rounded-lg text-gray-700 hover:bg-gray-100 lg:hidden"
          aria-label="Abrir menu"
        >
          <Menu className="h-6 w-6" />
        </button>

        {/* Breadcrumbs */}
        <nav className="flex flex-1 items-center gap-2 text-sm">
          <span className="font-semibold text-gray-900">Kondo</span>
          {breadcrumbs.map((crumb, index) => (
            <div key={crumb.href} className="flex items-center gap-2">
              <ChevronRight className="h-4 w-4 text-gray-400" />
              <span
                className={
                  index === breadcrumbs.length - 1
                    ? "font-medium text-gray-900"
                    : "text-gray-600 hover:text-gray-900"
                }
              >
                {crumb.label}
              </span>
            </div>
          ))}
        </nav>

        {/* User Profile Dropdown */}
        <div className="relative">
          <button
            onClick={() => setIsProfileOpen(!isProfileOpen)}
            className="flex items-center gap-3 rounded-lg px-3 py-2 hover:bg-gray-100"
          >
            {/* Avatar */}
            <div className="flex h-8 w-8 items-center justify-center rounded-full bg-blue-600 text-sm font-semibold text-white">
              {userAvatar ? (
                <img
                  src={userAvatar}
                  alt={userName}
                  className="h-8 w-8 rounded-full"
                />
              ) : (
                userName.charAt(0).toUpperCase()
              )}
            </div>

            {/* User Info - Hidden on mobile */}
            <div className="hidden text-left md:block">
              <p className="text-sm font-medium text-gray-900">{userName}</p>
              {userRole && (
                <p className="text-xs text-gray-500 capitalize">{userRole}</p>
              )}
            </div>
          </button>

          {/* Dropdown Menu */}
          {isProfileOpen && (
            <>
              {/* Backdrop */}
              <div
                className="fixed inset-0 z-40"
                onClick={() => setIsProfileOpen(false)}
              />

              {/* Menu */}
              <div className="absolute right-0 top-full z-50 mt-2 w-56 rounded-lg border border-gray-200 bg-white shadow-lg">
                <div className="border-b border-gray-200 p-3">
                  <p className="text-sm font-medium text-gray-900">
                    {userName}
                  </p>
                  {userRole && (
                    <p className="text-xs text-gray-500 capitalize">
                      {userRole}
                    </p>
                  )}
                </div>

                <div className="p-1">
                  <button
                    onClick={() => {
                      setIsProfileOpen(false);
                      router.push("/dashboard/profile");
                    }}
                    className="flex w-full items-center gap-3 rounded-md px-3 py-2 text-sm text-gray-700 hover:bg-gray-100"
                  >
                    <User className="h-4 w-4" />
                    Meu Perfil
                  </button>

                  <button
                    onClick={handleLogout}
                    className="flex w-full items-center gap-3 rounded-md px-3 py-2 text-sm text-red-600 hover:bg-red-50"
                  >
                    <LogOut className="h-4 w-4" />
                    Sair
                  </button>
                </div>
              </div>
            </>
          )}
        </div>
      </header>

      {/* Mobile Sidebar */}
      <MobileSidebar
        isOpen={isMobileMenuOpen}
        onClose={() => setIsMobileMenuOpen(false)}
      />
    </>
  );
}
