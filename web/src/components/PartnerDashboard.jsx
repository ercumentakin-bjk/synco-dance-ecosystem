import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { motion, AnimatePresence } from 'framer-motion';
import {
    BarChart3,
    TrendingUp,
    Users,
    DollarSign,
    Globe,
    LayoutDashboard,
    Calendar,
    Settings,
    Crown,
    ChevronRight,
    Search,
    Bell,
    Swords,
    Wallet,
    Trophy
} from 'lucide-react';
import BrandPreview from './BrandPreview';

const API_BASE_URL = process.env.REACT_APP_API_BASE_URL || 'http://localhost:3000';

const PartnerDashboard = ({ user }) => {
    const [stats, setStats] = useState(null);
    const [loading, setLoading] = useState(true);
    const [activeTab, setActiveTab] = useState('genel');
    const [partnerSettings, setPartnerSettings] = useState({
        brand_name: '',
        primary_color: '#C0C0C0',
        custom_logo_url: ''
    });
    const [uploading, setUploading] = useState(false);
    const [trendingDancers, setTrendingDancers] = useState([]);
    const [showOnboarding, setShowOnboarding] = useState(!user?.isOnboarded);
    const [onboardingStep, setOnboardingStep] = useState(1);

    useEffect(() => {
        fetchStats();
        fetchTrendingDancers();
        if (user?.id) {
            fetchPartnerSettings();
        }
    }, [user?.id]);

    const fetchTrendingDancers = async () => {
        try {
            const res = await axios.get(`${API_BASE_URL}/users/trending`);
            setTrendingDancers(res.data);
        } catch (err) {
            console.error('Trending fetch error:', err);
        }
    };

    const fetchStats = async () => {
        try {
            const res = await axios.get(`${API_BASE_URL}/events/stats`);
            setStats(res.data);
        } catch (err) {
            console.error('Stats fetch error:', err);
        } finally {
            setLoading(false);
        }
    };

    const fetchPartnerSettings = async () => {
        try {
            const res = await axios.get(`${API_BASE_URL}/partners/settings/${user.id}`);
            if (res.data) {
                setPartnerSettings(res.data);
            }
        } catch (err) {
            console.error('Partner settings fetch error:', err);
        }
    };

    const handleSettingsUpdate = async (newData) => {
        try {
            const res = await axios.patch(`${API_BASE_URL}/partners/settings/${user.id}`, newData);
            setPartnerSettings(res.data);
        } catch (err) {
            console.error('Update error:', err);
        }
    };

    const handleLogoUpload = async (e) => {
        const file = e.target.files?.[0];
        if (!file) return;

        setUploading(true);
        const formData = new FormData();
        formData.append('file', file);

        try {
            const res = await axios.post(`${API_BASE_URL}/partners/logo/${user.id}`, formData);
            setPartnerSettings(res.data);
        } catch (err) {
            console.error('Upload error:', err);
        } finally {
            setUploading(false);
        }
    };

    useEffect(() => {
        document.documentElement.style.setProperty('--partner-primary-color', partnerSettings.primary_color);
    }, [partnerSettings.primary_color]);

    const isGold = user?.membership_type === 'Gold';

    const handleOnboardingComplete = async () => {
        try {
            await axios.patch(`${API_BASE_URL}/users/${user.id}/onboard`);
            setShowOnboarding(false);
        } catch (err) {
            console.error('Onboarding sync error:', err);
        }
    };

    if (loading) {
        return (
            <div className="min-h-screen bg-black flex items-center justify-center">
                <div className="w-12 h-12 border-4 border-[#C0C0C0]/20 border-t-[#C0C0C0] rounded-full animate-spin" />
            </div>
        );
    }

    return (
        <div className="min-h-screen bg-black text-white flex flex-col md:flex-row">
            {/* Sidebar */}
            <aside className="w-full md:w-80 border-r border-white/5 flex flex-col p-8 glass-nav h-screen sticky top-0">
                <div className="flex items-center gap-4 mb-16">
                    <img src="/logo.png" alt="S" className="h-10 w-auto silver-shadow" />
                    <div>
                        <h1 className="text-xl font-black silver-text tracking-tighter">PARTNER HUB</h1>
                        <p className="text-[10px] text-[#808080] font-black uppercase tracking-widest">Control Center</p>
                    </div>
                </div>

                <nav className="flex-1 space-y-2 overflow-y-auto">
                    {[
                        { id: 'genel', icon: LayoutDashboard, label: 'Genel Bakış' },
                        { id: 'trending', icon: TrendingUp, label: 'Trend Yetenekler' },
                        { id: 'battle', icon: Swords, label: 'Live Battle' },
                        { id: 'global_rank', icon: Trophy, label: 'Global Rankings' },
                        { id: 'local_rank', icon: Globe, label: 'Yerel Sıralama' },
                        { id: 'wallet', icon: Wallet, label: 'Cüzdan (Wallet)' },
                        { id: 'events', icon: Calendar, label: 'Etkinliklerim' },
                        { id: 'sales', icon: BarChart3, label: 'Satış Analizi' },
                        ...(isGold ? [{ id: 'global', icon: Globe, label: 'Global Analiz' }] : []),
                        { id: 'settings', icon: Settings, label: 'Ayarlar' },
                    ].map((item) => (
                        <button
                            key={item.id}
                            onClick={() => setActiveTab(item.id)}
                            className={`w-full flex items-center justify-between px-6 py-4 rounded-2xl transition-all duration-300 ${activeTab === item.id
                                ? 'bg-white/5 text-white border transition-all duration-500'
                                : 'text-[#808080] hover:text-white hover:bg-white/5'
                                }`}
                            style={activeTab === item.id ? {
                                borderColor: `${partnerSettings.primary_color}40`,
                                boxShadow: `0 0 20px ${partnerSettings.primary_color}20`
                            } : {}}
                        >
                            <div className="flex items-center gap-4">
                                <item.icon size={20} strokeWidth={activeTab === item.id ? 2.5 : 2} />
                                <span className="font-bold text-sm tracking-wide">{item.label}</span>
                            </div>
                            {activeTab === item.id && <ChevronRight size={16} />}
                        </button>
                    ))}
                </nav>

                <div className="mt-auto pt-8 border-t border-white/5">
                    <div className="flex items-center gap-4 p-4 rounded-2xl bg-white/5 border border-white/10">
                        <div className="w-12 h-12 rounded-xl bg-zinc-900 border border-white/10 flex items-center justify-center overflow-hidden">
                            <img
                                src={user?.avatar?.includes('http') ? user.avatar : `${API_BASE_URL}/uploads/${user?.avatar}`}
                                className="w-full h-full object-cover"
                                alt="Profile"
                            />
                        </div>
                        <div className="flex-1 min-w-0">
                            <p className="text-sm font-black truncate">{user?.fullName}</p>
                            <p className="text-[10px] silver-text font-black uppercase tracking-widest">{user?.membership_type} Tier</p>
                        </div>
                    </div>
                </div>
            </aside>

            {/* Main Content */}
            <main className="flex-1 p-8 md:p-16">
                <header className="flex flex-col md:flex-row md:items-center justify-between mb-16 gap-8">
                    <div>
                        <div className="flex items-center gap-4 mb-2">
                            <h2 className="text-4xl md:text-5xl font-black uppercase tracking-tighter">
                                {activeTab === 'genel' ? 'Dashboard' : activeTab.toUpperCase()}
                            </h2>
                            {isGold && (
                                <div
                                    className="text-black px-4 py-1 rounded-full text-[10px] font-black tracking-[0.2em] flex items-center gap-2 shadow-lg transition-all"
                                    style={{ backgroundColor: 'var(--partner-primary-color)', boxShadow: `0 0 20px ${partnerSettings.primary_color}40` }}
                                >
                                    <Crown size={12} fill="currentColor" />
                                    VIP PARTNER
                                </div>
                            )}
                        </div>
                        <div className="flex items-center gap-4">
                            <h3 className="text-xl font-bold silver-text">Hoş geldin, Gold Partner Ercüment Akın</h3>
                            <div className="bg-white/10 p-1.5 rounded-full border border-[#C0C0C0]/50">
                                <CheckCircle2 size={16} className="text-[#C0C0C0]" />
                            </div>
                        </div>
                        <p className="text-[#808080] text-lg font-medium mt-2">Hoşgeldin, organizasyonun hazır.</p>
                    </div>

                    <div className="flex items-center gap-6">
                        <div className="relative group">
                            <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-[#808080] group-hover:text-white transition-colors" size={18} />
                            <input
                                type="text"
                                placeholder="Search analytics..."
                                className="bg-white/5 border border-white/10 rounded-2xl pl-12 pr-6 py-4 outline-none focus:border-[#C0C0C0]/50 transition-all w-64 text-sm font-medium"
                            />
                        </div>
                        <button className="bg-white/5 p-4 rounded-2xl border border-white/10 hover:border-white/30 transition-all text-[#808080] hover:text-white relative">
                            <Bell size={20} />
                            <span className="absolute top-4 right-4 w-2 h-2 bg-[#C0C0C0] rounded-full border-2 border-black" />
                        </button>
                    </div>
                </header>

                {activeTab === 'genel' && (
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        className="space-y-12"
                    >
                        {/* Stats Grid */}
                        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8">
                            {[
                                { label: 'Top. Bilet', value: stats?.summary?.totalAttendees, icon: Users, sub: '+12% vs geçen ay' },
                                { label: 'Bürüt Gelir', value: `$${stats?.summary?.totalRevenue?.toLocaleString()}`, icon: DollarSign, sub: 'Potansiyel Kazanç' },
                                { label: 'Aktif Etkinlik', value: stats?.summary?.totalEvents, icon: Calendar, sub: 'Gerçekleşen' },
                                { label: 'Etkileşim', value: '8.4k', icon: TrendingUp, sub: 'Profil Görüntüleme' },
                            ].map((stat, i) => (
                                <div key={i} className="bg-[#0a0a0a] border border-white/5 rounded-[32px] p-8 group hover:border-[#C0C0C0]/30 transition-all duration-500">
                                    <div className="flex justify-between items-start mb-6">
                                        <div className="p-4 bg-white/5 rounded-2xl group-hover:silver-shadow transition-all">
                                            <stat.icon size={24} className="text-[#808080] group-hover:text-white" />
                                        </div>
                                        <span className="text-[10px] font-black text-[#505050] uppercase tracking-widest">{stat.label}</span>
                                    </div>
                                    <h4 className="text-4xl font-black mb-2 tracking-tighter">{stat.value}</h4>
                                    <p className="text-[11px] font-bold text-[#808080]">{stat.sub}</p>
                                </div>
                            ))}
                        </div>

                        {/* Chart/Table Section */}
                        <div className="grid grid-cols-1 lg:grid-cols-3 gap-12">
                            <div className="lg:col-span-2 bg-[#0a0a0a] border border-white/5 rounded-[40px] p-10">
                                <div className="flex items-center justify-between mb-12">
                                    <h3 className="text-2xl font-black silver-text">SATIŞ PERFORMANSI</h3>
                                    <select className="bg-transparent border border-white/10 rounded-xl px-4 py-2 text-[10px] font-black uppercase tracking-widest outline-none">
                                        <option>Son 7 Gün</option>
                                        <option>Son 30 Gün</option>
                                    </select>
                                </div>
                                <div className="h-64 flex items-end justify-between gap-4">
                                    {stats?.dailySales?.map((day, i) => (
                                        <div key={i} className="flex-1 flex flex-col items-center gap-4">
                                            <div className="relative w-full h-full flex items-end">
                                                <motion.div
                                                    initial={{ height: 0 }}
                                                    animate={{ height: `${(day.sales / 450) * 100}%` }}
                                                    transition={{ duration: 1, delay: i * 0.1 }}
                                                    className="w-full bg-gradient-to-t from-[#0a0a0a] via-[#C0C0C0]/10 to-[#C0C0C0]/40 rounded-t-lg border-t border-x border-[#C0C0C0]/20"
                                                />
                                            </div>
                                            <span className="text-[10px] font-black text-[#808080] uppercase tracking-tighter">{day.day}</span>
                                        </div>
                                    ))}
                                </div>
                            </div>

                            <div className="bg-[#0a0a0a] border border-white/5 rounded-[40px] p-10">
                                <h3 className="text-2xl font-black silver-text mb-12">LİVE ETKİLEŞİM</h3>
                                <div className="space-y-8">
                                    {stats?.eventStats?.slice(0, 4).map((event, i) => (
                                        <div key={i} className="flex flex-col gap-3">
                                            <div className="flex justify-between items-end">
                                                <span className="text-xs font-black truncate max-w-[150px]">{event.title}</span>
                                                <span className="text-[10px] font-black silver-text">{event.occupancy}%</span>
                                            </div>
                                            <div className="w-full h-1 bg-white/5 rounded-full overflow-hidden">
                                                <motion.div
                                                    initial={{ width: 0 }}
                                                    animate={{ width: `${event.occupancy}%` }}
                                                    transition={{ duration: 1 }}
                                                    className="h-full bg-[#C0C0C0]"
                                                />
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            </div>
                        </div>

                        {/* Recent Events Table */}
                        <div className="bg-[#0a0a0a] border border-white/5 rounded-[40px] p-10 overflow-hidden">
                            <h3 className="text-2xl font-black silver-text mb-12 uppercase tracking-tighter">Etkinlik Bilet Durumu</h3>
                            <div className="overflow-x-auto">
                                <table className="w-full text-left">
                                    <thead>
                                        <tr className="border-b border-white/10">
                                            <th className="pb-6 text-[10px] font-black text-[#808080] uppercase tracking-widest pl-4">Etkinlik</th>
                                            <th className="pb-6 text-[10px] font-black text-[#808080] uppercase tracking-widest">Katılımcı</th>
                                            <th className="pb-6 text-[10px] font-black text-[#808080] uppercase tracking-widest">Satılan Bilet</th>
                                            <th className="pb-6 text-[10px] font-black text-[#808080] uppercase tracking-widest">Doluluk</th>
                                            <th className="pb-6 text-[10px] font-black text-[#808080] uppercase tracking-widest text-right pr-4">İşlem</th>
                                        </tr>
                                    </thead>
                                    <tbody className="divide-y divide-white/10">
                                        {stats?.eventStats?.map((event, i) => (
                                            <tr key={i} className="group hover:bg-white/[0.02] transition-all duration-500">
                                                <td className="py-10 pl-4">
                                                    <div className="flex flex-col gap-1.5">
                                                        <span className="font-bold text-base tracking-wide group-hover:silver-text transition-colors">{event.title}</span>
                                                        <div className="flex items-center gap-2">
                                                            <span className="text-[9px] text-[#505050] font-black uppercase tracking-[0.2em] border border-white/5 px-2 py-0.5 rounded-sm">Verified Event</span>
                                                            <CheckCircle2 size={10} className="text-[#C0C0C0]/50" />
                                                        </div>
                                                    </div>
                                                </td>
                                                <td className="py-10">
                                                    <span className="text-sm font-medium text-white/80">{event.attendees} Kişi</span>
                                                </td>
                                                <td className="py-10">
                                                    <div className="flex flex-col">
                                                        <span className="text-lg font-black silver-text tracking-tighter">{event.soldTickets || 0}</span>
                                                        <span className="text-[10px] text-[#505050] font-bold uppercase">Satılan</span>
                                                    </div>
                                                </td>
                                                <td className="py-10">
                                                    <div className="flex flex-col gap-2">
                                                        <span className="text-xs font-bold text-[#808080]">{event.occupancy}% Doluluk</span>
                                                        <div className="w-24 h-1 bg-white/5 rounded-full overflow-hidden">
                                                            <motion.div
                                                                initial={{ width: 0 }}
                                                                animate={{ width: `${event.occupancy}%` }}
                                                                className="h-full bg-gradient-to-r from-[#C0C0C0]/20 to-[#C0C0C0]/60"
                                                            />
                                                        </div>
                                                    </div>
                                                </td>
                                                <td className="py-10 pr-4 text-right">
                                                    <button
                                                        className="bg-black px-8 py-3 rounded-xl text-[10px] font-black uppercase tracking-[0.2em] hover:bg-white/5 transition-all group-hover:scale-[1.02] active:scale-95 flex items-center gap-3 ml-auto glass-nav shadow-lg border transition-all duration-500"
                                                        style={{
                                                            borderColor: `${partnerSettings.primary_color}30`,
                                                            color: partnerSettings.primary_color
                                                        }}
                                                    >
                                                        <CheckCircle2 size={14} style={{ color: partnerSettings.primary_color }} />
                                                        Bilet Onayla
                                                    </button>
                                                </td>
                                            </tr>
                                        ))}
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </motion.div>
                )}

                {activeTab === 'trending' && (
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        className="space-y-12"
                    >
                        <div className="flex items-center justify-between">
                            <h3 className="text-2xl font-black silver-text uppercase tracking-tighter">AI-Powered Dance Scout</h3>
                            <div className="flex items-center gap-2 bg-[#C0C0C0]/10 border border-[#C0C0C0]/20 px-4 py-2 rounded-full">
                                <TrendingUp size={16} className="text-[#C0C0C0]" />
                                <span className="text-[10px] font-black text-[#C0C0C0] uppercase tracking-widest">En Yüksek Skorlar</span>
                            </div>
                        </div>

                        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
                            {trendingDancers.length > 0 ? (
                                trendingDancers.map((dancer, i) => (
                                    <div key={dancer.id} className="relative">
                                        <div className="bg-[#0a0a0a] border border-[#C0C0C0] rounded-[32px] p-8 silver-shadow-lg">
                                            <div className="flex items-center gap-4 mb-6">
                                                <div className="w-16 h-16 rounded-2xl bg-zinc-900 border border-white/10 overflow-hidden">
                                                    <img
                                                        src={dancer.avatar?.includes('http') ? dancer.avatar : `${API_BASE_URL}/uploads/${dancer.avatar}`}
                                                        className="w-full h-full object-cover"
                                                        alt={dancer.fullName}
                                                    />
                                                </div>
                                                <div>
                                                    <h4 className="font-black text-xl silver-text">{dancer.fullName}</h4>
                                                    <p className="text-[10px] text-[#808080] font-bold uppercase tracking-widest">{dancer.danceStyle} • {dancer.level}</p>
                                                </div>
                                            </div>

                                            <div className="grid grid-cols-3 gap-4 mb-8">
                                                <div className="bg-white/5 rounded-2xl p-4 text-center">
                                                    <p className="text-[8px] text-[#505050] font-black uppercase mb-1">AI SCORE</p>
                                                    <p className="text-xl font-black silver-text">{dancer.aiScore}</p>
                                                </div>
                                                <div className="bg-white/5 rounded-2xl p-4 text-center">
                                                    <p className="text-[8px] text-[#505050] font-black uppercase mb-1">RİTİM</p>
                                                    <p className="text-sm font-black">{dancer.rhythmScore}</p>
                                                </div>
                                                <div className="bg-white/5 rounded-2xl p-4 text-center">
                                                    <p className="text-[8px] text-[#505050] font-black uppercase mb-1">AKIŞ</p>
                                                    <p className="text-sm font-black">{dancer.flowScore}</p>
                                                </div>
                                            </div>

                                            <button className="w-full py-4 bg-white/5 border border-white/10 rounded-2xl text-[10px] font-black uppercase tracking-widest hover:bg-white hover:text-black transition-all">
                                                DETAYLI RAPORU GÖR
                                            </button>
                                        </div>
                                    </div>
                                ))
                            ) : (
                                <div className="col-span-full py-32 text-center border-2 border-dashed border-white/10 rounded-[40px]">
                                    <p className="text-[#808080] text-xl font-medium italic">Henüz AI analizi tamamlanmış trend yetenek bulunmuyor.</p>
                                </div>
                            )}
                        </div>
                    </motion.div>
                )}

                {activeTab === 'battle' && (
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        className="space-y-12"
                    >
                        <div className="flex items-center justify-between">
                            <h3 className="text-2xl font-black silver-text uppercase tracking-tighter">Live Battle Arena</h3>
                            <button className="bg-[#C0C0C0] text-black px-8 py-3 rounded-full text-[10px] font-black uppercase tracking-widest hover:bg-white transition-all silver-shadow">
                                YENİ BATTLE BAŞLAT
                            </button>
                        </div>

                        <div className="grid grid-cols-1 lg:grid-cols-3 gap-12">
                            {/* Battle Control Panel */}
                            <div className="lg:col-span-2 bg-[#0a0a0a] border border-white/5 rounded-[40px] p-10 relative overflow-hidden">
                                <div className="absolute top-0 right-0 p-8">
                                    <div className="flex items-center gap-2 bg-red-500/10 border border-red-500/20 px-4 py-2 rounded-full">
                                        <div className="w-2 h-2 bg-red-500 rounded-full animate-pulse" />
                                        <span className="text-[8px] font-black text-red-500 uppercase tracking-widest">LIVE NOW</span>
                                    </div>
                                </div>

                                <h4 className="text-xl font-black silver-text mb-8 uppercase tracking-widest">Kontrol Paneli</h4>

                                <div className="flex items-center justify-between gap-12 mb-12">
                                    <div className="flex-1 text-center">
                                        <div className="w-24 h-24 rounded-full bg-zinc-900 border-2 border-[#C0C0C0] mx-auto mb-4 overflow-hidden silver-shadow">
                                            <img src={`${API_BASE_URL}/uploads/massimo_lusso_portrait_1.jpg`} className="w-full h-full object-cover" alt="Dancer 1" />
                                        </div>
                                        <p className="font-black text-lg">Dancer A</p>
                                        <p className="text-[10px] text-[#808080] font-bold uppercase">Salsa • Pro</p>
                                    </div>

                                    <div className="text-4xl font-black silver-text">VS</div>

                                    <div className="flex-1 text-center">
                                        <div className="w-24 h-24 rounded-full bg-zinc-900 border-2 border-white/10 mx-auto mb-4 overflow-hidden">
                                            <img src={`${API_BASE_URL}/uploads/massimo_lusso_portrait_2.jpg`} className="w-full h-full object-cover" alt="Dancer 2" />
                                        </div>
                                        <p className="font-black text-lg">Dancer B</p>
                                        <p className="text-[10px] text-[#808080] font-bold uppercase">Salsa • Elite</p>
                                    </div>
                                </div>

                                <div className="grid grid-cols-2 gap-6">
                                    <button className="py-6 bg-white/5 border border-white/10 rounded-2xl text-[10px] font-black uppercase tracking-widest hover:bg-white/10 transition-all">
                                        PUANLA: DANCER A
                                    </button>
                                    <button className="py-6 bg-white/5 border border-white/10 rounded-2xl text-[10px] font-black uppercase tracking-widest hover:bg-white/10 transition-all">
                                        PUANLA: DANCER B
                                    </button>
                                </div>
                            </div>

                            {/* Leaderboard */}
                            <div className="bg-[#0a0a0a] border border-[#C0C0C0]/20 rounded-[40px] p-8 silver-shadow">
                                <h4 className="text-xl font-black silver-text mb-8 uppercase tracking-widest flex items-center gap-3">
                                    <TrendingUp size={20} />
                                    Liderlik Tablosu
                                </h4>
                                <div className="space-y-6">
                                    {[1, 2, 3, 4, 5].map((rank) => (
                                        <div key={rank} className="flex items-center gap-4 p-4 rounded-2xl bg-white/5 border border-white/5 hover:border-[#C0C0C0]/20 transition-all group">
                                            <span className={`text-xl font-black ${rank <= 3 ? 'silver-text' : 'text-[#404040]'}`}>0{rank}</span>
                                            <div className="w-10 h-10 rounded-xl bg-zinc-900 overflow-hidden border border-white/10">
                                                <img src={`${API_BASE_URL}/uploads/massimo_lusso_portrait_${rank}.jpg`} className="w-full h-full object-cover" alt="Ranked" />
                                            </div>
                                            <div className="flex-1">
                                                <p className="font-black text-sm uppercase group-hover:silver-text">Dancer {rank}</p>
                                                <p className="text-[8px] text-[#808080] font-bold">SCORE: {99 - rank}.5</p>
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            </div>
                        </div>
                    </motion.div>
                )}

                {activeTab === 'wallet' && (
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        className="space-y-12"
                    >
                        <div className="flex items-center justify-between">
                            <h3 className="text-2xl font-black silver-text uppercase tracking-tighter">Finansal Cüzdan</h3>
                            <button className="bg-white text-black px-8 py-3 rounded-full text-[10px] font-black uppercase tracking-widest hover:bg-[#C0C0C0] transition-all">
                                PARA ÇEK (WITHDRAW)
                            </button>
                        </div>

                        <div className="grid grid-cols-1 lg:grid-cols-3 gap-12">
                            {/* Balance Card */}
                            <div className="bg-[#0a0a0a] border border-[#C0C0C0] rounded-[40px] p-12 silver-shadow flex flex-col items-center justify-center text-center">
                                <p className="text-[10px] font-black text-[#505050] uppercase tracking-[0.4em] mb-4">TOTAL BALANCE</p>
                                <h4 className="text-6xl font-black silver-text tracking-tighter mb-4">$12,450.80</h4>
                                <div className="flex items-center gap-2 bg-white/5 border border-white/10 px-4 py-2 rounded-full">
                                    <TrendingUp size={14} className="text-green-500" />
                                    <span className="text-[10px] font-black text-green-500 uppercase">+12% BU AY</span>
                                </div>
                            </div>

                            {/* Transaction History */}
                            <div className="lg:col-span-2 bg-[#0a0a0a] border border-white/5 rounded-[40px] p-10">
                                <h4 className="text-xl font-black silver-text mb-8 uppercase tracking-widest">Son İşlemler</h4>
                                <div className="space-y-4">
                                    {[
                                        { title: 'Bilet Satışı: Salsa Night', date: '2 Saat Önce', amount: '+$450.00' },
                                        { title: 'Bilet Satışı: Battle Arena', date: '5 Saat Önce', amount: '+$120.00' },
                                        { title: 'Para Çekme İşlemi', date: 'Dün', amount: '-$2,000.00' },
                                        { title: 'Bilet Satışı: Workshop', date: '2 Gün Önce', amount: '+$300.00' }
                                    ].map((tx, i) => (
                                        <div key={i} className="flex items-center justify-between p-6 bg-white/5 rounded-2xl border border-white/5 hover:border-white/10 transition-all">
                                            <div>
                                                <p className="font-black text-sm uppercase">{tx.title}</p>
                                                <p className="text-[10px] text-[#808080] font-bold uppercase">{tx.date}</p>
                                            </div>
                                            <p className={`font-black ${tx.amount.startsWith('+') ? 'text-green-500' : 'text-white'}`}>
                                                {tx.amount}
                                            </p>
                                        </div>
                                    ))}
                                </div>
                            </div>
                        </div>
                    </motion.div>
                )}

                {activeTab === 'global_rank' && (
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        className="space-y-12"
                    >
                        <div className="flex items-center justify-between">
                            <h3 className="text-2xl font-black silver-text uppercase tracking-tighter">Global Top 100</h3>
                            <div className="flex gap-4">
                                <button className="px-6 py-2 rounded-full border border-white/10 text-[10px] font-black uppercase tracking-widest hover:border-[#C0C0C0]/50 transition-all">
                                    FİLTRELE: HİP-HOP
                                </button>
                                <button className="bg-[#C0C0C0] text-black px-8 py-2 rounded-full text-[10px] font-black uppercase tracking-widest silver-shadow">
                                    SEZON 01
                                </button>
                            </div>
                        </div>

                        <div className="bg-[#0a0a0a] border border-white/5 rounded-[40px] overflow-hidden">
                            <table className="w-full text-left">
                                <thead>
                                    <tr className="border-b border-white/5 bg-white/[0.02]">
                                        <th className="px-10 py-6 text-[10px] font-black text-[#505050] uppercase tracking-widest">RANK</th>
                                        <th className="px-10 py-6 text-[10px] font-black text-[#505050] uppercase tracking-widest">DANCER</th>
                                        <th className="px-10 py-6 text-[10px] font-black text-[#505050] uppercase tracking-widest">TIER</th>
                                        <th className="px-10 py-6 text-[10px] font-black text-[#505050] uppercase tracking-widest">SYNC SCORE</th>
                                        <th className="px-10 py-6 text-[10px] font-black text-[#505050] uppercase tracking-widest">TREND</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        { rank: 1, name: 'Alex Rivera', tier: 'Elite', score: 98.4, trend: 'up' },
                                        { rank: 2, name: 'Sarah Chen', tier: 'Elite', score: 97.2, trend: 'up' },
                                        { rank: 3, name: 'Marcus Bell', tier: 'Gold', score: 94.5, trend: 'down' },
                                        { rank: 4, name: 'Elena Petrova', tier: 'Gold', score: 92.1, trend: 'up' },
                                        { rank: 5, name: 'Jordan Sykes', tier: 'Silver', score: 89.8, trend: 'none' }
                                    ].map((d) => (
                                        <tr key={d.rank} className="border-b border-white/5 hover:bg-white/[0.01] transition-all group">
                                            <td className="px-10 py-8">
                                                <span className={`text-xl font-black ${d.rank <= 3 ? 'silver-text' : 'text-[#404040]'}`}>
                                                    #{d.rank.toString().padStart(2, '0')}
                                                </span>
                                            </td>
                                            <td className="px-10 py-8">
                                                <div className="flex items-center gap-4">
                                                    <div className="w-12 h-12 rounded-full bg-zinc-900 border border-white/10 overflow-hidden">
                                                        <img src={`${API_BASE_URL}/uploads/massimo_lusso_portrait_${d.rank}.jpg`} className="w-full h-full object-cover" alt={d.name} />
                                                    </div>
                                                    <span className="font-black text-sm uppercase group-hover:silver-text transition-all">{d.name}</span>
                                                </div>
                                            </td>
                                            <td className="px-10 py-8">
                                                <span className={`px-4 py-1 rounded-full text-[8px] font-black uppercase tracking-widest border 
                                                    ${d.tier === 'Elite' ? 'bg-[#C0C0C0] text-black border-[#C0C0C0]' :
                                                        d.tier === 'Gold' ? 'border-[#C0C0C0] text-[#C0C0C0]' :
                                                            'border-white/20 text-[#808080]'}`}>
                                                    {d.tier}
                                                </span>
                                            </td>
                                            <td className="px-10 py-8 font-black silver-text">{d.score}</td>
                                            <td className="px-10 py-8 text-[#C0C0C0]">
                                                {d.trend === 'up' ? '▲' : d.trend === 'down' ? '▼' : '▬'}
                                            </td>
                                        </tr>
                                    ))}
                                </tbody>
                            </table>
                        </div>
                    </motion.div>
                )}

                {activeTab === 'global' && isGold && (
                    <motion.div
                        initial={{ opacity: 0, scale: 0.98 }}
                        animate={{ opacity: 1, scale: 1 }}
                        className="h-[60vh] border-2 border-dashed border-[#C0C0C0]/20 rounded-[40px] flex flex-col items-center justify-center text-center p-12"
                    >
                        <div className="w-32 h-32 bg-[#C0C0C0]/10 rounded-full flex items-center justify-center mb-8 silver-shadow border border-[#C0C0C0]/20">
                            <Globe size={64} className="text-[#C0C0C0]" />
                        </div>
                        <h3 className="text-4xl font-black silver-text mb-4 uppercase tracking-tighter">GLOBAL ANALİZ AKTİF</h3>
                        <p className="text-[#808080] max-w-md mx-auto text-lg leading-relaxed">
                            Dünya üzerindeki diğer Massimo Lusso organizasyonları ile kıyaslamalı veriler ve global trend tahminleri yakında burada olacak.
                        </p>
                    </motion.div>
                )}

                {activeTab === 'settings' && (
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        className="grid grid-cols-1 xl:grid-cols-2 gap-12"
                    >
                        <div className="space-y-12">
                            <div className="bg-[#0a0a0a] border border-white/5 rounded-[40px] p-10">
                                <h3 className="text-2xl font-black silver-text mb-12 uppercase tracking-tighter">Profil Ayarları</h3>
                                <div className="space-y-8">
                                    <div className="flex flex-col gap-3">
                                        <label className="text-[10px] font-black text-[#808080] uppercase tracking-widest pl-2">Full Name</label>
                                        <input
                                            type="text"
                                            defaultValue={user?.fullName}
                                            className="bg-white/5 border border-white/10 rounded-2xl px-6 py-4 outline-none focus:border-[#C0C0C0]/50 transition-all font-medium"
                                        />
                                    </div>
                                    <div className="flex flex-col gap-3">
                                        <label className="text-[10px] font-black text-[#808080] uppercase tracking-widest pl-2">Email Address</label>
                                        <input
                                            type="email"
                                            defaultValue={user?.email}
                                            className="bg-white/5 border border-white/10 rounded-2xl px-6 py-4 outline-none focus:border-[#C0C0C0]/50 transition-all font-medium opacity-50"
                                            disabled
                                        />
                                    </div>
                                </div>
                            </div>

                            {isGold && (
                                <div className="bg-[#0a0a0a] border border-white/5 rounded-[40px] p-10">
                                    <div className="flex items-center justify-between mb-12">
                                        <h3 className="text-2xl font-black silver-text uppercase tracking-tighter">White Label Branding</h3>
                                        <div className="bg-[#C0C0C0] text-black px-4 py-1 rounded-full text-[10px] font-black tracking-widest silver-shadow">GOLD ONLY</div>
                                    </div>

                                    <div className="space-y-10">
                                        <div className="flex flex-col gap-3">
                                            <div className="flex items-center gap-2 mb-2">
                                                <Type size={14} className="text-[#808080]" />
                                                <label className="text-[10px] font-black text-[#808080] uppercase tracking-widest">Brand Name</label>
                                            </div>
                                            <input
                                                type="text"
                                                placeholder="Enter your organization name"
                                                value={partnerSettings.brand_name}
                                                onChange={(e) => handleSettingsUpdate({ brand_name: e.target.value })}
                                                className="bg-white/5 border border-white/10 rounded-2xl px-6 py-4 outline-none focus:border-[#C0C0C0]/50 transition-all font-medium"
                                            />
                                        </div>

                                        <div className="flex flex-col gap-3">
                                            <div className="flex items-center gap-2 mb-2">
                                                <Palette size={14} className="text-[#808080]" />
                                                <label className="text-[10px] font-black text-[#808080] uppercase tracking-widest">Primary Brand Color</label>
                                            </div>
                                            <div className="flex items-center gap-6">
                                                <input
                                                    type="color"
                                                    value={partnerSettings.primary_color}
                                                    onChange={(e) => handleSettingsUpdate({ primary_color: e.target.value })}
                                                    className="w-16 h-16 bg-transparent border-none cursor-pointer rounded-full overflow-hidden"
                                                />
                                                <div className="flex-1">
                                                    <p className="text-sm font-bold">{partnerSettings.primary_color}</p>
                                                    <p className="text-xs text-[#505050]">This color will be used for buttons and ticket accents.</p>
                                                </div>
                                            </div>
                                        </div>

                                        <div className="flex flex-col gap-3">
                                            <div className="flex items-center gap-2 mb-2">
                                                <Upload size={14} className="text-[#808080]" />
                                                <label className="text-[10px] font-black text-[#808080] uppercase tracking-widest">Organization Logo</label>
                                            </div>
                                            <label className={`
                                                relative w-full h-40 border-2 border-dashed rounded-[32px] transition-all duration-500 cursor-pointer overflow-hidden flex flex-col items-center justify-center gap-4 hover:bg-white/5
                                                ${uploading ? 'border-[#C0C0C0]/50 animate-pulse' : 'border-white/10'}
                                            `}>
                                                <input type="file" className="hidden" onChange={handleLogoUpload} accept="image/*" />
                                                {partnerSettings.custom_logo_url ? (
                                                    <img
                                                        src={`${API_BASE_URL}/uploads/${partnerSettings.custom_logo_url}`}
                                                        className="w-full h-full object-contain p-8"
                                                        alt="Custom Logo"
                                                    />
                                                ) : (
                                                    <>
                                                        <div className="w-12 h-12 bg-white/5 rounded-full flex items-center justify-center group-hover:silver-shadow transition-all">
                                                            <Upload size={20} className="text-[#808080]" />
                                                        </div>
                                                        <p className="text-xs font-bold text-[#808080]">Click or drag to upload PNG/SVG</p>
                                                    </>
                                                )}
                                                {uploading && (
                                                    <div className="absolute inset-0 bg-black/60 flex items-center justify-center">
                                                        <div className="w-8 h-8 border-2 border-white/20 border-t-white rounded-full animate-spin" />
                                                    </div>
                                                )}
                                            </label>
                                        </div>
                                    </div>
                                </div>
                            )}
                        </div>

                        {isGold && (
                            <div className="sticky top-32 h-fit">
                                <BrandPreview
                                    brandName={partnerSettings.brand_name}
                                    logoUrl={partnerSettings.custom_logo_url ? `${API_BASE_URL}/uploads/${partnerSettings.custom_logo_url}` : null}
                                    primaryColor={partnerSettings.primary_color}
                                />
                            </div>
                        )}
                    </motion.div>
                )}
            </main>
            {/* Onboarding Overlay */}
            <AnimatePresence>
                {showOnboarding && (
                    <motion.div
                        initial={{ opacity: 0 }}
                        animate={{ opacity: 1 }}
                        exit={{ opacity: 0 }}
                        className="fixed inset-0 z-[100] bg-black/95 backdrop-blur-xl flex items-center justify-center p-6"
                    >
                        <div className="max-w-4xl w-full bg-[#0a0a0a] border border-[#C0C0C0]/20 rounded-[48px] p-12 relative overflow-hidden silver-shadow">
                            {/* Stepper */}
                            <div className="absolute top-0 left-0 right-0 h-1.5 bg-white/5">
                                <motion.div
                                    initial={{ width: 0 }}
                                    animate={{ width: `${(onboardingStep / 4) * 100}%` }}
                                    className="h-full bg-gradient-to-r from-transparent via-[#C0C0C0] to-transparent shadow-[0_0_15px_#C0C0C0]"
                                />
                            </div>

                            <div className="flex justify-between items-center mb-12">
                                <span className="text-[10px] font-black silver-text tracking-[0.5em] uppercase">Step {onboardingStep} of 4</span>
                                <button
                                    onClick={() => handleOnboardingComplete()}
                                    className="text-[10px] font-black text-[#505050] hover:text-white uppercase tracking-widest transition-colors"
                                >
                                    Skip Tutorial
                                </button>
                            </div>

                            <AnimatePresence mode="wait">
                                {onboardingStep === 1 && (
                                    <motion.div
                                        key="step1"
                                        initial={{ opacity: 0, x: 20 }}
                                        animate={{ opacity: 1, x: 0 }}
                                        exit={{ opacity: 0, x: -20 }}
                                        className="space-y-8"
                                    >
                                        <h2 className="text-6xl font-black italic silver-text tracking-tighter leading-tight">
                                            MARKA KİMLİĞİNİZİ <br /> OLUŞTURUN
                                        </h2>
                                        <div className="grid grid-cols-1 md:grid-cols-2 gap-12 items-center">
                                            <div className="space-y-6">
                                                <p className="text-[#808080] text-lg">Partner Dashboard'unuzu markanıza özel renkler ve logoyla saniyeler içinde özelleştirin.</p>
                                                <div className="flex flex-col gap-4">
                                                    <label className="text-[10px] font-black text-[#808080] uppercase tracking-widest pl-2">Logo Yükle</label>
                                                    <input type="file" onChange={handleLogoUpload} className="hidden" id="onboard-logo" />
                                                    <label htmlFor="onboard-logo" className="cursor-pointer border-2 border-dashed border-[#C0C0C0]/20 rounded-2xl p-8 hover:border-[#C0C0C0]/50 transition-all text-center group">
                                                        <Upload className="mx-auto mb-2 text-[#404040] group-hover:text-[#C0C0C0] transition-colors" />
                                                        <span className="text-xs font-black uppercase text-[#404040] group-hover:text-white transition-colors">PNG veya SVG</span>
                                                    </label>
                                                </div>
                                            </div>
                                            <div className="bg-black/50 border border-white/5 rounded-[32px] p-8">
                                                <p className="text-[10px] font-black text-[#404040] mb-6 uppercase text-center">Live Preview</p>
                                                <BrandPreview settings={partnerSettings} />
                                            </div>
                                        </div>
                                    </motion.div>
                                )}

                                {onboardingStep === 2 && (
                                    <motion.div
                                        key="step2"
                                        initial={{ opacity: 0, x: 20 }}
                                        animate={{ opacity: 1, x: 0 }}
                                        exit={{ opacity: 0, x: -20 }}
                                        className="text-center py-12"
                                    >
                                        <div className="w-24 h-24 bg-white/5 rounded-full flex items-center justify-center mx-auto mb-8 border border-[#C0C0C0]/20 silver-shadow">
                                            <Calendar size={40} className="text-[#C0C0C0]" />
                                        </div>
                                        <h2 className="text-5xl font-black silver-text mb-6 uppercase italic tracking-tighter">BİLETLER VE ORGANİZASYONLAR</h2>
                                        <p className="text-[#808080] text-lg max-w-xl mx-auto">Tüm etkinliklerinizi buradan yönetin, bilet satışlarını anlık takip edin ve kapasiteyi optimize edin.</p>
                                    </motion.div>
                                )}

                                {onboardingStep === 3 && (
                                    <motion.div
                                        key="step3"
                                        initial={{ opacity: 0, x: 20 }}
                                        animate={{ opacity: 1, x: 0 }}
                                        exit={{ opacity: 0, x: -20 }}
                                        className="text-center py-12"
                                    >
                                        <div className="w-24 h-24 bg-white/5 rounded-full flex items-center justify-center mx-auto mb-8 border border-[#C0C0C0]/20 silver-shadow">
                                            <TrendingUp size={40} className="text-[#C0C0C0]" />
                                        </div>
                                        <h2 className="text-5xl font-black silver-text mb-6 uppercase italic tracking-tighter">AI SCOUT VE KEŞİF</h2>
                                        <p className="text-[#808080] text-lg max-w-xl mx-auto">Yapay zeka ile dünyadaki en yetenekli dansçıları puanlayın ve markanız için en uygun ismi keşfedin.</p>
                                    </motion.div>
                                )}

                                {onboardingStep === 4 && (
                                    <motion.div
                                        key="step4"
                                        initial={{ opacity: 0, scale: 0.9 }}
                                        animate={{ opacity: 1, scale: 1 }}
                                        className="text-center py-12"
                                    >
                                        {/* Confetti Animation Placeholder (CSS) */}
                                        <div className="absolute inset-0 pointer-events-none opacity-50">
                                            {Array.from({ length: 20 }).map((_, i) => (
                                                <motion.div
                                                    key={i}
                                                    initial={{ y: -100, x: Math.random() * 800 - 400, opacity: 1 }}
                                                    animate={{ y: 800, opacity: 0 }}
                                                    transition={{ duration: 3, repeat: Infinity, delay: Math.random() * 2 }}
                                                    className="absolute w-2 h-4 bg-[#C0C0C0] rounded-sm"
                                                    style={{ left: `${Math.random() * 100}%` }}
                                                />
                                            ))}
                                        </div>

                                        <div className="w-32 h-32 bg-[#C0C0C0] rounded-full flex items-center justify-center mx-auto mb-8 silver-shadow">
                                            <Crown size={64} className="text-black" />
                                        </div>
                                        <h2 className="text-6xl font-black silver-text mb-6 uppercase italic tracking-tighter">
                                            ARTIK BİR <br /> SYNCO PARTNERSİNİZ!
                                        </h2>
                                        <p className="text-[#808080] text-xl font-bold mb-12">Hoşgeldin Ercüment Akın. Sahne senin.</p>

                                        <button
                                            onClick={handleOnboardingComplete}
                                            className="bg-white text-black px-12 py-5 rounded-full font-black text-sm uppercase tracking-widest hover:scale-110 transition-transform silver-shadow"
                                        >
                                            KEŞFETMEYE BAŞLA
                                        </button>
                                    </motion.div>
                                )}
                            </AnimatePresence>

                            {onboardingStep < 4 && (
                                <div className="mt-12 flex justify-end">
                                    <button
                                        onClick={() => setOnboardingStep(prev => prev + 1)}
                                        className="group text-white flex items-center gap-4 text-sm font-black uppercase tracking-widest hover:silver-text transition-all"
                                    >
                                        Sonraki Adım <ChevronRight size={20} className="group-hover:translate-x-1 transition-transform" />
                                    </button>
                                </div>
                            )}
                        </div>
                    </motion.div>
                )}
            </AnimatePresence>
        </div>
    );
};

export default PartnerDashboard;
