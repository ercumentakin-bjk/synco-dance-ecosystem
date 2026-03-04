import React from 'react';
import { motion } from 'framer-motion';
import { CheckCircle2, QrCode } from 'lucide-react';

const BrandPreview = ({ brandName, logoUrl, primaryColor }) => {
    return (
        <div className="bg-[#0a0a0a] border border-white/10 rounded-[40px] p-10 flex flex-col items-center">
            <h3 className="text-xl font-black silver-text mb-8 uppercase tracking-tighter">Live Ticket Preview</h3>

            <div className="relative w-full max-w-sm bg-zinc-900 rounded-3xl overflow-hidden border border-white/5 shadow-2xl">
                {/* Brand Header */}
                <div
                    className="h-24 flex items-center justify-between px-8"
                    style={{ backgroundColor: `${primaryColor}20`, borderBottom: `1px solid ${primaryColor}40` }}
                >
                    <div className="flex items-center gap-3">
                        {logoUrl ? (
                            <img src={logoUrl} alt="Logo" className="h-8 w-auto object-contain" />
                        ) : (
                            <div className="h-8 w-8 rounded-full bg-white/10 flex items-center justify-center">
                                <span className="text-xs font-black silver-text">S</span>
                            </div>
                        )}
                        <span className="font-black text-sm tracking-tight text-white/90">
                            {brandName || 'OFFICIAL TICKET'}
                        </span>
                    </div>
                    <CheckCircle2 size={20} style={{ color: primaryColor || '#C0C0C0' }} />
                </div>

                {/* Ticket Content */}
                <div className="p-8 space-y-6">
                    <div>
                        <p className="text-[10px] font-black text-[#505050] uppercase tracking-[0.2em] mb-1">Event Name</p>
                        <h4 className="text-xl font-bold">Sensual Bachata Night</h4>
                    </div>

                    <div className="flex justify-between items-end">
                        <div className="space-y-4">
                            <div>
                                <p className="text-[10px] font-black text-[#505050] uppercase tracking-[0.2em] mb-1">Date & Time</p>
                                <p className="text-sm font-bold text-white/80">14 March, 20:30</p>
                            </div>
                            <div>
                                <p className="text-[10px] font-black text-[#505050] uppercase tracking-[0.2em] mb-1">Location</p>
                                <p className="text-sm font-bold text-white/80">Massimo Lusso Hall</p>
                            </div>
                        </div>
                        <div className="p-3 bg-white/5 rounded-2xl border border-white/10">
                            <QrCode size={48} className="text-white/40" />
                        </div>
                    </div>
                </div>

                {/* Branding Accent */}
                <div
                    className="h-2 w-full"
                    style={{ backgroundColor: primaryColor || '#C0C0C0' }}
                />
            </div>

            <p className="mt-8 text-[11px] font-bold text-[#808080] text-center max-w-[280px]">
                This is how your attendees will see their digital tickets. Custom branding builds trust and professional presence.
            </p>
        </div>
    );
};

export default BrandPreview;
