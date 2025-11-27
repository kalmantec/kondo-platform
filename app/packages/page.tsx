"use client";

import { useState, useEffect } from "react";
import Link from "next/link";
import { createClient } from "@/utils/supabase/client";
import { Package, Plus, Search } from "lucide-react";

interface PackageItem {
  id: string;
  unit_id: string;
  recipient_name: string | null;
  status: "pending" | "delivered";
  received_at: string;
  delivered_at: string | null;
  units: {
    number: string;
    blocks: {
      name: string;
    };
  };
}

export default function PackagesPage() {
  const supabase = createClient();
  const [packages, setPackages] = useState<PackageItem[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState("");

  useEffect(() => {
    loadPackages();
  }, []);

  const loadPackages = async () => {
    try {
      setIsLoading(true);

      const { data, error } = await supabase
        .from("packages")
        .select(
          `
          id,
          unit_id,
          recipient_name,
          status,
          received_at,
          delivered_at,
          units (
            number,
            blocks (
              name
            )
          )
        `
        )
        .order("received_at", { ascending: false })
        .limit(50);

      if (error) throw error;

      setPackages((data as any) || []);
    } catch (err) {
      console.error("Error loading packages:", err);
    } finally {
      setIsLoading(false);
    }
  };

  const filteredPackages = packages.filter((pkg) => {
    const unitNumber = (pkg.units as any)?.number || "";
    const blockName = (pkg.units as any)?.blocks?.name || "";
    const search = searchTerm.toLowerCase();

    return (
      unitNumber.toLowerCase().includes(search) ||
      blockName.toLowerCase().includes(search) ||
      pkg.recipient_name?.toLowerCase().includes(search)
    );
  });

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900 md:text-3xl">
            Encomendas
          </h1>
          <p className="mt-1 text-sm text-gray-600">
            Gerencie as encomendas do condomínio
          </p>
        </div>

        <button
          onClick={() => {
            /* TODO: Open modal or form */
          }}
          className="flex items-center justify-center gap-2 rounded-lg bg-blue-600 px-4 py-2.5 text-sm font-medium text-white transition-colors hover:bg-blue-700"
        >
          <Plus className="h-4 w-4" />
          Nova Encomenda
        </button>
      </div>

      {/* Search */}
      <div className="relative">
        <Search className="absolute left-3 top-1/2 h-5 w-5 -translate-y-1/2 text-gray-400" />
        <input
          type="text"
          placeholder="Buscar por apartamento, bloco ou observação..."
          value={searchTerm}
          onChange={(e) => setSearchTerm(e.target.value)}
          className="w-full rounded-lg border border-gray-300 py-2.5 pl-10 pr-4 text-sm focus:border-blue-500 focus:outline-none focus:ring-1 focus:ring-blue-500"
        />
      </div>

      {/* Packages List */}
      <div className="rounded-lg border border-gray-200 bg-white">
        {isLoading ? (
          <div className="flex items-center justify-center p-12">
            <div className="h-8 w-8 animate-spin rounded-full border-4 border-blue-600 border-t-transparent" />
          </div>
        ) : filteredPackages.length === 0 ? (
          <div className="flex flex-col items-center justify-center p-12">
            <Package className="h-12 w-12 text-gray-400" />
            <p className="mt-4 text-sm font-medium text-gray-900">
              Nenhuma encomenda encontrada
            </p>
            <p className="mt-1 text-sm text-gray-500">
              {searchTerm
                ? "Tente ajustar sua busca"
                : "Registre a primeira encomenda"}
            </p>
          </div>
        ) : (
          <div className="divide-y divide-gray-200">
            {filteredPackages.map((pkg) => (
              <div
                key={pkg.id}
                className="flex items-center justify-between p-4 transition-colors hover:bg-gray-50"
              >
                <div className="flex items-center gap-4">
                  <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-blue-50">
                    <Package className="h-5 w-5 text-blue-600" />
                  </div>
                  <div>
                    <p className="text-sm font-medium text-gray-900">
                      {(pkg.units as any)?.blocks?.name} - Apto{" "}
                      {(pkg.units as any)?.number}
                    </p>
                    <p className="text-xs text-gray-500">
                      {new Date(pkg.received_at).toLocaleDateString("pt-BR", {
                        day: "2-digit",
                        month: "short",
                        hour: "2-digit",
                        minute: "2-digit",
                      })}
                      {pkg.recipient_name && ` • ${pkg.recipient_name}`}
                    </p>
                  </div>
                </div>
                <span
                  className={`rounded-full px-3 py-1 text-xs font-medium ${
                    pkg.status === "delivered"
                      ? "bg-green-50 text-green-700"
                      : "bg-yellow-50 text-yellow-700"
                  }`}
                >
                  {pkg.status === "delivered" ? "Entregue" : "Pendente"}
                </span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
