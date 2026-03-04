import React, { useState, useEffect } from 'react'
import axios from 'axios'
import { motion, AnimatePresence } from 'framer-motion'
import { Search, Calendar, MapPin, User, LogIn, Menu, X, Heart, MessageSquare, Play, CheckCircle2 } from 'lucide-react'
import DancerCard from './components/DancerCard'
import PartnerDashboard from './components/PartnerDashboard'

const API_BASE_URL = process.env.REACT_APP_API_BASE_URL || 'http://localhost:3000'

const NetflixIntro = ({ onComplete }) => {
    return (
        <motion.div
            initial={{ opacity: 1 }}
            animate={{ opacity: 0 }}
            transition={{ duration: 1, delay: 2.5 }}
            onAnimationComplete={onComplete}
            className="fixed inset-0 z-[100] bg-black flex items-center justify-center"
        >
            <motion.div
                initial={{ scale: 0.5, opacity: 0 }}
                animate={{ scale: [0.5, 1.2, 1], opacity: 1 }}
                transition={{ duration: 1.5, ease: "easeOut" }}
                className="relative"
            >
                <img src="/logo.png" alt="S" className="h-40 w-auto silver-shadow" />
                <motion.div
                    className="absolute inset-0 bg-gradient-to-t from-black via-transparent to-transparent"
                    initial={{ y: '100%' }}
                    animate={{ y: '-100%' }}
                    transition={{ duration: 2, delay: 0.5 }}
                />
            </motion.div>
        </motion.div>
    )
}

const PremiumSuccessModal = ({ isOpen, onClose }) => {
    return (
        <AnimatePresence>
            {isOpen && (
                <div className="fixed inset-0 z-[110] flex items-center justify-center p-6">
                    <motion.div
                        initial={{ opacity: 0 }}
                        animate={{ opacity: 1 }}
                        exit={{ opacity: 0 }}
                        onClick={onClose}
                        className="absolute inset-0 bg-black/80 backdrop-blur-md"
                    />
                    <motion.div
                        initial={{ scale: 0.9, opacity: 0, y: 20 }}
                        animate={{ scale: 1, opacity: 1, y: 0 }}
                        exit={{ scale: 0.9, opacity: 0, y: 20 }}
                        className="relative bg-[#0a0a0a] border border-[#C0C0C0]/30 rounded-[40px] p-12 max-w-lg w-full text-center shadow-[0_0_50px_rgba(192,192,192,0.2)]"
                    >
                        <div className="mx-auto w-24 h-24 bg-[#C0C0C0] rounded-full flex items-center justify-center mb-8 silver-shadow">
                            <CheckCircle2 size={48} className="text-black" />
                        </div>
                        <h2 className="text-4xl font-black mb-4 silver-text tracking-tighter">BİLETİNİZ HAZIR!</h2>
                        <h3 className="text-xl font-bold mb-6 text-white uppercase tracking-widest">HOŞGELDİN PARTNER</h3>
                        <p className="text-[#808080] mb-10 leading-relaxed font-medium">
                            Premium üyeliğiniz başarıyla aktif edildi. Artık etkinliklerinizi en üstte öne çıkarabilir ve
                            Massimo Lusso ayrıcalıklarından yararlanabilirsiniz.
                        </p>
                        <button
                            onClick={onClose}
                            className="w-full py-4 bg-white text-black font-black rounded-2xl hover:bg-[#C0C0C0] transition-all transform hover:scale-[1.02] active:scale-95"
                        >
                            DASHBOARD'A GİT
                        </button>
                    </motion.div>
                </div>
            )}
        </AnimatePresence>
    )
}

