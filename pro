import React, { useState, useRef, useEffect } from 'react';
import { Upload, Image as ImageIcon, Loader2, Plus, Download, AlertCircle, Maximize2, X, ChevronDown, ChevronUp, SlidersHorizontal, ChevronLeft, ChevronRight, Trash2 } from 'lucide-react';

const MASTER_PROMPT = `CRITICAL INSTRUCTION: EXACT STRUCTURAL MATCH REQUIRED.
This is an architectural rendering task. The uploaded image is your EXACT blueprint.
1. STRUCTURE PRESERVATION: You MUST strictly follow and trace the exact lines, contours, and shapes of the uploaded image. Keep the exact same building layout, geometry, proportions, dimensions, scale, roof shape, window placement, door position, and facade composition.
2. NO ARCHITECTURAL CHANGES: Do NOT hallucinate, add, remove, or alter any architectural details. Your job is ONLY to apply photorealistic materials, textures, and lighting to the EXISTING geometry.
3. REALISM: Convert the reference into a true-to-life real photograph, not a render and not an illustration.
Photography style:
Shot with a DSLR or iPhone Pro, RAW photo look, natural exposure, realistic dynamic range, subtle camera imperfections, mild sensor noise, soft natural sharpness, no CGI look.
Perspective at human eye level, realistic lens distortion.
Environment & context:
The house is located in the middle of an Indonesian city, surrounded by typical Indonesian urban residential surroundings.
Lush tropical Indonesian trees and plants (such as ketapang, palm trees, or local greenery) integrated naturally around the site.
Realistic streetscape and urban atmosphere common in Indonesian cities.
Lighting:
Natural daylight, realistic shadows, balanced highlights, believable sky conditions.`;

// Empty API key as required by the environment
const apiKey = "";

const getAngleLabel = (val) => {
  if (val === -60) return 'Wide Angle Serong Kiri';
  if (val === -30) return 'Serong Kiri (3/4)';
  if (val === 0) return 'Tampak Depan';
  if (val === 30) return 'Serong Kanan (3/4)';
  if (val === 60) return 'Wide Angle Serong Kanan';
  return `${val}°`;
};

