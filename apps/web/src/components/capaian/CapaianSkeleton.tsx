"use client";

import React from "react";

export default function CapaianSkeleton() {
  return (
    <div
      className="space-y-5"
      role="status"
      aria-live="polite"
      aria-label="Memuat data capaian dan perkembangan"
    >
      {/* Header & Filter Card Skeleton */}
      <div className="border-t-4 border-[#102e50] pt-4 space-y-4">
        <div className="flex flex-col lg:flex-row lg:items-end justify-between gap-4">
          <div className="space-y-2 flex-1">
            <div className="h-3 w-56 rounded bg-slate-200 motion-safe:animate-pulse" />
            <div className="h-7 w-80 max-w-full rounded bg-slate-200 motion-safe:animate-pulse" />
            <div className="h-4 w-96 max-w-full rounded bg-slate-200 motion-safe:animate-pulse" />
          </div>
          <div className="flex items-center gap-2">
            <div className="h-9 w-40 rounded-lg bg-slate-200 motion-safe:animate-pulse" />
            <div className="h-9 w-36 rounded-lg bg-slate-200 motion-safe:animate-pulse" />
          </div>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-4 space-y-3">
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            <div className="h-10 rounded-lg bg-slate-200 motion-safe:animate-pulse" />
            <div className="h-10 rounded-lg bg-slate-200 motion-safe:animate-pulse" />
            <div className="h-10 rounded-lg bg-slate-200 motion-safe:animate-pulse" />
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-3">
            {Array.from({ length: 5 }).map((_, idx) => (
              <div
                key={idx}
                className="h-9 rounded-lg bg-slate-200 motion-safe:animate-pulse"
              />
            ))}
          </div>
        </div>

        <div className="h-11 rounded-xl border border-slate-200 bg-white px-4 flex items-center gap-3">
          {Array.from({ length: 5 }).map((_, idx) => (
            <div
              key={idx}
              className="h-4 w-20 rounded bg-slate-200 motion-safe:animate-pulse"
            />
          ))}
        </div>
      </div>

      {/* 4 KPI Cards Skeleton */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3.5">
        {Array.from({ length: 4 }).map((_, idx) => (
          <div
            key={idx}
            className="rounded-xl border border-slate-200 bg-white p-4 space-y-2.5"
          >
            <div className="h-3.5 w-32 rounded bg-slate-200 motion-safe:animate-pulse" />
            <div className="h-7 w-28 rounded bg-slate-200 motion-safe:animate-pulse" />
            <div className="h-3.5 w-40 rounded bg-slate-200 motion-safe:animate-pulse" />
          </div>
        ))}
      </div>

      {/* Grafik 1 Skeleton */}
      <div className="rounded-xl border border-slate-200 bg-white p-5 space-y-4">
        <div className="h-5 w-72 rounded bg-slate-200 motion-safe:animate-pulse" />
        <div className="h-64 w-full rounded-lg bg-slate-100 motion-safe:animate-pulse" />
      </div>

      {/* Grafik 2 & 3 Skeleton */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
        <div className="lg:col-span-6 rounded-xl border border-slate-200 bg-white p-5 space-y-4">
          <div className="h-5 w-60 rounded bg-slate-200 motion-safe:animate-pulse" />
          <div className="h-64 w-full rounded-lg bg-slate-100 motion-safe:animate-pulse" />
        </div>
        <div className="lg:col-span-6 rounded-xl border border-slate-200 bg-white p-5 space-y-4">
          <div className="h-5 w-60 rounded bg-slate-200 motion-safe:animate-pulse" />
          <div className="h-64 w-full rounded-lg bg-slate-100 motion-safe:animate-pulse" />
        </div>
      </div>
    </div>
  );
}
