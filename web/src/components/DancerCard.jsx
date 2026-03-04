import React from 'react'
import { motion } from 'framer-motion'
import { Heart, MessageSquare, Play, CheckCircle2, Zap } from 'lucide-react'

const API_BASE_URL = process.env.REACT_APP_API_BASE_URL || 'http://localhost:3000';

const DancerCard = ({ dancer, index, currentUser }) => {
    const [imageLoaded, setImageLoaded] = React.useState(false);
    const isGold = currentUser?.membership_type === 'Gold';

    const getImageUrl = (avatar) => {
        if (!avatar) return `${API_BASE_URL}/uploads/massimo_lusso_portrait_1.jpg`;
        if (avatar.startsWith('http')) return avatar;
        return `${API_BASE_URL}/uploads/${avatar}`;
    };

    return (
        <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            whileInView={{ opacity: 1, scale: 1 }}
            viewport={{ once: true }}
            transition={{ duration: 0.6, delay: index * 0.1, ease: "easeOut" }}
            className={`bg-[#0a0a0a] border ${dancer?.aiVerified ? 'border-[#C0C0C0] shadow-[0_0_20px_rgba(192,192,192,0.3)]' : 'border-white/10'} rounded-[32px] overflow-hidden group hover:border-white/30 transition-all relative h-[500px]`}
        >
            {/* Background Image with Skeleton */}
            <div className="absolute inset-0 bg-zinc-900 overflow-hidden">
                {!imageLoaded && <div className="absolute inset-0 skeleton" />}
                <img
                    src={getImageUrl(dancer?.avatar)}
                    alt={dancer?.fullName || 'Dancer'}
                    onLoad={() => setImageLoaded(true)}
                    onError={(e) => {
                        e.target.src = `${API_BASE_URL}/uploads/massimo_lusso_portrait_1.jpg`;
                        setImageLoaded(true);
                    }}
                    className={`w-full h-full object-cover group-hover:scale-110 transition-transform duration-[2000ms] ${imageLoaded ? 'opacity-80' : 'opacity-0'} group-hover:opacity-100`}
                />
            </div>

            {/* Overlays */}
            <div className="absolute inset-x-0 bottom-0 h-2/3 bg-gradient-to-t from-black via-black/80 to-transparent" />
            <div className="absolute inset-0 border-[8px] border-black/0 group-hover:border-black/10 transition-all duration-700 rounded-[40px]" />

            {/* Badges */}
            <div className="absolute top-8 left-8 right-8 flex justify-between items-start">
                <div className="flex flex-col gap-2">
                    <span className="bg-black/40 backdrop-blur-xl px-4 py-1.5 rounded-full text-[10px] font-black silver-text border border-white/10 uppercase tracking-[0.2em] w-fit">
                        {dancer?.danceStyle || 'Mix'}
                    </span>
                    {dancer?.aiVerified && (
                        <div className="bg-[#C0C0C0] px-3 py-1 rounded-full flex items-center gap-1.5 silver-shadow border border-white/20">
                            <Zap size={10} className="text-black fill-black" />
                            <span className="text-[8px] font-black text-black tracking-widest uppercase">AI Verified</span>
                        </div>
                    )}
                </div>
                {dancer?.isVerified && (
                    <div className="bg-white/10 backdrop-blur-xl p-2 rounded-2xl border border-[#C0C0C0]/50 shadow-[0_0_15px_rgba(192,192,192,0.4)]">
                        <CheckCircle2 size={16} className="text-[#C0C0C0]" />
                    </div>
                )}
            </div>

            {/* Content */}
            <div className="absolute bottom-0 left-0 right-0 p-10 transform translate-y-4 group-hover:translate-y-0 transition-transform duration-500">
                <div className="mb-4">
                    <p className="text-[#808080] text-[10px] font-black tracking-[0.3em] uppercase mb-2">{dancer?.level || 'Open'}</p>
                    <h3 className="text-4xl font-black text-white uppercase tracking-tighter leading-none group-hover:silver-text transition-all duration-500">
                        {dancer?.fullName || 'Anonymous'}
                    </h3>
                </div>

                {isGold && dancer?.aiVerified && (
                    <div className="grid grid-cols-3 gap-3 mb-6 bg-white/5 backdrop-blur-xl rounded-2xl p-4 border border-white/10">
                        {[
                            { label: 'RİTİM', val: dancer.rhythmScore },
                            { label: 'DENGE', val: dancer.balanceScore },
                            { label: 'AKIŞ', val: dancer.flowScore }
                        ].map((m, i) => (
                            <div key={i} className="text-center">
                                <p className="text-[7px] text-[#808080] font-black uppercase mb-1 tracking-widest">{m.label}</p>
                                <div className="h-1 bg-white/5 rounded-full mb-1.5 overflow-hidden">
                                    <motion.div
                                        initial={{ width: 0 }}
                                        whileInView={{ width: `${m.val}%` }}
                                        className="h-full bg-[#C0C0C0]"
                                    />
                                </div>
                                <p className="text-[10px] font-black silver-text">{m.val}</p>
                            </div>
                        ))}
                    </div>
                )}

                <p className="text-[#808080] text-sm font-medium mb-8 line-clamp-2 opacity-0 group-hover:opacity-100 transition-opacity duration-700 delay-100">
                    "{dancer?.bio || 'No bio available'}"
                </p>

                {/* Actions */}
                <div className="flex gap-4">
                    <button className="flex-1 bg-white text-black h-14 rounded-2xl flex items-center justify-center hover:bg-[#C0C0C0] transition-all transform active:scale-95">
                        <MessageSquare size={20} strokeWidth={3} />
                    </button>
                    <button className="flex-1 bg-white/10 backdrop-blur-xl border border-white/20 h-14 rounded-2xl flex items-center justify-center hover:bg-white/20 transition-all transform active:scale-95">
                        <Heart size={20} strokeWidth={3} />
                    </button>
                    <button className="w-14 bg-white/10 backdrop-blur-xl border border-white/20 text-white h-14 rounded-2xl flex items-center justify-center hover:bg-white/20 transition-all transform active:scale-95">
                        <Play size={20} fill="currentColor" strokeWidth={0} />
                    </button>
                </div>
            </div>
        </motion.div>
    )
}

export default DancerCard