const App = () => {
    const [events, setEvents] = useState([])
    const [dancers, setDancers] = useState([])
    const [loading, setLoading] = useState(true)
    const [showIntro, setShowIntro] = useState(true)
    const [isMenuOpen, setIsMenuOpen] = useState(false)
    const [showPremiumModal, setShowPremiumModal] = useState(false)
    const [view, setView] = useState('landing') // 'landing' or 'dashboard'
    const [currentUser, setCurrentUser] = useState(null)

    useEffect(() => {
        fetchInitialData()
        fetchCurrentUser()
    }, [])

    const fetchCurrentUser = async () => {
        try {
            // Simulated login: fetching Ercüment Akın as the partner
            const res = await axios.get(`${API_BASE_URL}/users/discover`);
            const partner = res.data.find(u => u.fullName === 'Ercüment Akın');
            setCurrentUser(partner || {
                fullName: 'Ercüment Akın',
                membership_type: 'Gold',
                is_partner: true,
                avatar: 'massimo_lusso_portrait_1.jpg'
            });
        } catch (err) {
            console.error('Error fetching user:', err);
        }
    }

    const fetchInitialData = async () => {
        try {
            setLoading(true)
            const [eventsRes, dancersRes] = await Promise.all([
                axios.get(`${API_BASE_URL}/events`),
                axios.get(`${API_BASE_URL}/users/discover`)
            ])

            setEvents(eventsRes.data)
            setDancers(dancersRes.data.length > 0 ? dancersRes.data : getFakeDancers())
        } catch (err) {
            console.error('Data fetch error:', err)
            setDancers(getFakeDancers())
        } finally {
            setLoading(false)
        }
    }

    const getFakeDancers = () => [
        { id: 'd1', fullName: 'Selin Yılmaz', danceStyle: 'Salsa', level: 'Advanced', avatar: 'selin.jpg', bio: 'Sahnede olmayı seviyorum! 💃', isVerified: true },
        { id: 'd2', fullName: 'Cem Kaan', danceStyle: 'Bachata', level: 'Intermediate', avatar: 'cem.jpg', bio: 'Hafta sonları sosyal partilerdeyim.', isVerified: true },
        { id: 'd3', fullName: 'Aslı Demir', danceStyle: 'Hip Hop', level: 'Pro', avatar: 'asli.jpg', bio: 'Sokak dansı ve kareografi.' }
    ]

    return (
        <div className="min-h-screen bg-black text-white selection:bg-cyan-500/30">
            <AnimatePresence>
                {showIntro && <NetflixIntro onComplete={() => setShowIntro(false)} />}
            </AnimatePresence>

            <PremiumSuccessModal
                isOpen={showPremiumModal}
                onClose={() => setShowPremiumModal(false)}
            />

            {view === 'dashboard' ? (
                <PartnerDashboard user={currentUser} />
            ) : (
                <>
                    {/* Navigation */}
                    <nav className="fixed top-0 left-0 right-0 z-50 glass-nav px-8 py-5 grid grid-cols-3 items-center">
                        <div className="flex justify-start items-center">
                            <span className="text-2xl font-black silver-text tracking-tighter italic">SYNCO</span>
                        </div>

                        <div className="flex justify-center items-center">
                            <motion.img
                                initial={{ opacity: 0, scale: 0.8 }}
                                animate={{ opacity: 1, scale: 1 }}
                                src="/logo.png"
                                alt="S"
                                className="h-12 w-auto silver-shadow"
                            />
                        </div>

                        <div className="hidden md:flex items-center justify-end gap-10 text-[11px] font-black uppercase tracking-[0.2em] text-[#808080]">
                            <a href="#events" className="hover:text-white transition-colors">Etkinlikler</a>
                            <a href="#dancers" className="hover:text-white transition-colors">Dansçılar</a>
                            {currentUser?.is_partner && (
                                <motion.button
                                    whileHover={{ scale: 1.05 }}
                                    whileTap={{ scale: 0.95 }}
                                    onClick={() => setView('dashboard')}
                                    className="bg-white/5 border border-white/10 px-6 py-2.5 rounded-full hover:border-[#C0C0C0] silver-text transition-all"
                                >
                                    PARTNER PANELİ
                                </motion.button>
                            )}
                            <motion.button
                                whileHover={{ scale: 1.05 }}
                                whileTap={{ scale: 0.95 }}
                                className="flex items-center gap-2 bg-white text-black px-8 py-2.5 rounded-full hover:bg-[#C0C0C0] transition-all shadow-lg"
                            >
                                <LogIn size={16} strokeWidth={3} />
                                GİRİŞ YAP
                            </motion.button>
                        </div>

                        <button className="md:hidden text-white flex justify-end" onClick={() => setIsMenuOpen(!isMenuOpen)}>
                            {isMenuOpen ? <X size={28} /> : <Menu size={28} />}
                        </button>
                    </nav>

                    {/* Hero Section */}
                    <section className="relative pt-48 pb-32 px-6 max-w-7xl mx-auto text-center">
                        <div className="absolute top-0 left-1/2 -translate-x-1/2 w-full h-full bg-white/5 blur-[120px] rounded-full -z-10" />
                        <motion.div
                            initial={{ opacity: 0, y: 30 }}
                            animate={{ opacity: 1, y: 0 }}
                            transition={{ duration: 1, ease: "easeOut" }}
                        >
                            <h1 className="text-6xl md:text-9xl font-black mb-8 leading-[0.9] tracking-tighter">
                                DANSIN <span className="silver-text italic">DİJİTAL</span> <br />
                                <span className="silver-text">EKOSİSTEMİ</span>
                            </h1>
                            <p className="text-[#808080] text-xl md:text-2xl max-w-2xl mx-auto mb-12 font-medium leading-relaxed">
                                SYNCO DIJITAL EKOSİSTEM.
                            </p>
                            <div className="flex flex-col md:flex-row gap-6 justify-center items-center">
                                <motion.button
                                    whileHover={{ scale: 1.05, boxShadow: "0 0 20px rgba(255,255,255,0.2)" }}
                                    whileTap={{ scale: 0.95 }}
                                    onClick={() => setShowPremiumModal(true)}
                                    className="w-full md:w-auto px-12 py-5 bg-white text-black font-black text-lg rounded-2xl transition-all shadow-xl border-2 border-transparent"
                                >
                                    PAKET SATIN AL
                                </motion.button>
                                <motion.button
                                    whileHover={{ scale: 1.05, borderColor: "rgba(192,192,192,0.5)" }}
                                    whileTap={{ scale: 0.95 }}
                                    className="w-full md:w-auto px-12 py-5 border-2 border-white/10 text-white font-black text-lg rounded-2xl hover:bg-white/5 transition-all"
                                >
                                    UYGULAMAYI İNDİR
                                </motion.button>
                            </div>
                        </motion.div>
                    </section>

                    {/* Dancers (Dancer Match Preview) */}
                    <section id="dancers" className="py-32 bg-[#050505] border-y border-white/5">
                        <div className="max-w-7xl mx-auto px-6">
                            <div className="flex flex-col md:flex-row items-end justify-between mb-16 gap-4">
                                <div className="w-full">
                                    <h2 className="text-5xl md:text-6xl font-black silver-text uppercase tracking-tighter mb-4">Dancer Match</h2>
                                    <p className="text-[#808080] text-xl">Senin için en iyi dans partneri eşleşmeleri</p>
                                </div>
                                <button className="whitespace-nowrap text-sm font-bold border-b-2 border-white/20 pb-1 hover:border-white transition-colors">TÜMÜNÜ GÖR</button>
                            </div>

                            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-12">
                                {dancers.map((dancer, index) => (
                                    <DancerCard key={dancer.id} dancer={dancer} index={index} currentUser={currentUser} />
                                ))}
                            </div>
                        </div>
                    </section>

                    {/* Ticketing System Mockup */}
                    <section id="ticketing" className="py-32">
                        <div className="max-w-7xl mx-auto px-6">
                            <div className="grid grid-cols-1 lg:grid-cols-2 gap-20 items-center">
                                <div>
                                    <h2 className="text-5xl md:text-6xl font-black silver-text uppercase tracking-tighter mb-8 leading-tight">
                                        GÜVENLİ & ONAYLI <br />
                                        <span className="silver-text">BİLETTLEME</span>
                                    </h2>
                                    <p className="text-[#808080] text-xl mb-10 leading-relaxed">
                                        SYNCO özel algoritması ile tüm etkinlik biletleri dijital olarak mühürlenir.
                                        Sahte bilet riskini sıfıra indiren "Silver-Badge" sistemimizle tanışın.
                                    </p>
                                    <ul className="space-y-6">
                                        {[
                                            'QR Kod tabanlı dinamik biletleme',
                                            'Anlık giriş onayı ve dashboard',
                                            'Güvenli ödeme altyapısı',
                                            'Transfer edilebilir dijital biletler'
                                        ].map((item, i) => (
                                            <li key={i} className="flex items-center gap-4 text-lg font-bold">
                                                <div className="bg-white/10 p-2 rounded-full silver-shadow">
                                                    <CheckCircle2 size={24} className="text-white" />
                                                </div>
                                                {item}
                                            </li>
                                        ))}
                                    </ul>
                                </div>
                                <div className="relative">
                                    <div className="absolute inset-0 bg-white/5 blur-[100px] rounded-full" />
                                    <div className="relative bg-[#0a0a0a] border border-white/10 rounded-[40px] p-10 shadow-2xl overflow-hidden group">
                                        <div className="absolute top-0 right-0 w-32 h-32 bg-white/5 -mr-16 -mt-16 rounded-full blur-2xl" />
                                        <div className="flex justify-between items-start mb-12">
                                            <div>
                                                <p className="text-[#808080] text-xs font-black uppercase tracking-widest mb-2">ETKİNLİK BİLETİ</p>
                                                <h3 className="text-3xl font-black">Salsa Night Fever</h3>
                                            </div>
                                            <div className="bg-white/10 px-4 py-2 rounded-2xl border border-white/20 silver-shadow">
                                                <div className="ticket-status-silver">
                                                    <CheckCircle2 size={14} />
                                                    ONAYLANDI
                                                </div>
                                            </div>
                                        </div>
                                        <div className="space-y-6 mb-12">
                                            <div className="flex justify-between border-b border-white/5 pb-4">
                                                <span className="text-[#808080]">Tarih</span>
                                                <span className="font-bold">15 Mart 2026, 21:00</span>
                                            </div>
                                            <div className="flex justify-between border-b border-white/5 pb-4">
                                                <span className="text-[#808080]">Konum</span>
                                                <span className="font-bold">Hully's House</span>
                                            </div>
                                            <div className="flex justify-between">
                                                <span className="text-[#808080]">Sıra / Kotra</span>
                                                <span className="font-bold">A / 12</span>
                                            </div>
                                        </div>
                                        <div className="bg-white/5 border border-white/10 rounded-3xl p-6 flex flex-col items-center gap-4">
                                            <div className="qr-container-premium">
                                                <div className="qr-box-premium silver-glow">
                                                    <div className="qr-pixel-grid"></div>
                                                </div>
                                            </div>
                                            <p className="text-[10px] text-[#808080] font-mono">ID: SYNCO-BK-9921-X-A12</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </section>

                    {/* Events Preview */}
                    <section id="events" className="py-32 bg-[#050505]">
                        <div className="max-w-7xl mx-auto px-6">
                            <h2 className="text-5xl font-black silver-text uppercase tracking-tighter mb-16">Yaklaşan Etkinlikler</h2>
                            <div className="grid grid-cols-1 md:grid-cols-2 gap-10">
                                {events.length > 0 ? events.slice(0, 4).map((event) => (
                                    <div key={event.id} className={`bg-zinc-900/50 border ${event.isPremium ? 'border-[#C0C0C0]/50 shadow-[0_0_30px_rgba(192,192,192,0.2)]' : 'border-white/10'} rounded-[32px] overflow-hidden group hover:border-[#C0C0C0]/30 transition-all duration-500`}>
                                        <div className="h-80 bg-zinc-900 relative overflow-hidden">
                                            <img src={event.imageUrl?.replace('http://0.0.0.0:3000', API_BASE_URL) || 'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?q=80&w=1000'} alt={event.title} className="w-full h-full object-cover opacity-50 group-hover:opacity-70 group-hover:scale-110 transition-all duration-1000" />
                                            <div className="absolute top-8 right-8 bg-black/60 backdrop-blur-xl px-6 py-2 rounded-full text-[10px] font-black border border-white/20 uppercase tracking-widest">
                                                {event.category || 'DANS'}
                                            </div>
                                            {event.isPremium && (
                                                <div className="absolute top-8 left-8 bg-[#C0C0C0] text-black px-4 py-2 rounded-full text-[10px] font-black uppercase tracking-widest silver-shadow flex items-center gap-2">
                                                    <Heart size={12} fill="currentColor" />
                                                    PREMIUM
                                                </div>
                                            )}
                                        </div>
                                        <div className="p-10">
                                            <div className="flex items-center gap-4 mb-4">
                                                <div className="bg-white/10 p-2 rounded-xl border border-[#C0C0C0]/50 shadow-[0_0_10px_rgba(192,192,192,0.3)]">
                                                    <CheckCircle2 size={16} className="text-[#C0C0C0]" />
                                                </div>
                                                <span className="text-white text-xs font-black tracking-widest uppercase opacity-60">Verified Event</span>
                                            </div>
                                            <h3 className="text-3xl font-black mb-6 group-hover:silver-text transition-all">{event.title}</h3>
                                            <div className="flex flex-wrap gap-8 text-sm font-bold text-[#808080]">
                                                <span className="flex items-center gap-2"><Calendar size={18} /> {event.date}</span>
                                                <span className="flex items-center gap-2"><MapPin size={18} /> {event.location}</span>
                                            </div>
                                        </div>
                                    </div>
                                )) : (
                                    <div className="col-span-2 py-32 text-center border-2 border-dashed border-white/10 rounded-[40px]">
                                        <p className="text-[#808080] text-xl font-medium">Şu an yükleniyor or etkinlik bulunmuyor...</p>
                                    </div>
                                )}
                            </div>
                        </div>
                    </section>

                    {/* Advanced Innovation: The Future is Here */}
                    <section className="py-40 bg-black relative overflow-hidden">
                        <div className="absolute top-0 left-1/2 -translate-x-1/2 w-[1000px] h-[500px] bg-[#C0C0C0]/5 blur-[120px] rounded-full" />

                        <div className="max-w-7xl mx-auto px-6 relative z-10 text-center">
                            <div className="inline-flex items-center gap-3 bg-white/5 border border-white/10 px-6 py-2 rounded-full mb-12 backdrop-blur-3xl transition-all hover:border-[#C0C0C0]/50 group">
                                <Zap size={14} className="text-[#C0C0C0] fill-[#C0C0C0]" />
                                <span className="text-[10px] font-black silver-text uppercase tracking-[0.3em]">Advanced Innovation</span>
                            </div>

                            <h2 className="text-8xl font-black silver-text uppercase tracking-tighter mb-8 leading-none">
                                Gelecek Burada<br />
                                <span className="text-white/20">The Future is Here</span>
                            </h2>

                            <p className="text-[#808080] text-xl max-w-2xl mx-auto mb-20 leading-relaxed font-medium">
                                AR Scout Live, Koleksiyonluk Biletler ve Global Battle Arena ile dans dünyasının dijital otoritesini kuruyoruz.
                            </p>

                            <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
                                {[
                                    { title: 'BIO-SYNC LIVE', desc: 'Apple Health ve Google Fit verilerinizle dans performansınızı bilimsel olarak takip edin.', icon: Zap },
                                    { title: 'GLOBAL LEAGUE', desc: 'Dünya çapındaki liglerde yarışın, rütbenizi yükseltin ve şampiyon olun.', icon: Crown },
                                    { title: 'SMART TICKETS', desc: 'Etkinlik biletlerinizi nadir dijital koleksiyonlara ve rozetlere dönüştürün.', icon: ShieldCheck }
                                ].map((feature, i) => (
                                    <div key={i} className="p-12 bg-white/5 border border-white/5 rounded-[48px] backdrop-blur-3xl hover:border-[#C0C0C0]/30 transition-all duration-700 group">
                                        <div className="w-16 h-16 bg-[#C0C0C0]/10 rounded-3xl flex items-center justify-center mb-8 silver-shadow group-hover:scale-110 transition-transform">
                                            <feature.icon size={32} className="text-[#C0C0C0]" />
                                        </div>
                                        <h4 className="text-xl font-black mb-4 uppercase tracking-[0.1em]">{feature.title}</h4>
                                        <p className="text-[#808080] text-sm leading-relaxed">{feature.desc}</p>
                                    </div>
                                ))}
                            </div>
                        </div>
                    </section>

                    {/* Footer */}
                    <footer className="py-20 border-t border-white/10 px-6 text-center">
                        <div className="flex items-center justify-center gap-3 mb-8">
                            <img src="/logo.png" alt="S" className="h-8 w-auto grayscale opacity-50" />
                            <span className="text-xl font-black silver-text tracking-tighter opacity-50">SYNCO</span>
                        </div>
                        <p className="text-[#808080] text-[10px] tracking-[0.3em] uppercase font-black">
                            &copy; 2026 SYNCO DANCE CONNECT. DESIGNED BY MASSIMO LUSSO.
                        </p>
                    </footer>
                </>
            )}
        </div>
    )
}

export default App