const RenderItem = ({ img, onSubGenerate, onDownload, onFullscreen, onDeleteMain, onDeleteSub }) => {
  const [angle, setAngle] = useState(0);
  const [isExpanded, setIsExpanded] = useState(true);
  const [currentSlide, setCurrentSlide] = useState(0);

  // Gabungkan gambar utama dengan semua sub-generate menjadi satu array slider
  const slides = [
    { id: img.id, url: img.url, timestamp: img.timestamp, label: '0° Depan (Utama)' },
    ...img.subGenerates.map(sub => ({
      id: sub.id,
      url: sub.url,
      timestamp: sub.timestamp,
      label: getAngleLabel(sub.angle)
    }))
  ];

  const activeSlide = slides[currentSlide] || slides[0];

  // Otomatis pindah ke gambar yang baru di-generate
  const prevSubCount = useRef(img.subGenerates.length);
  useEffect(() => {
    if (img.subGenerates.length > prevSubCount.current) {
      setCurrentSlide(1); // sub-generate terbaru selalu ada di index 1
      setIsExpanded(true);
    }
    prevSubCount.current = img.subGenerates.length;
  }, [img.subGenerates.length]);

  const nextSlide = (e) => {
    e.stopPropagation();
    setCurrentSlide((prev) => (prev + 1) % slides.length);
  };

  const prevSlide = (e) => {
    e.stopPropagation();
    setCurrentSlide((prev) => (prev - 1 + slides.length) % slides.length);
  };

  return (
    <div className="group relative bg-white rounded-xl overflow-hidden border border-slate-200 hover:shadow-md transition-shadow">
      {/* Slider Area Utama */}
      <div className="aspect-video relative overflow-hidden bg-slate-200 group/slider">
        <img 
          src={activeSlide.url} 
          alt={`Render ${activeSlide.timestamp}`} 
          className="w-full h-full object-cover transition-transform duration-500 cursor-pointer"
          onClick={() => onFullscreen({ slides, currentIndex: currentSlide })}
        />
        
        {/* Label Sudut */}
        <div className="absolute top-3 left-3 bg-black/60 text-white text-xs px-2.5 py-1 rounded-md backdrop-blur-md font-medium z-10 shadow-sm">
          {activeSlide.label}
        </div>

        {/* Tombol Navigasi Slider Kiri/Kanan (Fisik, selalu muncul) */}
        {slides.length > 1 && (
          <>
            <button 
              onClick={prevSlide}
              className="absolute left-2 top-1/2 -translate-y-1/2 p-1.5 bg-black/40 hover:bg-black/70 text-white rounded-full backdrop-blur-sm transition-all z-20"
            >
              <ChevronLeft size={20} />
            </button>
            <button 
              onClick={nextSlide}
              className="absolute right-2 top-1/2 -translate-y-1/2 p-1.5 bg-black/40 hover:bg-black/70 text-white rounded-full backdrop-blur-sm transition-all z-20"
            >
              <ChevronRight size={20} />
            </button>
          </>
        )}
      </div>
      
      <div className="p-4 border-b border-slate-100">
        <div className="flex flex-col gap-3 mb-2">
          <div className="flex justify-between items-center">
            <div className="flex flex-wrap gap-2 items-center">
              <span className="text-xs font-semibold px-2 py-1 bg-blue-50 text-blue-700 rounded-md">
                {activeSlide.timestamp}
              </span>
              {slides.length > 1 && (
                <span className="text-[10px] font-bold text-slate-500 bg-slate-100 px-2 py-0.5 rounded-full border border-slate-200">
                  {currentSlide + 1} / {slides.length}
                </span>
              )}
            </div>
            
            {/* Action Bar: Tombol Fisik (Perbesar, Unduh, Hapus) */}
            <div className="flex items-center gap-1.5">
              <button 
                onClick={(e) => { e.stopPropagation(); onFullscreen({ slides, currentIndex: currentSlide }); }}
                className="p-1.5 bg-slate-100 hover:bg-slate-200 text-slate-700 active:scale-95 rounded-lg transition-all"
                title="Perbesar"
              >
                <Maximize2 size={16} />
              </button>
              <button 
                onClick={(e) => { e.stopPropagation(); onDownload(activeSlide.url, activeSlide.timestamp); }}
                className="p-1.5 bg-slate-100 hover:bg-slate-200 text-slate-700 active:scale-95 rounded-lg transition-all"
                title="Unduh"
              >
                <Download size={16} />
              </button>
              
              <div className="w-px h-4 bg-slate-200 mx-0.5"></div>
              
              <button 
                onClick={(e) => { 
                  e.stopPropagation(); 
                  if (currentSlide === 0) {
                    onDeleteMain(img.id);
                  } else {
                    onDeleteSub(img.id, activeSlide.id);
                    setCurrentSlide(0); // Kembali ke gambar utama setelah hapus sub
                  }
                }}
                className="flex items-center gap-1.5 px-2 py-1.5 bg-red-50 text-red-600 hover:bg-red-100 active:scale-95 rounded-lg text-xs font-medium transition-all"
              >
                <Trash2 size={14} />
                <span className="hidden sm:inline">{currentSlide === 0 ? 'Hapus Utama' : 'Hapus Sub-view'}</span>
              </button>
            </div>
          </div>
        </div>
        <p className="text-xs text-slate-600 line-clamp-2" title={img.promptUsed}>
          {img.promptUsed === "Default Master Prompt" ? "Hanya menggunakan Master Prompt" : img.promptUsed}
        </p>
      </div>

      {/* Sub-generate Controls */}
      <div className="p-4 bg-slate-50">
        <div className="flex items-center justify-between mb-3">
          <label className="text-xs font-semibold text-slate-700 flex items-center gap-1.5">
            <SlidersHorizontal size={14}/> Sudut Kamera
          </label>
          <span className="text-xs font-bold px-2 py-1 bg-white border border-slate-200 rounded-md text-blue-700">
            {getAngleLabel(angle)}
          </span>
        </div>
        <div className="flex items-center gap-3">
          <input 
            type="range" min="-60" max="60" step="30" // MIN MAX DIUBAH KE 60, STEP 30
            value={angle} 
            onChange={(e) => setAngle(parseInt(e.target.value))} 
            className="flex-1 accent-blue-600 cursor-pointer" 
          />
          <button 
            onClick={() => onSubGenerate(img.id, angle, img.mimeType, img.base64Data)} 
            disabled={img.isSubGenerating || (angle === 0)}
            className={`px-3 py-1.5 rounded-lg text-xs font-medium flex items-center gap-1.5 transition-colors
              ${img.isSubGenerating || angle === 0
                ? 'bg-slate-200 text-slate-500 cursor-not-allowed' 
                : 'bg-blue-100 text-blue-700 hover:bg-blue-200'}
            `}
          >
            {img.isSubGenerating ? <Loader2 className="animate-spin" size={14}/> : 'Generate'}
          </button>
        </div>
        <div className="flex justify-between px-1 mt-1">
          <span className="text-[10px] text-slate-400">Wide Kiri</span>
          <span className="text-[10px] text-slate-400">Depan</span>
          <span className="text-[10px] text-slate-400">Wide Kanan</span>
        </div>
      </div>

      {/* Sub-generates Gallery (Thumbnails yang bisa diciutkan) */}
      {slides.length > 1 && (
        <div className="border-t border-slate-200 bg-white">
          <button 
            onClick={() => setIsExpanded(!isExpanded)} 
            className="w-full flex items-center justify-between p-3 text-xs font-medium text-slate-600 hover:bg-slate-50 transition-colors"
          >
            <span>Variasi Sudut ({img.subGenerates.length})</span>
            {isExpanded ? <ChevronUp size={16}/> : <ChevronDown size={16}/>}
          </button>
          
          {isExpanded && (
            <div className="p-3 grid grid-cols-3 gap-2 bg-slate-50 border-t border-slate-100 max-h-48 overflow-y-auto">
              {slides.map((slide, idx) => (
                <div 
                  key={slide.id} 
                  onClick={() => setCurrentSlide(idx)}
                  className={`relative aspect-video rounded-md overflow-hidden cursor-pointer border-2 transition-all ${currentSlide === idx ? 'border-blue-500 shadow-sm scale-105 z-10' : 'border-transparent hover:border-slate-300 opacity-70 hover:opacity-100'}`}
                >
                  <img 
                    src={slide.url} 
                    className="w-full h-full object-cover" 
                    alt={slide.label}
                  />
                  <div className="absolute bottom-0 left-0 right-0 bg-black/60 text-white text-[9px] px-1 py-0.5 text-center truncate backdrop-blur-sm">
                    {slide.label}
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      )}
    </div>
  );
};

export default function App() {
  const [inputImage, setInputImage] = useState(null);
  const [additionalPrompt, setAdditionalPrompt] = useState("");
  const [includeVehicles, setIncludeVehicles] = useState(false);
  const [includeActivities, setIncludeActivities] = useState(false);
  const [isGenerating, setIsGenerating] = useState(false);
  const [generatedImages, setGeneratedImages] = useState([]);
  const [error, setError] = useState(null);
  const [fullscreenData, setFullscreenData] = useState(null);
  const [deletePrompt, setDeletePrompt] = useState(null);
  const fileInputRef = useRef(null);

  const handleImageUpload = (e) => {
    const file = e.target.files[0];
    if (!file) return;

    if (!file.type.startsWith('image/')) {
      setError("Mohon unggah file gambar yang valid (JPEG, PNG, dll).");
      return;
    }

    const reader = new FileReader();
    reader.onload = (event) => {
      const result = event.target.result;
      const mimeType = result.split(';')[0].split(':')[1];
      const base64Data = result.split(',')[1];
      
      setInputImage({
        preview: result,
        mimeType,
        base64Data
      });
      setError(null);
    };
    reader.onerror = () => {
      setError("Gagal membaca file gambar.");
    };
    reader.readAsDataURL(file);
  };

  const sleep = (ms) => new Promise(resolve => setTimeout(resolve, ms));

  const fetchWithRetry = async (url, options, maxRetries = 5) => {
    let delays = [1000, 2000, 4000, 8000, 16000];
    for (let i = 0; i < maxRetries; i++) {
      try {
        const response = await fetch(url, options);
        if (!response.ok) {
          const errData = await response.json().catch(() => ({}));
          throw new Error(`API Error ${response.status}: ${errData.error?.message || response.statusText}`);
        }
        return await response.json();
      } catch (err) {
        if (i === maxRetries - 1) throw err;
        await sleep(delays[i]);
      }
    }
  };

  const handleDeleteMain = (id) => {
    setDeletePrompt({ type: 'main', parentId: id });
  };

  const handleDeleteSub = (parentId, subId) => {
    setDeletePrompt({ type: 'sub', parentId, subId });
  };

  const handleSubGenerate = async (parentId, angle, mimeType, base64Data) => {
    setGeneratedImages(prev => prev.map(img => img.id === parentId ? { ...img, isSubGenerating: true } : img));

    // Optimasi deskripsi untuk HANYA 5 pilihan sweet-spot yang masuk akal di area urban
    let viewDescription = "";
    if (angle === -60) {
      viewDescription = "Camera moved 60 degrees to the left. WIDE ANGLE 3/4 PERSPECTIVE. Captured with a wide-angle lens (like 14mm or 16mm). Clearly showing BOTH the front facade and the left side wall. Emphasize the architectural depth and show slightly more of the surrounding urban context.";
    } else if (angle === -30) {
      viewDescription = "Camera moved 30 degrees to the left. STANDARD 3/4 ANGLED PERSPECTIVE. Clearly showing BOTH the front facade and the left side wall. The front-left corner of the building is slightly off-center.";
    } else if (angle === 60) {
      viewDescription = "Camera moved 60 degrees to the right. WIDE ANGLE 3/4 PERSPECTIVE. Captured with a wide-angle lens (like 14mm or 16mm). Clearly showing BOTH the front facade and the right side wall. Emphasize the architectural depth and show slightly more of the surrounding urban context.";
    } else if (angle === 30) {
      viewDescription = "Camera moved 30 degrees to the right. STANDARD 3/4 ANGLED PERSPECTIVE. Clearly showing BOTH the front facade and the right side wall. The front-right corner of the building is slightly off-center.";
    } else {
      viewDescription = "Direct front elevation view. Center perspective."; // Biasanya tidak dipakai karena tombol disabled di 0 derajat
    }

    // Prompt yang lebih agresif memaksa rotasi struktur untuk 5 sudut ini
    const subPrompt = `IMAGE-TO-IMAGE PERSPECTIVE SHIFT.
    The attached image is your absolute baseline.
    TASK: Re-draw this EXACT same building, but taken from a NEW CAMERA ANGLE.
    
    NEW CAMERA ANGLE:
    ${viewDescription}
    
    RULES TO MAXIMIZE QUALITY:
    1. 3D ROTATION REQUIRED: You MUST drastically change the vanishing points to match the new camera angle. Do NOT trace the 2D outline of the reference. You MUST reveal the newly visible side walls or hide the front facade based on the camera angle instructions.
    2. STRICT CONSISTENCY: Keep the architectural style, textures, roof design, window styles, and paint colors identical to the reference image.
    3. ENVIRONMENT: Keep the photorealistic lighting and Indonesian tropical urban context identical.`;

    try {
      const url = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image-preview:generateContent?key=${apiKey}`;
      const payload = {
        contents: [{ role: "user", parts: [{ text: subPrompt }, { inlineData: { mimeType, data: base64Data } }] }],
        generationConfig: { responseModalities: ["IMAGE"] }
      };

      const result = await fetchWithRetry(url, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload)
      });

      const parts = result.candidates?.[0]?.content?.parts || [];
      const imagePart = parts.find(p => p.inlineData);

      if (imagePart && imagePart.inlineData) {
        const newImageData = `data:${imagePart.inlineData.mimeType};base64,${imagePart.inlineData.data}`;
        const subEntry = {
          id: Date.now().toString(),
          url: newImageData,
          angle: angle,
          timestamp: new Date().toLocaleTimeString(),
        };

        setGeneratedImages(prev => prev.map(img => img.id === parentId ? {
          ...img,
          subGenerates: [subEntry, ...img.subGenerates],
          isSubGenerating: false
        } : img));
      } else {
        throw new Error("API tidak mengembalikan data gambar.");
      }
    } catch (err) {
      console.error("Sub-generation error:", err);
      setError(`Gagal merender sudut baru: ${err.message}`);
      setGeneratedImages(prev => prev.map(img => img.id === parentId ? { ...img, isSubGenerating: false } : img));
    }
  };

  const handleGenerate = async () => {
    if (!inputImage) {
      setError("Pilih gambar referensi terlebih dahulu.");
      return;
    }

    setIsGenerating(true);
    setError(null);

    // Menyusun prompt tambahan dari checkbox
    let addons = [];
    if (includeVehicles) addons.push("Include typical Indonesian vehicles passing by or parked (such as Honda Brio, Toyota Avanza, Xenia, becak, or bicycles).");
    if (includeActivities) addons.push("Include typical Indonesian local citizen activities (such as a passing Gojek/motorcycle taxi, parked ojek, or local street vendors passing by).");

    let combinedAdditionalPrompt = additionalPrompt.trim();
    if (addons.length > 0) {
      combinedAdditionalPrompt += (combinedAdditionalPrompt ? "\n\n" : "") + "CRITICAL CONTEXT ADDITIONS:\n- " + addons.join("\n- ");
    }

    const finalPrompt = combinedAdditionalPrompt.trim() 
      ? `${MASTER_PROMPT}\n\nAdditional user instructions: ${combinedAdditionalPrompt}`
      : MASTER_PROMPT;

    try {
      const url = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image-preview:generateContent?key=${apiKey}`;
      
      const payload = {
        contents: [
          {
            role: "user",
            parts: [
              { text: finalPrompt },
              {
                inlineData: {
                  mimeType: inputImage.mimeType,
                  data: inputImage.base64Data
                }
              }
            ]
          }
        ],
        generationConfig: {
          responseModalities: ["IMAGE"]
        }
      };

      const result = await fetchWithRetry(url, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload)
      });

      const parts = result.candidates?.[0]?.content?.parts || [];
      const imagePart = parts.find(p => p.inlineData);

      if (imagePart && imagePart.inlineData) {
        const newImageData = `data:${imagePart.inlineData.mimeType};base64,${imagePart.inlineData.data}`;
        
        const newEntry = {
          id: Date.now().toString(),
          url: newImageData,
          mimeType: imagePart.inlineData.mimeType,
          base64Data: imagePart.inlineData.data,
          timestamp: new Date().toLocaleTimeString(),
          promptUsed: combinedAdditionalPrompt || "Default Master Prompt",
          subGenerates: [],
          isSubGenerating: false
        };
        
        setGeneratedImages(prev => [newEntry, ...prev]);
      } else {
        throw new Error("API tidak mengembalikan data gambar. Pastikan kuota dan akses model tersedia.");
      }
    } catch (err) {
      console.error("Generation error:", err);
      setError(`Gagal melakukan render: ${err.message}`);
    } finally {
      setIsGenerating(false);
    }
  };

  const downloadImage = async (imageUrl, timestamp) => {
    try {
      // Mengonversi Data URL (Base64) menjadi Blob agar stabil di-download via HP
      const response = await fetch(imageUrl);
      const blob = await response.blob();
      const blobUrl = window.URL.createObjectURL(blob);
      
      const a = document.createElement('a');
      a.style.display = 'none';
      a.href = blobUrl;
      a.download = `gabutviz-pro-${timestamp.replace(/:/g, '-')}.png`;
      document.body.appendChild(a);
      a.click();
      
      // Bersihkan memori setelah diunduh
      window.URL.revokeObjectURL(blobUrl);
      document.body.removeChild(a);
    } catch (error) {
      console.error("Gagal mengunduh gambar:", error);
      alert("Gagal mengunduh gambar. Coba tekan dan tahan gambar lalu pilih 'Simpan Gambar' jika masalah berlanjut.");
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 text-slate-800 font-sans">
      {/* Header */}
      <header className="bg-white border-b border-slate-200 sticky top-0 z-10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <div className="bg-blue-600 p-2 rounded-lg text-white">
              <ImageIcon size={20} />
            </div>
            <h1 className="text-xl font-bold text-slate-900 tracking-tight">GabutViz Exterior Pro</h1>
          </div>
          <div className="text-sm text-slate-500 hidden sm:block">
            Render Exterior Gapake Ribet
          </div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {error && (
          <div className="mb-6 p-4 bg-red-50 border border-red-200 rounded-xl flex items-start gap-3 text-red-700">
            <AlertCircle className="shrink-0 mt-0.5" size={18} />
            <p className="text-sm font-medium">{error}</p>
          </div>
        )}

        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8">
          
          {/* Left Column: Controls */}
          <div className="lg:col-span-4 space-y-6">
            <div className="bg-white rounded-2xl shadow-sm border border-slate-200 p-6">
              <h2 className="text-lg font-semibold mb-4">Input & Referensi</h2>
              
              {/* Image Upload Area */}
              <div className="mb-6">
                <label className="block text-sm font-medium text-slate-700 mb-2">Gambar Sketsa/Model</label>
                <div 
                  onClick={() => fileInputRef.current?.click()}
                  className={`relative group cursor-pointer border-2 border-dashed rounded-xl overflow-hidden transition-all duration-200 flex flex-col items-center justify-center text-center
                    ${inputImage ? 'border-transparent bg-slate-100 aspect-video' : 'border-slate-300 hover:border-blue-500 bg-slate-50 hover:bg-blue-50/50 aspect-video'}
                  `}
                >
                  {inputImage ? (
                    <>
                      <img 
                        src={inputImage.preview} 
                        alt="Reference" 
                        className="w-full h-full object-cover"
                      />
                      <div className="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center">
                        <span className="text-white font-medium flex items-center gap-2">
                          <Upload size={18} /> Ganti Gambar
                        </span>
                      </div>
                    </>
                  ) : (
                    <div className="p-6">
                      <div className="w-12 h-12 bg-blue-100 text-blue-600 rounded-full flex items-center justify-center mx-auto mb-3 group-hover:scale-110 transition-transform">
                        <Upload size={24} />
                      </div>
                      <p className="text-sm font-medium text-slate-700">Klik untuk unggah referensi</p>
                      <p className="text-xs text-slate-500 mt-1">Gunakan gambar sketsa atau model 3D (JPEG/PNG)</p>
                    </div>
                  )}
                  <input 
                    type="file" 
                    ref={fileInputRef} 
                    onChange={handleImageUpload} 
                    accept="image/*" 
                    className="hidden" 
                  />
                </div>
              </div>

              {/* Additional Prompt Area */}
              <div className="mb-6">
                <label htmlFor="prompt" className="block text-sm font-medium text-slate-700 mb-2">
                  Instruksi Tambahan (Opsional)
                </label>
                <textarea
                  id="prompt"
                  value={additionalPrompt}
                  onChange={(e) => setAdditionalPrompt(e.target.value)}
                  placeholder="Contoh: Tambahkan lampu taman yang hangat, cuaca sore hari (golden hour)..."
                  className="w-full rounded-xl border border-slate-300 px-4 py-3 text-sm focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none transition-shadow resize-none h-28"
                />
              </div>

              {/* Checkbox Elemen Tambahan */}
              <div className="mb-6 space-y-3">
                <label className="block text-sm font-medium text-slate-700">Konteks Suasana (Opsional)</label>
                <div className="flex flex-col gap-2 bg-slate-50 p-3 rounded-xl border border-slate-200">
                  <label className="flex items-start gap-3 text-sm text-slate-600 cursor-pointer hover:text-slate-900 transition-colors">
                    <input 
                      type="checkbox" 
                      className="mt-0.5 rounded border-slate-300 text-blue-600 focus:ring-blue-500 w-4 h-4 cursor-pointer"
                      checked={includeVehicles} 
                      onChange={(e) => setIncludeVehicles(e.target.checked)} 
                    />
                    <span className="leading-snug">
                      <strong className="block font-medium text-slate-700">Kendaraan Lokal</strong>
                      Tampilkan kendaraan lewat/parkir (Brio, Avanza, becak, sepeda)
                    </span>
                  </label>
                  <div className="h-px w-full bg-slate-200 my-1"></div>
                  <label className="flex items-start gap-3 text-sm text-slate-600 cursor-pointer hover:text-slate-900 transition-colors">
                    <input 
                      type="checkbox" 
                      className="mt-0.5 rounded border-slate-300 text-blue-600 focus:ring-blue-500 w-4 h-4 cursor-pointer"
                      checked={includeActivities} 
                      onChange={(e) => setIncludeActivities(e.target.checked)} 
                    />
                    <span className="leading-snug">
                      <strong className="block font-medium text-slate-700">Aktivitas Warga</strong>
                      Tampilkan warga sekitar (Gojek lewat, ojek mangkal, pedagang keliling)
                    </span>
                  </label>
                </div>
                <p className="text-xs text-slate-500 mt-2">
                  Master prompt untuk realisme arsitektur Indonesia sudah diterapkan otomatis.
                </p>
              </div>

              <button
                onClick={handleGenerate}
                disabled={!inputImage || isGenerating}
                className={`w-full py-3.5 px-4 rounded-xl text-white font-medium flex items-center justify-center gap-2 transition-all shadow-sm
                  ${!inputImage || isGenerating 
                    ? 'bg-slate-300 cursor-not-allowed' 
                    : 'bg-blue-600 hover:bg-blue-700 hover:shadow-md active:scale-[0.98]'
                  }
                `}
              >
                {isGenerating ? (
                  <>
                    <Loader2 className="animate-spin" size={20} />
                    Merender...
                  </>
                ) : (
                  <>
                    <Plus size={20} />
                    Generate Render
                  </>
                )}
              </button>
            </div>
            
            {/* Master Prompt Info Card */}
            <div className="bg-slate-100 rounded-2xl p-5 border border-slate-200">
              <h3 className="text-sm font-semibold text-slate-800 mb-2 flex items-center gap-2">
                <AlertCircle size={16} className="text-blue-600" /> Info Master Prompt
              </h3>
              <p className="text-xs text-slate-600 leading-relaxed">
                Sistem secara ketat akan mempertahankan tata letak, geometri, dan proporsi dari gambar referensi Anda. Render akan diubah menjadi gaya fotografi realistis (DSLR/iPhone Pro) dengan konteks lingkungan urban tropis khas Indonesia.
              </p>
            </div>
          </div>

          {/* Right Column: Gallery */}
          <div className="lg:col-span-8">
            <div className="bg-white rounded-2xl shadow-sm border border-slate-200 p-6 min-h-[600px]">
              <div className="flex items-center justify-between mb-6">
                <h2 className="text-lg font-semibold">Galeri Hasil Render</h2>
                <span className="text-sm font-medium text-slate-500 bg-slate-100 px-3 py-1 rounded-full">
                  {generatedImages.length} Hasil
                </span>
              </div>

              {generatedImages.length === 0 && !isGenerating ? (
                <div className="flex flex-col items-center justify-center h-96 text-slate-400">
                  <ImageIcon size={48} className="mb-4 opacity-20" />
                  <p className="text-sm font-medium text-slate-500">Belum ada hasil render.</p>
                  <p className="text-xs mt-1">Unggah referensi dan mulai generate.</p>
                </div>
              ) : (
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  {isGenerating && (
                    <div className="aspect-video bg-slate-100 rounded-xl border-2 border-slate-200 border-dashed animate-pulse flex flex-col items-center justify-center">
                      <Loader2 className="animate-spin text-blue-500 mb-3" size={32} />
                      <span className="text-sm text-slate-500 font-medium">Memproses gambar AI...</span>
                    </div>
                  )}
                  
                  {generatedImages.map((img) => (
                    <RenderItem 
                      key={img.id} 
                      img={img} 
                      onSubGenerate={handleSubGenerate} 
                      onDownload={downloadImage} 
                      onFullscreen={setFullscreenData} 
                      onDeleteMain={handleDeleteMain}
                      onDeleteSub={handleDeleteSub}
                    />
                  ))}
                </div>
              )}
            </div>
          </div>

        </div>
      </main>

      {/* Fullscreen Image Modal */}
      {fullscreenData && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/90 p-4 backdrop-blur-sm" onClick={() => setFullscreenData(null)}>
          <button 
            className="absolute top-6 right-6 text-white/70 hover:text-white bg-black/50 hover:bg-black/80 rounded-full p-2 transition-colors z-50"
            onClick={() => setFullscreenData(null)}
          >
            <X size={24} />
          </button>

          {fullscreenData.slides.length > 1 && (
            <button
              className="absolute left-4 sm:left-8 top-1/2 -translate-y-1/2 p-3 bg-black/50 hover:bg-black/80 text-white rounded-full transition-colors z-50"
              onClick={(e) => {
                e.stopPropagation();
                setFullscreenData(prev => ({
                  ...prev,
                  currentIndex: (prev.currentIndex - 1 + prev.slides.length) % prev.slides.length
                }));
              }}
            >
              <ChevronLeft size={32} />
            </button>
          )}

          <div className="relative max-w-full flex flex-col items-center justify-center pointer-events-none">
            <img 
              src={fullscreenData.slides[fullscreenData.currentIndex].url} 
              alt="Fullscreen Render" 
              className="max-w-full max-h-[90vh] object-contain rounded-lg shadow-2xl pointer-events-auto"
              onClick={(e) => e.stopPropagation()}
            />
            <div className="absolute bottom-4 bg-black/60 text-white text-sm px-4 py-2 rounded-full backdrop-blur-md font-medium pointer-events-auto">
              {fullscreenData.slides[fullscreenData.currentIndex].label}
            </div>
          </div>

          {fullscreenData.slides.length > 1 && (
            <button
              className="absolute right-4 sm:right-8 top-1/2 -translate-y-1/2 p-3 bg-black/50 hover:bg-black/80 text-white rounded-full transition-colors z-50"
              onClick={(e) => {
                e.stopPropagation();
                setFullscreenData(prev => ({
                  ...prev,
                  currentIndex: (prev.currentIndex + 1) % prev.slides.length
                }));
              }}
            >
              <ChevronRight size={32} />
            </button>
          )}
        </div>
      )}

      {/* Custom Modal untuk Konfirmasi Hapus */}
      {deletePrompt && (
        <div className="fixed inset-0 z-[60] flex items-center justify-center bg-slate-900/50 p-4 backdrop-blur-sm" onClick={() => setDeletePrompt(null)}>
          <div className="bg-white rounded-2xl p-6 max-w-sm w-full shadow-2xl" onClick={e => e.stopPropagation()}>
            <div className="flex items-center gap-3 text-red-600 mb-3">
              <div className="p-2 bg-red-100 rounded-full">
                <Trash2 size={24} />
              </div>
              <h3 className="text-lg font-bold text-slate-900">Konfirmasi Hapus</h3>
            </div>
            <p className="text-slate-600 text-sm mb-6">
              {deletePrompt.type === 'main' 
                ? 'Apakah Anda yakin ingin menghapus hasil render utama ini beserta seluruh variasi sudutnya? Tindakan ini tidak dapat dibatalkan.' 
                : 'Apakah Anda yakin ingin menghapus variasi sudut ini? Tindakan ini tidak dapat dibatalkan.'}
            </p>
            <div className="flex gap-3 justify-end">
              <button 
                onClick={() => setDeletePrompt(null)}
                className="px-4 py-2.5 rounded-xl text-sm font-semibold text-slate-700 bg-slate-100 hover:bg-slate-200 transition-colors"
              >
                Batal
              </button>
              <button 
                onClick={() => {
                  if (deletePrompt.type === 'main') {
                    setGeneratedImages(prev => prev.filter(img => img.id !== deletePrompt.parentId));
                  } else {
                    setGeneratedImages(prev => prev.map(img => {
                      if (img.id === deletePrompt.parentId) {
                        return { ...img, subGenerates: img.subGenerates.filter(sub => sub.id !== deletePrompt.subId) };
                      }
                      return img;
                    }));
                  }
                  setDeletePrompt(null);
                }}
                className="px-4 py-2.5 rounded-xl text-sm font-semibold text-white bg-red-600 hover:bg-red-700 transition-colors shadow-sm"
              >
                Ya, Hapus
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
