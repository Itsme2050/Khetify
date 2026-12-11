/* ==========================================================================
   KHETIFY — Complete Multilingual Logic & Dynamic Features (English & Hindi)
   ========================================================================== */

// App State
const state = {
  activeTab: 'home',
  language: localStorage.getItem('khetify_lang') || 'en',
  location: localStorage.getItem('khetify_location') || 'Karnal, Haryana',
  locationData: JSON.parse(localStorage.getItem('khetify_location_data')) || {
    name: 'Karnal, Haryana',
    name_hi: 'करनाल, हरियाणा',
    lat: 29.6857,
    lon: 76.9905,
    city: 'Karnal',
    state: 'Haryana',
    country: 'India',
    formattedAddress: 'Karnal, Haryana, India'
  },
  recentLocations: JSON.parse(localStorage.getItem('khetify_recent_locations') || '[]'),
  savedLocations: JSON.parse(localStorage.getItem('khetify_saved_locations') || '[]'),
  tempLocationData: null,
  leafletMap: null,
  leafletMarker: null,
  textSize: localStorage.getItem('khetify_text_size') || 'default',
  farmSize: localStorage.getItem('khetify_farm_size') || '5.5 Acres',
  scansHistory: JSON.parse(localStorage.getItem('khetify_scan_history') || '[]'),
  activeScanId: null,
  isDarkMode: false,
  isDesktopMode: false,
  farmerName: {
    en: 'Ramesh Kumar',
    hi: 'रमेश कुमार'
  },
  isRecording: false,
  recognition: null,
  tasks: JSON.parse(localStorage.getItem('khetify_tasks')) || [
    { 
      id: 1, 
      title_en: 'Spray organic pesticide on Wheat field #2', 
      title_hi: 'गेहूं खेत 2 पर जैविक कीटनाशक छिड़काव', 
      description: 'Use the organic formulation of Neem oil mix to prevent aphid spreading.', 
      time_en: '8:00 AM', 
      time_hi: 'सुबह 08:00', 
      completed: false, 
      category: 'pesticide', 
      status: 'pending', 
      priority: 'high', 
      progress: 0, 
      assigned_date: '2026-07-22', 
      due_date: '2026-07-23' 
    },
    { 
      id: 2, 
      title_en: 'Apply Urea (45kg/acre) to Mustard', 
      title_hi: 'सरसों में यूरिया (45kg/एकड़) डालें', 
      description: 'Apply top dressing of Urea evenly in the morning post-watering.', 
      time_en: '11:30 AM', 
      time_hi: 'दोपहर 11:30', 
      completed: true, 
      category: 'fertilizer', 
      status: 'completed', 
      priority: 'medium', 
      progress: 100, 
      assigned_date: '2026-07-22', 
      due_date: '2026-07-22' 
    },
    { 
      id: 3, 
      title_en: 'Inspect Soil Moisture Sensor #3', 
      title_hi: 'मिट्टी नमी सेंसर 3 जांचें', 
      description: 'Calibrate sensor #3 readings and verify battery levels.', 
      time_en: '4:00 PM', 
      time_hi: 'शाम 04:00', 
      completed: false, 
      category: 'water', 
      status: 'pending', 
      priority: 'medium', 
      progress: 0, 
      assigned_date: '2026-07-22', 
      due_date: '2026-07-24' 
    },
    { 
      id: 4, 
      title_en: 'Check Tomato leaves for Early Blight', 
      title_hi: 'टमाटर के पत्तों पर अगेती झुलसा जांचें', 
      description: 'Look for target board spot patterns on lower leaves in block B.', 
      time_en: '5:30 PM', 
      time_hi: 'शाम 05:30', 
      completed: false, 
      category: 'inspect', 
      status: 'in_progress', 
      priority: 'critical', 
      progress: 40, 
      assigned_date: '2026-07-22', 
      due_date: '2026-07-23' 
    },
    { 
      id: 5, 
      title_en: 'Prune dry leaves in block A', 
      title_hi: 'ब्लॉक ए में सूखी पत्तियां छांटें', 
      description: 'Remove yellowing and dry leaves from tomato crops to encourage ventilation.', 
      time_en: 'Target next week', 
      time_hi: 'अगले सप्ताह का लक्ष्य', 
      completed: false, 
      category: 'inspect', 
      status: 'planned', 
      priority: 'low', 
      progress: 0, 
      assigned_date: '2026-07-22', 
      due_date: '2026-07-28' 
    }
  ],
  activeCrops: JSON.parse(localStorage.getItem('khetify_active_crops')) || [
    {
      id: 'crop-1',
      name_en: 'Wheat',
      name_hi: 'गेहूं',
      variety_en: 'PBW 550',
      variety_hi: 'PBW 550',
      emoji: '🌾',
      stage_en: 'Tillering',
      stage_hi: 'कल्ले निकलना',
      daysSown: 35,
      progress: 45,
      water_en: 'Watering: Moist',
      water_hi: 'सिंचाई: नम',
      waterAlert: false,
      healthStatus: 'healthy',
      health_en: 'Healthy',
      health_hi: 'स्वस्थ',
      location_en: 'Field #2',
      location_hi: 'खेत #2',
      notes: 'No signs of yellow rust. Drip irrigation set to 2 hours daily.',
      lastUpdated: '2026-07-22',
      archived: false
    },
    {
      id: 'crop-2',
      name_en: 'Mustard',
      name_hi: 'सरसों',
      variety_en: 'Pusa 30',
      variety_hi: 'पूसा 30',
      emoji: '🌻',
      stage_en: 'Flowering',
      stage_hi: 'फूल आना',
      daysSown: 50,
      progress: 70,
      water_en: 'Watering: Needs Irrigation ⚠️',
      water_hi: 'सिंचाई: पानी की ज़रूरत ⚠️',
      waterAlert: true,
      healthStatus: 'healthy',
      health_en: 'Healthy',
      health_hi: 'स्वस्थ',
      location_en: 'Block C',
      location_hi: 'ब्लॉक सी',
      notes: 'Requires quick watering due to lack of rain.',
      lastUpdated: '2026-07-22',
      archived: false
    },
    {
      id: 'crop-3',
      name_en: 'Tomato',
      name_hi: 'टमाटर',
      variety_en: 'Heirloom',
      variety_hi: 'देसी',
      emoji: '🍅',
      stage_en: 'Fruiting',
      stage_hi: 'फल लगना',
      daysSown: 65,
      progress: 85,
      water_en: 'Watering: Moist',
      water_hi: 'सिंचाई: नम',
      waterAlert: false,
      healthStatus: 'healthy',
      health_en: 'Healthy',
      health_hi: 'स्वस्थ',
      location_en: 'Greenhouse',
      location_hi: 'ग्रीनहाउस',
      notes: 'Monitor leaves daily for signs of early blight.',
      lastUpdated: '2026-07-22',
      archived: false
    }
  ],
  mandiData: [],
  mandiLoading: false,
  mandiError: null,
  mandiLastUpdated: null,
  mandiRefreshTimer: null,
  mandiSearchQuery: '',
  mandiSortBy: 'default',
  isOffline: !navigator.onLine,
  calendarData: JSON.parse(localStorage.getItem('khetify_calendar')) || [
    { id: 'sched-1', day: '23', month_en: 'JUL', month_hi: 'जुला', title_en: 'Second Irrigation for Paddy', title_hi: 'धान की दूसरी सिंचाई', desc_en: 'Maintain 2-3 cm water depth in Field #1', desc_hi: 'खेत #1 में 2-3 cm पानी का स्तर बनाए रखें', isUrgent: false, reminder: '1440' },
    { id: 'sched-2', day: '26', month_en: 'JUL', month_hi: 'जुला', title_en: 'Top Dress Urea in Mustard', title_hi: 'सरसों में यूरिया डालें', desc_en: 'Apply 30 kg/acre top dressing', desc_hi: 'ऊपरी खाद 30 kg/एकड़', isUrgent: true, reminder: '1440' }
  ],
  editingScheduleId: null,
  deleteTargetScheduleId: null,
  chatMessages: [],
  chatConversations: [],
  activeConversationId: null,
  homeTasksTab: 'pending'
};

// Reminder timeout handles keyed by schedule ID
const reminderHandles = {};

/* ==========================================================================
   MANDI SERVICE — Live APMC Market Prices (data.gov.in OGD API)
   ========================================================================== */

const MANDI_API_KEY = '579b464db66ec23bdd000001cdd3946e44ce4aad7209ff7b23ac571b';
const MANDI_RESOURCE_ID = '9ef84268-d588-465a-a308-a864a43d0070';
const MANDI_REFRESH_MS = 15 * 60 * 1000; // 15 minutes

/// Hindi crop name dictionary for bilingual display
const CROP_HINDI_MAP = {
  'wheat': 'गेहूं', 'rice': 'चावल', 'paddy': 'धान', 'paddy(dhan)': 'धान', 'paddy(common)': 'धान',
  'bajra': 'बाजरा', 'bajra(pearl millet)': 'बाजरा', 'jowar': 'ज्वार', 'jowar(sorghum)': 'ज्वार',
  'maize': 'मक्का', 'barley': 'जौ', 'ragi': 'रागी', 'cotton': 'कपास',
  'sugarcane': 'गन्ना', 'jute': 'जूट', 'groundnut': 'मूंगफली',
  'mustard': 'सरसों', 'mustard oil': 'सरसों का तेल', 'soyabean': 'सोयाबीन', 'soybean': 'सोयाबीन',
  'sunflower': 'सूरजमुखी', 'sesame': 'तिल', 'sesamum(til)': 'तिल',
  'linseed': 'अलसी', 'castor seed': 'अरंडी',
  'tomato': 'टमाटर', 'potato': 'आलू', 'onion': 'प्याज',
  'brinjal': 'बैंगन', 'cabbage': 'पत्तागोभी', 'cauliflower': 'फूलगोभी',
  'green chilli': 'हरी मिर्च', 'chilli(green)': 'हरी मिर्च', 'chilli(dry)': 'लाल मिर्च',
  'garlic': 'लहसुन', 'ginger': 'अदरक', 'ladyfinger': 'भिंडी', 'lady finger': 'भिंडी', 'bhindi': 'भिंडी', 'bhindi(ladies finger)': 'भिंडी',
  'peas': 'मटर', 'green peas': 'हरी मटर', 'bottle gourd': 'लौकी',
  'bitter gourd': 'करेला', 'pumpkin': 'कद्दू', 'cucumber': 'खीरा', 'cucumbar': 'खीरा', 'cucumbar(kheera)': 'खीरा', 'cucumber(kheera)': 'खीरा',
  'carrot': 'गाजर', 'radish': 'मूली', 'spinach': 'पालक', 'capsicum': 'शिमला मिर्च',
  'turmeric': 'हल्दी', 'coriander': 'धनिया', 'cumin': 'जीरा',
  'gram': 'चना', 'bengal gram(gram)(whole)': 'चना', 'arhar(tur)': 'अरहर दाल',
  'arhar': 'अरहर', 'tur': 'तूर', 'masur': 'मसूर', 'masoor': 'मसूर', 'urad': 'उड़द',
  'moong': 'मूंग', 'moong(green gram)': 'मूंग', 'lentil': 'मसूर',
  'banana': 'केला', 'apple': 'सेब', 'mango': 'आम', 'orange': 'संतरा',
  'grapes': 'अंगूर', 'papaya': 'पपीता', 'guava': 'अमरूद', 'kela': 'केला',
  'lemon': 'नींबू', 'pomegranate': 'अनार', 'watermelon': 'तरबूज',
  'coconut': 'नारियल', 'arecanut': 'सुपारी',
  'copra': 'खोपरा', 'cashewnuts': 'काजू',
  'pepper': 'काली मिर्च', 'cardamom': 'इलायची', 'cloves': 'लौंग',
  'rubber': 'रबर', 'coffee': 'कॉफ़ी', 'tea': 'चाय',
  'tobacco': 'तम्बाकू', 'jaggery': 'गुड़', 'gur': 'गुड़',
  'fish': 'मछली', 'milk': 'दूध', 'ghee': 'घी',
  'dry chillies': 'सूखी मिर्च', 'red chillies': 'लाल मिर्च',
  'tamarind': 'इमली', 'drumstick': 'सहजन'
};

function getHindiCropName(commodity, variety) {
  const comm = (commodity || '').trim();
  const cLower = comm.toLowerCase();
  const v = (variety || '').trim();
  const vLower = v.toLowerCase();

  let baseHi = CROP_HINDI_MAP[cLower];

  if (!baseHi) {
    if (cLower.includes('bhindi') || cLower.includes('ladies finger') || cLower.includes('okra')) baseHi = 'भिंडी';
    else if (cLower.includes('cucum') || cLower.includes('kheera')) baseHi = 'खीरा';
    else if (cLower.includes('capsicum') || cLower.includes('shimla')) baseHi = 'शिमला मिर्च';
    else if (cLower.includes('paddy') || cLower.includes('dhan')) baseHi = 'धान';
    else if (cLower.includes('wheat') || cLower.includes('gehun')) baseHi = 'गेहूं';
    else if (cLower.includes('banana') || cLower.includes('kela')) baseHi = 'केला';
    else if (cLower.includes('tomato') || cLower.includes('tamatar')) baseHi = 'टमाटर';
    else if (cLower.includes('potato') || cLower.includes('aalu') || cLower.includes('aloo')) baseHi = 'आलू';
    else if (cLower.includes('onion') || cLower.includes('pyaj') || cLower.includes('pyaz')) baseHi = 'प्याज';
    else if (cLower.includes('mustard') || cLower.includes('sarson')) baseHi = 'सरसों';
    else if (cLower.includes('maize') || cLower.includes('makka')) baseHi = 'मक्का';
    else if (cLower.includes('cotton') || cLower.includes('kapas')) baseHi = 'कपास';
    else if (cLower.includes('gram') || cLower.includes('chana')) baseHi = 'चना';
    else if (cLower.includes('apple') || cLower.includes('seb')) baseHi = 'सेब';
    else if (cLower.includes('mango') || cLower.includes('aam')) baseHi = 'आम';
    else if (cLower.includes('guava') || cLower.includes('amrood')) baseHi = 'अमरूद';
    else if (cLower.includes('brinjal') || cLower.includes('baingan')) baseHi = 'बैंगन';
    else if (cLower.includes('cabbage') || cLower.includes('patta')) baseHi = 'पत्तागोभी';
    else if (cLower.includes('cauliflower') || cLower.includes('gobi')) baseHi = 'फूलगोभी';
    else if (cLower.includes('chilli') || cLower.includes('mirch')) baseHi = cLower.includes('dry') || cLower.includes('red') ? 'लाल मिर्च' : 'हरी मिर्च';
    else if (cLower.includes('garlic') || cLower.includes('lahsun')) baseHi = 'लहसुन';
    else if (cLower.includes('ginger') || cLower.includes('adrak')) baseHi = 'अदरक';
    else if (cLower.includes('gourd') || cLower.includes('lauki')) baseHi = 'लौकी';
    else if (cLower.includes('spinach') || cLower.includes('palak')) baseHi = 'पालक';
    else if (cLower.includes('peas') || cLower.includes('matar')) baseHi = 'मटर';
  }

  if (!baseHi) {
    const pMatch = comm.match(/\(([^)]+)\)/);
    if (pMatch) {
      const pText = pMatch[1].trim().toLowerCase();
      if (CROP_HINDI_MAP[pText]) baseHi = CROP_HINDI_MAP[pText];
      else if (pText.includes('dhan')) baseHi = 'धान';
      else if (pText.includes('kheera')) baseHi = 'खीरा';
      else if (pText.includes('bhindi')) baseHi = 'भिंडी';
    }
  }

  if (!baseHi) {
    baseHi = comm.replace(/\([^)]*\)/g, '').trim();
  }

  if (!v || vLower === 'other' || vLower === 'local' || vLower === 'medium' || vLower === 'common' || cLower.includes(vLower) || baseHi.toLowerCase().includes(vLower)) {
    return baseHi;
  }

  let vHi = v;
  if (vLower === 'desi') vHi = 'देसी';
  else if (vLower === 'hybrid') vHi = 'हाइब्रिड';
  else if (vLower === 'basmati') vHi = 'बासमती';

  return `${baseHi} (${vHi})`;
}

function getEnglishCropName(commodity, variety) {
  const comm = (commodity || '').trim();
  const cLower = comm.toLowerCase();
  const v = (variety || '').trim();
  const vLower = v.toLowerCase();

  let cleanComm = comm.replace(/\(([^)]+)\)/g, (match, p1) => {
    if (p1.toLowerCase() === cLower) return '';
    return ` (${p1})`;
  }).replace(/\s+/g, ' ').trim();

  if (!v || vLower === 'other' || vLower === 'local' || vLower === 'medium' || vLower === 'common' || cLower.includes(vLower)) {
    return cleanComm;
  }

  return `${cleanComm} (${v})`;
}

// State name Hindi map
const STATE_HINDI_MAP = {
  'Haryana': 'हरियाणा', 'Punjab': 'पंजाब', 'Rajasthan': 'राजस्थान',
  'Uttar Pradesh': 'उत्तर प्रदेश', 'Madhya Pradesh': 'मध्य प्रदेश',
  'Maharashtra': 'महाराष्ट्र', 'Gujarat': 'गुजरात', 'Karnataka': 'कर्नाटक',
  'Tamil Nadu': 'तमिलनाडु', 'Andhra Pradesh': 'आंध्र प्रदेश',
  'Telangana': 'तेलंगाना', 'Kerala': 'केरल', 'West Bengal': 'पश्चिम बंगाल',
  'Bihar': 'बिहार', 'Jharkhand': 'झारखंड', 'Odisha': 'ओडिशा',
  'Chhattisgarh': 'छत्तीसगढ़', 'Assam': 'असम',
  'Himachal Pradesh': 'हिमाचल प्रदेश', 'Uttarakhand': 'उत्तराखंड',
  'Jammu and Kashmir': 'जम्मू और कश्मीर', 'Goa': 'गोवा',
  'Delhi': 'दिल्ली', 'Chandigarh': 'चंडीगढ़'
};

const MandiService = {
  // Build the API URL with state/district filters
  buildUrl(stateStr, district, limit = 30) {
    let url = `https://api.data.gov.in/resource/${MANDI_RESOURCE_ID}?api-key=${MANDI_API_KEY}&format=json&limit=${limit}`;
    if (stateStr) url += `&filters[state]=${encodeURIComponent(stateStr)}`;
    if (district) url += `&filters[district]=${encodeURIComponent(district)}`;
    return url;
  },

  // Fetch prices from the API
  async fetchPrices(stateStr, district) {
    // Try with district first for nearby results
    let url = this.buildUrl(stateStr, district, 30);
    try {
      let res = await fetch(url);
      if (!res.ok) throw new Error(`API returned ${res.status}`);
      let data = await res.json();

      // If district gave too few results, retry with state only
      if (data.records && data.records.length < 3 && stateStr) {
        url = this.buildUrl(stateStr, null, 30);
        res = await fetch(url);
        if (res.ok) data = await res.json();
      }

      return data;
    } catch (err) {
      console.error('[MandiService] Fetch error:', err);
      throw err;
    }
  },

  // Parse API response into app-friendly format
  parseResponse(apiData) {
    if (!apiData || !apiData.records || !Array.isArray(apiData.records)) return [];

    return apiData.records.map(rec => {
      const commodity = (rec.commodity || '').trim();
      const variety = (rec.variety || '').trim();
      const market = (rec.market || '').trim();
      const district = (rec.district || '').trim();
      const stateStr = (rec.state || '').trim();
      const minPrice = parseInt(rec.min_price, 10) || 0;
      const maxPrice = parseInt(rec.max_price, 10) || 0;
      const modalPrice = parseInt(rec.modal_price, 10) || 0;
      const arrivalDate = (rec.arrival_date || '').trim();

      // Derive a price change from modal vs min
      const diff = modalPrice - minPrice;
      const up = diff >= 0;
      const absDiff = Math.abs(diff);

      const cropLabel = getEnglishCropName(commodity, variety);
      const cropLabelHi = getHindiCropName(commodity, variety);

      let mRaw = (market || district || '').trim();
      mRaw = mRaw.replace(/\bAPMC\b/gi, '').trim();

      const mandiLabel = mRaw ? `${mRaw} APMC` : 'APMC Mandi';
      const mandiLabelHi = mRaw ? `${mRaw} एपीएमसी मंडी` : 'एपीएमसी मंडी';

      return {
        crop_en: cropLabel,
        crop_hi: cropLabelHi,
        mandi_en: mandiLabel,
        mandi_hi: mandiLabelHi,
        price_en: `₹${modalPrice.toLocaleString('en-IN')} / Qtl`,
        price_hi: `₹${modalPrice.toLocaleString('en-IN')} / क्विंटल`,
        change_en: `${up ? '+' : '-'} ₹${absDiff.toLocaleString('en-IN')} (${up ? '▲' : '▼'})`,
        change_hi: `${up ? '+' : '-'} ₹${absDiff.toLocaleString('en-IN')} (${up ? '▲' : '▼'})`,
        up,
        modal_price: modalPrice,
        min_price: minPrice,
        max_price: maxPrice,
        arrival_date: arrivalDate,
        district,
        state: stateStr,
        commodity: commodity.toLowerCase()
      };
    });
  },

  // Cache helpers
  saveCache(data, timestamp) {
    try {
      localStorage.setItem('khetify_mandi_cache', JSON.stringify({ data, timestamp, location: state.location }));
    } catch (e) { /* quota exceeded — silently ignore */ }
  },

  getCached() {
    try {
      const raw = localStorage.getItem('khetify_mandi_cache');
      return raw ? JSON.parse(raw) : null;
    } catch { return null; }
  }
};

// ─── Fetch & Render Pipeline ─────────────────────────────────────────────────

async function fetchAndRenderMandi() {
  const isHi = state.language === 'hi';

  // Spin refresh button
  const refreshBtn = document.getElementById('mandi-refresh-btn');
  if (refreshBtn) refreshBtn.classList.add('spinning');

  // Show loading state
  state.mandiLoading = true;
  state.mandiError = null;
  renderMandiData();

  // Extract location info
  const ld = state.locationData || {};
  const stateStr = ld.state || '';
  const district = ld.district || ld.city || '';

  // Update location indicator
  const locName = document.getElementById('mandi-location-name');
  if (locName) locName.textContent = state.location || 'your area';

  // Guard: if we're offline, use cache
  if (!navigator.onLine) {
    const cached = MandiService.getCached();
    if (cached && cached.data && cached.data.length > 0) {
      state.mandiData = cached.data;
      state.mandiLastUpdated = cached.timestamp;
      state.mandiLoading = false;
      state.isOffline = true;
      renderMandiData();
      _updateMandiStatusBar();
      return;
    }
    state.mandiLoading = false;
    state.mandiError = isHi ? 'आप ऑफ़लाइन हैं और कोई कैश्ड डेटा उपलब्ध नहीं है।' : 'You are offline and no cached data is available.';
    renderMandiData();
    return;
  }

  try {
    const apiData = await MandiService.fetchPrices(stateStr, district);
    const parsed = MandiService.parseResponse(apiData);

    // Race condition guard
    if (state.locationData !== ld) return;

    state.mandiData = parsed;
    state.mandiLastUpdated = Date.now();
    state.mandiLoading = false;
    state.mandiError = null;
    state.isOffline = false;

    MandiService.saveCache(parsed, state.mandiLastUpdated);
    renderMandiData();
    _updateMandiStatusBar();
  } catch (err) {
    console.error('[fetchAndRenderMandi] Error:', err);

    // Fallback to cache
    const cached = MandiService.getCached();
    if (cached && cached.data && cached.data.length > 0) {
      state.mandiData = cached.data;
      state.mandiLastUpdated = cached.timestamp;
      state.mandiLoading = false;
      state.mandiError = null;
      state.isOffline = true;
      renderMandiData();
      _updateMandiStatusBar();
      return;
    }

    state.mandiLoading = false;
    state.mandiError = isHi ? 'मंडी भाव लोड करने में विफल। पुनः प्रयास करें।' : 'Unable to load market prices. Please try again.';
    renderMandiData();
  }
}

function _updateMandiStatusBar() {
  const isHi = state.language === 'hi';

  const updatedEl = document.getElementById('mandi-last-updated');
  if (updatedEl && state.mandiLastUpdated) {
    const d = new Date(state.mandiLastUpdated);
    const timeStr = d.toLocaleTimeString(isHi ? 'hi-IN' : 'en-IN', { hour: '2-digit', minute: '2-digit' });
    updatedEl.textContent = isHi ? `अंतिम अपडेट: आज, ${timeStr}` : `Last Updated: Today, ${timeStr}`;
    updatedEl.style.display = '';
  }

  const offlineBadge = document.getElementById('mandi-offline-badge');
  if (offlineBadge) {
    offlineBadge.style.display = state.isOffline ? 'inline-flex' : 'none';
    offlineBadge.textContent = isHi ? 'ऑफ़लाइन • कैश्ड डेटा' : 'Offline • Cached Data';
  }
}

// ─── Search & Filter ─────────────────────────────────────────────────────────

function filterMandiData() {
  const input = document.getElementById('mandi-search-input');
  state.mandiSearchQuery = (input ? input.value : '').trim().toLowerCase();
  renderMandiData();
}

function setMandiSort(sortKey, chipEl) {
  state.mandiSortBy = sortKey;
  document.querySelectorAll('.mandi-chip').forEach(c => c.classList.remove('active'));
  if (chipEl) chipEl.classList.add('active');
  renderMandiData();
}

function _getFilteredMandiData() {
  let data = [...state.mandiData];

  // Search filter
  if (state.mandiSearchQuery) {
    const q = state.mandiSearchQuery;
    data = data.filter(item =>
      item.crop_en.toLowerCase().includes(q) ||
      item.crop_hi.includes(q) ||
      item.mandi_en.toLowerCase().includes(q) ||
      item.commodity.includes(q)
    );
  }

  // Sort
  switch (state.mandiSortBy) {
    case 'price-high':
      data.sort((a, b) => b.modal_price - a.modal_price);
      break;
    case 'price-low':
      data.sort((a, b) => a.modal_price - b.modal_price);
      break;
    case 'up':
      data = data.filter(item => item.up);
      break;
    case 'down':
      data = data.filter(item => !item.up);
      break;
  }

  return data;
}

// ─── Auto-refresh & Online/Offline ───────────────────────────────────────────

function startMandiAutoRefresh() {
  if (state.mandiRefreshTimer) clearInterval(state.mandiRefreshTimer);
  state.mandiRefreshTimer = setInterval(() => {
    if (navigator.onLine && document.visibilityState !== 'hidden') {
      fetchAndRenderMandi();
    }
  }, MANDI_REFRESH_MS);
}

function initMandiListeners() {
  window.addEventListener('online', () => {
    state.isOffline = false;
    fetchAndRenderMandi();
    showToast(state.language === 'hi' ? 'ऑनलाइन — मंडी भाव अपडेट हो रहे हैं…' : 'Back online — refreshing market prices…', 'success');
  });

  window.addEventListener('offline', () => {
    state.isOffline = true;
    _updateMandiStatusBar();
    showToast(state.language === 'hi' ? 'आप ऑफ़लाइन हैं। कैश्ड भाव दिखाए जा रहे हैं।' : 'You are offline. Showing cached prices.', 'warning');
  });

  startMandiAutoRefresh();
}

// Comprehensive Multi-Disease Knowledge Base for AI Scanner
const diseaseDatabase = {
  rust: {
    en: {
      disease: 'Yellow Rust (Puccinia striiformis)',
      crop: 'Wheat Crop',
      confidence: '98% AI Match',
      severity: 'High Warning ⚠️',
      cause: 'Fungal spores spread via cool winds and high humidity (10-15°C).',
      organicTreatment: 'Spray Neem oil (5ml/L) + garlic extract solution every 7 days.',
      chemicalControl: 'Apply Propiconazole 25% EC @ 1ml per liter clean water.',
      isHealthy: false
    },
    hi: {
      disease: 'पीला रतुआ (Puccinia striiformis)',
      crop: 'गेहूं की फसल',
      confidence: '98% एआई मिलान',
      severity: 'उच्च चेतावनी ⚠️',
      cause: 'ठंडी हवा और अधिक नमी (10-15°C) से फफूंद के बीजाणु फैलते हैं।',
      organicTreatment: 'नीम तेल (5ml/L) + लहसुन अर्क का मिश्रण हर 7 दिन में छिड़काव करें।',
      chemicalControl: 'प्रोपीकोनाज़ोल 25% EC @ 1ml प्रति लीटर पानी में छिड़काव करें।',
      isHealthy: false
    }
  },
  blight: {
    en: {
      disease: 'Early Blight (Alternaria solani)',
      crop: 'Tomato / Potato Crop',
      confidence: '94% AI Match',
      severity: 'Moderate Warning ⚠️',
      cause: 'Warm weather and frequent rain splashes favor fungal pathogen growth.',
      organicTreatment: 'Apply Copper Fungicide or Trichoderma viride bio-agent @ 5g/L.',
      chemicalControl: 'Spray Mancozeb 75% WP @ 2.5g per liter water.',
      isHealthy: false
    },
    hi: {
      disease: 'अगेती झुलसा (Alternaria solani)',
      crop: 'टमाटर / आलू की फसल',
      confidence: '94% एआई मिलान',
      severity: 'मध्यम चेतावनी ⚠️',
      cause: 'गर्म मौसम और बार-बार बारिश/छींटे से फफूंद रोगजनक फैलता है।',
      organicTreatment: 'कॉपर फफूंदनाशक या ट्राइकोडर्मा विरिडे जैव-एजेंट @ 5g/L लगाएं।',
      chemicalControl: 'मैन्कोज़ेब 75% WP @ 2.5g प्रति लीटर पानी में छिड़काव करें।',
      isHealthy: false
    }
  },
  healthy: {
    en: {
      disease: 'Healthy Crop (No Disease Detected)',
      crop: 'Cotton / Wheat',
      confidence: '99% AI Match',
      severity: 'All Clear ✅',
      cause: 'Vigorous leaf structure with zero pathogen or pest infestation.',
      organicTreatment: 'Maintain current irrigation and organic compost schedule.',
      chemicalControl: 'No chemical spray required. Save your input cost!',
      isHealthy: true
    },
    hi: {
      disease: 'स्वस्थ फसल (कोई रोग नहीं पाया गया)',
      crop: 'कपास / गेहूं',
      confidence: '99% एआई मिलान',
      severity: 'बिल्कुल ठीक ✅',
      cause: 'पत्ती की संरचना मज़बूत है, कोई फफूंद बीजाणु या कीट क्षति नहीं।',
      organicTreatment: 'वर्तमान सिंचाई और जैविक खाद कार्यक्रम जारी रखें।',
      chemicalControl: 'किसी रासायनिक स्प्रे की ज़रूरत नहीं। पैसे बचाएं!',
      isHealthy: true
    }
  },
  powdery: {
    en: {
      disease: 'Powdery Mildew (Erysiphe cichoracearum)',
      crop: 'Cucurbits / Peas / Mustard',
      confidence: '96% AI Match',
      severity: 'Moderate Warning ⚠️',
      cause: 'White powdery spots on leaves caused by dry ambient air and shady foliage.',
      organicTreatment: 'Spray baking soda solution (5g/L) + Neem oil or milk spray (1:9 ratio).',
      chemicalControl: 'Spray Wettable Sulphur 80% WP @ 3g/L or Dinocap @ 1ml/L water.',
      isHealthy: false
    },
    hi: {
      disease: 'चूर्णिल आसिता / सफ़ेद भस्म (Erysiphe cichoracearum)',
      crop: 'मटर / सरसों / कद्दू वर्ग',
      confidence: '96% एआई मिलान',
      severity: 'मध्यम चेतावनी ⚠️',
      cause: 'पत्तियों पर सफ़ेद पाउडर जैसे धब्बे, शुष्क वातावरण व छायादार पत्तों से।',
      organicTreatment: 'बेकिंग सोडा (5g/L) + नीम तेल या दूध घोल (1:9) का छिड़काव करें।',
      chemicalControl: 'घुलनशील गंधक (Wettable Sulphur 80% WP) @ 3g/L पानी में मिलाएं।',
      isHealthy: false
    }
  },
  spot: {
    en: {
      disease: 'Leaf Spot / Cercospora (Cercospora beticola)',
      crop: 'Chilli / Spinach / Cotton',
      confidence: '92% AI Match',
      severity: 'High Warning ⚠️',
      cause: 'Circular spots with dark brown margins spreading in warm wet conditions.',
      organicTreatment: 'Remove infected leaves and spray Sour Milk/Buttermilk (Chaas) @ 10%.',
      chemicalControl: 'Spray Carbendazim 50% WP @ 1g per liter water.',
      isHealthy: false
    },
    hi: {
      disease: 'पर्ण चित्ती रोग (Cercospora Leaf Spot)',
      crop: 'मिर्च / पालक / कपास',
      confidence: '92% एआई मिलान',
      severity: 'उच्च चेतावनी ⚠️',
      cause: 'पत्तियों पर गोल भूरे धब्बे, गर्म व नम जलवायु में तेज़ी से फैलते हैं।',
      organicTreatment: 'संक्रमित पत्ते नष्ट करें और 10% खट्टी छाछ का छिड़काव करें।',
      chemicalControl: 'कार्बेन्डाज़िम 50% WP @ 1g प्रति लीटर पानी में स्प्रे करें।',
      isHealthy: false
    }
  },
  wilt: {
    en: {
      disease: 'Bacterial / Fusarium Wilt (Ralstonia solanacearum)',
      crop: 'Brinjal / Tomato / Gram',
      confidence: '95% AI Match',
      severity: 'Critical Hazard 🚨',
      cause: 'Soil-borne bacteria attacking root xylem vascular vessels causing sudden wilting.',
      organicTreatment: 'Drench soil with Pseudomonas fluorescens @ 10g/L + Trichoderma.',
      chemicalControl: 'Drench Streptocycline @ 0.5g/L + Copper Oxychloride @ 3g/L.',
      isHealthy: false
    },
    hi: {
      disease: 'जीवाणु उकटा / विल्ट रोग (Fusarium Wilt)',
      crop: 'बैंगन / टमाटर / चना',
      confidence: '95% एआई मिलान',
      severity: 'गंभीर चेतावनी 🚨',
      cause: 'मिट्टी से पनपने वाले जीवाणु जड़ों को सुखाकर पौधे को अचानक मुरझा देते हैं।',
      organicTreatment: 'स्यूडोमोनास फ्लोरेसेंस @ 10g/L + ट्राइकोडर्मा से मिट्टी की सिंचाई करें।',
      chemicalControl: 'स्ट्रैप्टोसाइक्लिन @ 0.5g/L + कॉपर ऑक्सीक्लोराइड @ 3g/L जड़ में डालें।',
      isHealthy: false
    }
  }
};

// Centralized Crop Mapping for Auto-Fill
const CROP_MAPPING = {
  '🌾': { en: 'Wheat', hi: 'गेहूं' },
  '🌻': { en: 'Mustard', hi: 'सरसों' },
  '🍅': { en: 'Tomato', hi: 'टमाटर' },
  '🌽': { en: 'Maize', hi: 'मक्का' },
  '🥔': { en: 'Potato', hi: 'आलू' },
  '🪴': { en: 'Cotton', hi: 'कपास' }
};

// UI Translations Dictionary
const i18n = {
  en: {
    title: 'Khetify',
    tagline: 'Smart Farming, Smarter Growth',
    location: state.location,
    locationToday: `${state.location} • Today`,
    weatherSub: 'Partly Cloudy • Humidity 58%',
    sprayIdeal: 'Ideal day to spray (Low wind, clear sky)',
    quickActions: 'Quick Actions',
    scanCrop: 'Scan Leaf',
    askAI: 'Kisan AI',
    mandiRates: 'Mandi Rates',
    calendar: 'Schedule',
    apmcMandi: 'APMC Mandi',
    myCrops: 'My Active Crops',
    addCrop: '+ Add Crop',
    dailyTasks: 'Daily Farming Tasks',
    newTask: '+ New Task',
    scannerTitle: 'AI Crop Health Scanner',
    uploadLeafHeader: 'Upload Leaf Photo',
    dropText: 'Tap to capture leaf photo or upload image',
    uploadNewPhoto: 'Upload New Photo',
    deletePhoto: 'Delete Photo',
    scanHistoryTitle: 'Recent Photo History (Tap to Switch)',
    clearHistory: 'Clear History',
    sampleLeaves: 'Or test with sample leaf:',
    sampleRust: '🌾 Wheat — Yellow Rust',
    sampleBlight: '🍅 Tomato — Early Blight',
    sampleHealthy: '🍃 Healthy Leaf',
    severityLabel: 'Severity Level:',
    causeHeader: 'Cause & Condition',
    organicHeader: 'Organic Treatment',
    chemicalHeader: 'Chemical Control',
    chatTitle: 'Kisan AI Assistant',
    poweredBy: 'Powered by Gemini',
    chatPlaceholder: 'Ask about crops, fertilizer, market rates...',
    weatherTitle: 'Weather & Spray Advisory',
    currentFarmLoc: 'Current Farm Location',
    weatherDetailText: 'Partly Cloudy • Wind 6 km/h SW • Humidity 58%',
    spraySuitability: 'Spray Suitability',
    sprayOptimal: '🟢 Excellent (Green)',
    sprayDesc: 'Low wind, no rain expected in next 48 hours.',
    soilMoisture: 'Soil Moisture',
    soilGood: '💧 62% (Good)',
    soilDesc: 'Next irrigation due in 3 days.',
    forecast7Day: '7-Day Forecast',
    mandiPageTitle: 'APMC Mandi Market Prices',
    pricesNear: 'Prices near',
    farmingIntelligence: 'Farming Insights',
    hourlyForecast: '24-Hour Forecast',
    deleteScheduleTitle: 'Delete Schedule Event',
    deleteSchedulePrompt: 'Are you sure you want to delete this event?',
    calendarPageTitle: 'Smart Farming Calendar',
    calendarMonth: 'July 2026',
    calendarSeason: 'Kharif Season Irrigation & Fertilizer Schedule',
    upcomingEvents: 'Upcoming Schedule',
    profileTitle: 'Farmer Profile & Settings',
    farmSize: state.farmSize,
    farmerNameLabel: 'Farmer Name',
    landSizeLabel: 'Land Area / Farm Size',
    farmSizeSetting: 'Land Area / Farm Size',
    appSettings: 'App Settings',
    languageSetting: 'App Language',
    offlineMode: 'Offline Storage Mode',
    offlineStatus: 'Active (50 Scans Saved)',
    weatherAlerts: 'Weather Alerts',
    alertStatus: 'Active',
    appVersion: 'App Version',
    navHome: 'Home',
    navScan: 'Scan',
    navChat: 'Kisan AI',
    navWeather: 'Weather',
    navProfile: 'Profile',
    changeLocationTitle: 'Change Farm Location',
    textSizeSetting: 'Text Size',
    textSizeDesc: 'Adjust the text size throughout the application for better readability.',
    textSizeSmall: 'Small',
    textSizeDefault: 'Default (Recommended)',
    textSizeLarge: 'Large',
    textSizeXLarge: 'Extra Large',
    deleteTaskTitle: 'Delete Task?',
    deleteTaskConfirm: 'Are you sure you want to permanently delete',
    delete: 'Delete',
    cityVillageLabel: 'Search Farm Location',
    useGps: 'Use My Current Location',
    gpsSearching: 'Locating via GPS...',
    gpsPermissionDenied: 'GPS permission denied. Please search manually.',
    recentLocations: 'Recent Locations',
    savedLocations: 'Saved Locations',
    locationSavedToast: 'Farm location updated successfully!',
    searchError: 'Error searching locations. Please try again.',
    noSearchResults: 'No locations found. Try another search.',
    quickLocationPresets: 'Quick Suggestions',
    addCropTitle: 'Add New Crop',
    cropNameLabel: 'Crop Name & Variety',
    cropIconLabel: 'Select Icon / Emoji',
    growthStageLabel: 'Growth Stage & Days',
    wateringStatusLabel: 'Watering Condition',
    addScheduleTitle: 'Add Farming Schedule',
    scheduleTitleLabel: 'Schedule Event Title',
    scheduleDateLabel: 'Day (Date)',
    scheduleMonthLabel: 'Month',
    scheduleDescLabel: 'Instructions / Note',
    priorityLabel: 'Priority Level',
    priorityNormal: 'Normal Priority',
    priorityUrgent: 'Urgent Priority ⚠️',
    reminderLabel: 'Reminder',
    reminder1day: '1 day before (default)',
    reminder1hour: '1 hour before',
    reminder30min: '30 minutes before',
    reminder15min: '15 minutes before',
    reminderAtTime: 'At time',
    reminder2days: '2 days before',
    reminder1week: '1 week before',
    addScheduleBtn: '+ Add Schedule',
    farmLocationSetting: 'Farm Location',
    changeLocBtn: 'Change Location',
    save: 'Save',
    cancel: 'Cancel',
    mandiSearchPlaceholder: 'Search crops...',
    chipMandiAll: 'All',
    chipMandiHighest: 'Highest ₹',
    chipMandiLowest: 'Lowest ₹',
    chipMandiPriceUp: 'Price ▲',
    chipMandiPriceDown: 'Price ▼',
    apiKeyTitle: 'API Key Configuration',
    apiKeyIntro: 'Enter your Google AI Studio (Gemini) API Key to enable live dynamic AI farming assistance.',
    chatHistoryTitle: 'Conversations',
    newChatBtn: 'New Conversation',
    prompt1: 'Is today good for spraying?',
    prompt2: 'How much urea for wheat?',
    prompt3: 'How to prepare Neem Astra?',
    prompt4: 'Karnal wheat mandi rates',
    welcomeMsg: `Hello Ramesh ji! 🙏 I am your **Khetify Kisan AI** assistant. Ask me anything about crop diseases, fertilizers, spray timing, weather, or market rates for ${state.location}!`,
    wateringMoist: 'Watering: Moist (Good)',
    wateringDry: 'Watering: Needs Irrigation ⚠️',
    addTaskTitle: 'Add New Daily Task',
    taskTitleLabel: 'Task Description',
    taskTimeLabel: 'Task Time',
    taskCategoryLabel: 'Category',
    categoryGeneral: 'General',
    categoryPesticide: 'Pesticide Spray',
    categoryFertilizer: 'Fertilizer Application',
    categoryWater: 'Irrigation / Watering',
    categoryInspect: 'Crop Inspection',
    progressTitle: 'Project Progress Board',
    newTaskBtn: 'New Task',
    searchLabel: 'Search Tasks',
    filterPriorityLabel: 'Priority',
    filterAll: 'All Priority',
    sortLabel: 'Sort By',
    sortDueDate: 'Due Date',
    sortPriority: 'Priority',
    upcomingWorkTitle: 'Upcoming Work',
    pendingWorkTitle: 'Pending Work',
    workDoneTitle: 'Work Done',
    viewAllTasksBtn: 'View All Tasks →',
    navProgress: 'Progress',
    taskDescLabel: 'Short Description / Notes',
    taskDueDateLabel: 'Due / Target Date',
    taskStatusLabel: 'Status',
    taskPriorityLabel: 'Priority Level',
    taskProgressLabel: 'Current Progress',
    statusPlanned: 'Planned (Upcoming)',
    statusPending: 'Pending',
    statusInProgress: 'In Progress',
    statusCompleted: 'Completed (Done)',
    priorityLow: 'Low',
    priorityMedium: 'Medium',
    priorityHigh: 'High',
    priorityCritical: 'Critical ⚠️',
    cropChipWheat: '🌾 Wheat/Paddy',
    cropChipMustard: '🌻 Mustard',
    cropChipTomato: '🍅 Tomato',
    cropChipMaize: '🌽 Maize',
    cropChipPotato: '🥔 Potato',
    cropChipCotton: '🪴 Cotton',
    editCropTitle: 'Edit Crop Details',
    cropNameLabel: 'Crop Name',
    varietyLabel: 'Variety',
    cropIconLabel: 'Select Icon / Emoji',
    growthStageLabel: 'Growth Stage',
    daysSownLabel: 'Days After Sowing',
    wateringStatusLabel: 'Watering Condition',
    healthStatusLabel: 'Health Status',
    fieldLocationLabel: 'Field / Location',
    notesLabel: 'Notes / Observations',
    saveChanges: 'Save Changes',
    confirmDelete: 'Are you sure you want to delete this crop?',
    archiveCrop: 'Archive Crop',
    unarchiveCrop: 'Unarchive Crop',
    toastAddSuccess: 'Crop added successfully!',
    toastEditSuccess: 'Crop updated successfully!',
    toastDeleteSuccess: 'Crop deleted successfully!',
    toastArchiveSuccess: 'Crop archived successfully!',
    toastUnarchiveSuccess: 'Crop unarchived successfully!',
    waterMoist: 'Moist (Good)',
    waterDry: 'Needs Irrigation ⚠️',
    healthHealthy: 'Healthy',
    healthAlert: 'Alert ⚠️',
    healthInfected: 'Infected 🚨',
    cropDetailsTitle: 'Crop Detailed Profile',
    soilMoisture: 'Soil Moisture',
    irrigationHistoryHeader: 'Irrigation History',
    fertilizerScheduleHeader: 'Fertilizer Schedule',
    diseaseAlertsHeader: 'Disease & Pest Alerts',
    lastUpdatedLabel: 'Last Updated',
    close: 'Close',
    editCropBtn: 'Edit Crop',
    filterActive: 'Active Crops',
    filterArchived: 'Archived Crops'
  },
  hi: {
    title: 'खेतीफाई',
    tagline: 'स्मार्ट किसान सहायक',
    location: state.location,
    locationToday: `${state.location} • आज`,
    weatherSub: 'आंशिक बादल • नमी 58%',
    sprayIdeal: 'आज स्प्रे के लिए उत्तम मौसम है (कम हवा, साफ़ आसमान)',
    quickActions: 'त्वरित कार्य',
    scanCrop: 'फसल जांचें',
    askAI: 'किसान AI',
    mandiRates: 'मंडी भाव',
    calendar: 'खेती कैलेंडर',
    apmcMandi: 'APMC मंडी',
    myCrops: 'मेरी सक्रिय फसलें',
    addCrop: '+ फसल जोड़ें',
    dailyTasks: 'आज के खेती कार्य',
    newTask: '+ नया कार्य',
    scannerTitle: 'एआई फसल स्वास्थ्य स्कैनर',
    uploadLeafHeader: 'पत्ती की फोटो अपलोड करें',
    dropText: 'फसल की फोटो खींचें या गैलरी से चुनें',
    uploadNewPhoto: 'नयी फोटो अपलोड करें',
    deletePhoto: 'फोटो हटाएं',
    scanHistoryTitle: 'हालिया फोटो इतिहास (बदलने के लिए टैप करें)',
    clearHistory: 'इतिहास साफ़ करें',
    sampleLeaves: 'या सैंपल पत्ती से जांच करें:',
    sampleRust: '🌾 गेहूं — पीला रतुआ',
    sampleBlight: '🍅 टमाटर — अगेती झुलसा',
    sampleHealthy: '🍃 स्वस्थ पत्ती',
    severityLabel: 'गंभीरता स्तर:',
    causeHeader: 'कारण और स्थिति',
    organicHeader: 'जैविक उपचार (नीम/बायो)',
    chemicalHeader: 'रासायनिक दवाई (स्प्रे)',
    chatTitle: 'किसान एआई सहायक',
    poweredBy: 'Gemini द्वारा संचालित',
    chatPlaceholder: 'अपना खेती संबंधी सवाल लिखें...',
    weatherTitle: 'मौसम और स्प्रे सलाह',
    currentFarmLoc: 'वर्तमान खेत स्थान',
    weatherDetailText: 'आंशिक बादल • हवा 6 km/h दक्षिण-पश्चिम • नमी 58%',
    spraySuitability: 'स्प्रे उपयुक्तता',
    sprayOptimal: '🟢 उत्तम (हरा)',
    sprayDesc: 'कम हवा, अगले 48 घंटे बारिश की संभावना नहीं।',
    soilMoisture: 'मिट्टी की नमी',
    soilGood: '💧 62% (अच्छी)',
    soilDesc: 'अगली सिंचाई 3 दिन बाद।',
    forecast7Day: '7 दिन का पूर्वानुमान',
    mandiPageTitle: 'APMC मंडी बाज़ार भाव',
    pricesNear: 'के पास के मंडी भाव',
    farmingIntelligence: 'खेती संबंधी परामर्श व जानकारी',
    hourlyForecast: '24 घंटे का मौसम पूर्वानुमान',
    deleteScheduleTitle: 'शेड्यूल हटाएं',
    deleteSchedulePrompt: 'क्या आप निश्चित रूप से इस कार्यक्रम को हटाना चाहते हैं?',
    calendarPageTitle: 'स्मार्ट खेती कैलेंडर',
    calendarMonth: 'जुलाई 2026',
    calendarSeason: 'खरीफ सीज़न सिंचाई और खाद कार्यक्रम',
    upcomingEvents: 'आगामी कार्यक्रम',
    profileTitle: 'किसान प्रोफ़ाइल और सेटिंग्स',
    farmSize: state.farmSize,
    farmerNameLabel: 'किसान का नाम',
    landSizeLabel: 'खेत का क्षेत्रफल / ज़मीन',
    farmSizeSetting: 'खेत का क्षेत्रफल / ज़मीन',
    appSettings: 'ऐप सेटिंग्स',
    languageSetting: 'ऐप भाषा (Language)',
    offlineMode: 'ऑफ़लाइन स्टोरेज मोड',
    offlineStatus: 'चालू (50 स्कैन सेव)',
    weatherAlerts: 'मौसम अलर्ट',
    alertStatus: 'सक्रिय',
    appVersion: 'ऐप संस्करण',
    navHome: 'होम',
    navScan: 'स्कैन',
    navChat: 'किसान AI',
    navWeather: 'मौसम',
    navProfile: 'प्रोफ़ाइल',
    changeLocationTitle: 'खेत स्थान बदलें',
    textSizeSetting: 'लिखावट का आकार',
    textSizeDesc: 'बेहतर पठनीयता के लिए पूरे एप्लिकेशन में लिखावट का आकार समायोजित करें।',
    textSizeSmall: 'छोटा',
    textSizeDefault: 'डिफ़ॉल्ट (अनुशंसित)',
    textSizeLarge: 'बड़ा',
    textSizeXLarge: 'अति बड़ा',
    deleteTaskTitle: 'कार्य हटाएं?',
    deleteTaskConfirm: 'क्या आप वाकई स्थायी रूप से हटाना चाहते हैं',
    delete: 'हटाएं',
    cityVillageLabel: 'खेत का स्थान खोजें',
    useGps: 'मेरी वर्तमान स्थिति का उपयोग करें',
    gpsSearching: 'जीपीएस के माध्यम से खोज रहे हैं...',
    gpsPermissionDenied: 'जीपीएस अनुमति अस्वीकार कर दी गई। कृपया मैन्युअल रूप से खोजें।',
    recentLocations: 'हाल के स्थान',
    savedLocations: 'सहेजे गए स्थान',
    locationSavedToast: 'खेत का स्थान सफलतापूर्वक अपडेट किया गया!',
    searchError: 'स्थान खोजने में त्रुटि। कृपया पुन: प्रयास करें।',
    noSearchResults: 'कोई स्थान नहीं मिला। कोई अन्य खोज आज़माएं।',
    quickLocationPresets: 'त्वरित सुझाव',
    addCropTitle: 'नयी फसल जोड़ें',
    cropNameLabel: 'फसल का नाम और किस्म',
    cropIconLabel: 'आइकन / इमौजी चुनें',
    growthStageLabel: 'विकास की स्थिति और दिन',
    wateringStatusLabel: 'सिंचाई की स्थिति',
    addScheduleTitle: 'नया खेती शेड्यूल जोड़ें',
    scheduleTitleLabel: 'कार्यक्रम का नाम',
    scheduleDateLabel: 'तारीख (दिन)',
    scheduleMonthLabel: 'महीना',
    scheduleDescLabel: 'निर्देश / विवरण',
    priorityLabel: 'प्राथमिकता स्तर',
    priorityNormal: 'सामान्य प्राथमिकता',
    priorityUrgent: 'तत्काल प्राथमिकता ⚠️',
    reminderLabel: 'स्मार्ट रिमाइंडर',
    reminder1day: '1 दिन पहले (डिफ़ॉल्ट)',
    reminder1hour: '1 घंटा पहले',
    reminder30min: '30 मिनट पहले',
    reminder15min: '15 मिनट पहले',
    reminderAtTime: 'नियत समय पर',
    reminder2days: '2 दिन पहले',
    reminder1week: '1 सप्ताह पहले',
    addScheduleBtn: '+ शेड्यूल जोड़ें',
    farmLocationSetting: 'खेत स्थान',
    changeLocBtn: 'स्थान बदलें',
    save: 'सहेजें',
    cancel: 'रद्द करें',
    mandiSearchPlaceholder: 'फसलों को खोजें...',
    chipMandiAll: 'सभी',
    chipMandiHighest: 'उच्चतम ₹',
    chipMandiLowest: 'न्यूनतम ₹',
    chipMandiPriceUp: 'कीमत ▲',
    chipMandiPriceDown: 'कीमत ▼',
    apiKeyTitle: 'API कुंजी कॉन्फ़िगरेशन',
    apiKeyIntro: 'लाइव गतिशील AI खेती सहायता को सक्षम करने के लिए अपनी Google AI Studio (Gemini) API कुंजी दर्ज करें।',
    chatHistoryTitle: 'बातचीत का इतिहास',
    newChatBtn: 'नई बातचीत',
    prompt1: 'क्या आज स्प्रे करना सही है?',
    prompt2: 'गेहूं में यूरिया कितना डालें?',
    prompt3: 'नीम अस्त्र कैसे बनाएं?',
    prompt4: 'करनाल गेहूं मंडी भाव',
    welcomeMsg: `नमस्ते रमेश जी! 🙏 मैं आपका **खेतीफाई किसान एआई** सहायक हूँ। ${state.location} के लिए फसल रोग, स्प्रे समय, खाद की मात्रा, या मंडी भाव पूछें!`,
    wateringMoist: 'सिंचाई: नम (उत्तम)',
    wateringDry: 'सिंचाई: पानी की आवश्यकता ⚠️',
    addTaskTitle: 'नया दैनिक कार्य जोड़ें',
    taskTitleLabel: 'कार्य का विवरण',
    taskTimeLabel: 'कार्य का समय',
    taskCategoryLabel: 'श्रेणी',
    categoryGeneral: 'सामान्य',
    categoryPesticide: 'कीटनाशक छिड़काव',
    categoryFertilizer: 'खाद डालना',
    categoryWater: 'सिंचाई / पानी देना',
    categoryInspect: 'फसल निरीक्षण',
    progressTitle: 'परियोजना प्रगति बोर्ड',
    newTaskBtn: 'नया कार्य',
    searchLabel: 'खोजें',
    filterPriorityLabel: 'प्राथमिकता',
    filterAll: 'सभी प्राथमिकता',
    sortLabel: 'क्रमबद्ध करें',
    sortDueDate: 'तारीख',
    sortPriority: 'प्राथमिकता',
    upcomingWorkTitle: 'आगामी कार्य',
    pendingWorkTitle: 'लंबित कार्य',
    workDoneTitle: 'पूर्ण कार्य',
    viewAllTasksBtn: 'सभी कार्य देखें →',
    navProgress: 'प्रगति',
    taskDescLabel: 'संक्षिप्त विवरण / विवरण',
    taskDueDateLabel: 'अंतिम / लक्ष्य तारीख',
    taskStatusLabel: 'स्थिति',
    taskPriorityLabel: 'प्राथमिकता स्तर',
    taskProgressLabel: 'वर्तमान प्रगति',
    statusPlanned: 'नियोजित (आगामी)',
    statusPending: 'लंबित',
    statusInProgress: 'कार्य प्रगति पर',
    statusCompleted: 'पूर्ण',
    priorityLow: 'कम',
    priorityMedium: 'मध्यम',
    priorityHigh: 'उच्च',
    priorityCritical: 'महत्वपूर्ण ⚠️',
    cropChipWheat: '🌾 गेहूं/धान',
    cropChipMustard: '🌻 सरसों',
    cropChipTomato: '🍅 टमाटर',
    cropChipMaize: '🌽 मक्का',
    cropChipPotato: '🥔 आलू',
    cropChipCotton: '🪴 कपास',
    editCropTitle: 'फसल विवरण संपादित करें',
    cropNameLabel: 'फसल का नाम',
    varietyLabel: 'किस्म (वैरायटी)',
    cropIconLabel: 'आइकन / इमौजी चुनें',
    growthStageLabel: 'विकास की स्थिति',
    daysSownLabel: 'बुवाई के दिन',
    wateringStatusLabel: 'सिंचाई की स्थिति',
    healthStatusLabel: 'स्वास्थ्य स्थिति',
    fieldLocationLabel: 'खेत / स्थान',
    notesLabel: 'टिप्पणी / अवलोकन',
    saveChanges: 'विवरण सहेजें',
    confirmDelete: 'क्या आप निश्चित रूप से इस फसल को हटाना चाहते हैं?',
    archiveCrop: 'आर्काइव करें',
    unarchiveCrop: 'आर्काइव से हटाएं',
    toastAddSuccess: 'फसल सफलतापूर्वक जोड़ी गई!',
    toastEditSuccess: 'फसल सफलतापूर्वक अपडेट की गई!',
    toastDeleteSuccess: 'फसल सफलतापूर्वक हटा दी गई!',
    toastArchiveSuccess: 'फसल आर्काइव में डाल दी गई!',
    toastUnarchiveSuccess: 'फसल आर्काइव से निकाल दी गई!',
    waterMoist: 'नम (उत्तम)',
    waterDry: 'सिंचाई की ज़रूरत ⚠️',
    healthHealthy: 'स्वस्थ',
    healthAlert: 'चेतावनी ⚠️',
    healthInfected: 'संक्रमित 🚨',
    cropDetailsTitle: 'फसल का विस्तृत प्रोफ़ाइल',
    soilMoisture: 'मिट्टी की नमी',
    irrigationHistoryHeader: 'सिंचाई का इतिहास',
    fertilizerScheduleHeader: 'खाद देने की समय सारिणी',
    diseaseAlertsHeader: 'रोग और कीट अलर्ट',
    lastUpdatedLabel: 'अंतिम अपडेट',
    close: 'बंद करें',
    editCropBtn: 'विवरण बदलें',
    filterActive: 'सक्रिय फसलें',
    filterArchived: 'आर्काइव फसलें'
  }
};

// ==========================================
// Indian Locations Coordinates Database
// ==========================================
const INDIAN_LOCATIONS = [
  // Presets / Major Ag Districts
  { name: 'Karnal, Haryana', name_hi: 'करनाल, हरियाणा', lat: 29.6857, lon: 76.9905, aliases: ['karnal', 'karnal, hr'] },
  { name: 'Ludhiana, Punjab', name_hi: 'लुधियाना, पंजाब', lat: 30.9010, lon: 75.8573, aliases: ['ludhiana', 'ludhiana, pb'] },
  { name: 'Jaipur, Rajasthan', name_hi: 'जयपुर, राजस्थान', lat: 26.9124, lon: 75.7873, aliases: ['jaipur', 'jaipur, rj'] },
  { name: 'Indore, Madhya Pradesh', name_hi: 'इंदौर, मध्य प्रदेश', lat: 22.7196, lon: 75.8577, aliases: ['indore', 'indore, mp'] },
  { name: 'Nashik, Maharashtra', name_hi: 'नासिक, महाराष्ट्र', lat: 19.9975, lon: 73.7898, aliases: ['nashik', 'nashik, mh'] },
  
  // UTs / City States
  { name: 'Delhi', name_hi: 'दिल्ली', lat: 28.6139, lon: 77.2090, aliases: ['delhi', 'new delhi', 'nct of delhi', 'delhi city'] },
  { name: 'Chandigarh', name_hi: 'चंडीगढ़', lat: 30.7333, lon: 76.7794, aliases: ['chandigarh'] },
  { name: 'Jammu and Kashmir', name_hi: 'जम्मू और कश्मीर', lat: 33.7780, lon: 76.5762, aliases: ['jammu', 'kashmir', 'j&k', 'j and k'] },
  { name: 'Ladakh', name_hi: 'लद्दाख', lat: 34.1526, lon: 77.5771, aliases: ['ladakh', 'leh'] },
  { name: 'Puducherry', name_hi: 'पुडुचेरी', lat: 11.9416, lon: 79.8083, aliases: ['puducherry', 'pondicherry'] },
  { name: 'Andaman and Nicobar Islands', name_hi: 'अंडमान और निकोबार द्वीप समूह', lat: 11.7401, lon: 92.6586, aliases: ['andaman', 'nicobar', 'port blair'] },
  { name: 'Lakshadweep', name_hi: 'लक्षद्वीप', lat: 10.5726, lon: 72.6417, aliases: ['lakshadweep', 'kavaratti'] },
  { name: 'Dadra and Nagar Haveli and Daman and Diu', name_hi: 'दादरा और नगर हवेली और दमन और दीव', lat: 20.3974, lon: 72.8328, aliases: ['daman and diu', 'daman', 'diu', 'dadra', 'nagar haveli', 'daman & diu', 'dadra & nagar haveli'] },

  // States
  { name: 'Andhra Pradesh', name_hi: 'आंध्र प्रदेश', lat: 15.9129, lon: 79.7400, aliases: ['andhra', 'ap'] },
  { name: 'Arunachal Pradesh', name_hi: 'अरुणाचल प्रदेश', lat: 28.2180, lon: 94.7278, aliases: ['arunachal'] },
  { name: 'Assam', name_hi: 'असम', lat: 26.2006, lon: 92.9376, aliases: ['assam'] },
  { name: 'Bihar', name_hi: 'बिहार', lat: 25.0961, lon: 85.3131, aliases: ['bihar'] },
  { name: 'Chhattisgarh', name_hi: 'छत्तीसगढ़', lat: 21.2787, lon: 81.8661, aliases: ['chhattisgarh', 'cg'] },
  { name: 'Goa', name_hi: 'गोवा', lat: 15.2993, lon: 74.1240, aliases: ['goa'] },
  { name: 'Gujarat', name_hi: 'गुजरात', lat: 22.2587, lon: 71.1924, aliases: ['gujarat', 'gj'] },
  { name: 'Haryana', name_hi: 'हरियाणा', lat: 29.0588, lon: 76.0856, aliases: ['haryana', 'hr'] },
  { name: 'Himachal Pradesh', name_hi: 'हिमाचल प्रदेश', lat: 31.1048, lon: 77.1734, aliases: ['himachal', 'hp'] },
  { name: 'Jharkhand', name_hi: 'झारखंड', lat: 23.6102, lon: 85.2799, aliases: ['jharkhand', 'jh'] },
  { name: 'Karnataka', name_hi: 'कर्नाटक', lat: 15.3173, lon: 75.7139, aliases: ['karnataka', 'ka'] },
  { name: 'Kerala', name_hi: 'केरल', lat: 10.8505, lon: 76.2711, aliases: ['kerala', 'kl'] },
  { name: 'Madhya Pradesh', name_hi: 'मध्य प्रदेश', lat: 22.9734, lon: 78.6569, aliases: ['madhya pradesh', 'mp'] },
  { name: 'Maharashtra', name_hi: 'महाराष्ट्र', lat: 19.7515, lon: 75.7139, aliases: ['maharashtra', 'mh'] },
  { name: 'Manipur', name_hi: 'मणिपुर', lat: 24.6637, lon: 93.9063, aliases: ['manipur'] },
  { name: 'Meghalaya', name_hi: 'मेघालय', lat: 25.4670, lon: 91.3662, aliases: ['meghalaya'] },
  { name: 'Mizoram', name_hi: 'मिजोरम', lat: 23.1645, lon: 92.9376, aliases: ['mizoram'] },
  { name: 'Nagaland', name_hi: 'नागालैंड', lat: 26.1584, lon: 94.5624, aliases: ['nagaland'] },
  { name: 'Odisha', name_hi: 'ओडिशा', lat: 20.9517, lon: 85.0985, aliases: ['odisha', 'orissa', 'od'] },
  { name: 'Punjab', name_hi: 'पंजाब', lat: 31.1471, lon: 75.3412, aliases: ['punjab', 'pb'] },
  { name: 'Rajasthan', name_hi: 'राजस्थान', lat: 27.0238, lon: 74.2179, aliases: ['rajasthan', 'rj'] },
  { name: 'Sikkim', name_hi: 'सिक्किम', lat: 27.5330, lon: 88.5122, aliases: ['sikkim'] },
  { name: 'Tamil Nadu', name_hi: 'तमिलनाडु', lat: 11.1271, lon: 78.6569, aliases: ['tamil nadu', 'tn'] },
  { name: 'Telangana', name_hi: 'तेलंगाना', lat: 18.1124, lon: 79.0193, aliases: ['telangana', 'ts'] },
  { name: 'Tripura', name_hi: 'त्रिपुरा', lat: 23.9408, lon: 91.9882, aliases: ['tripura'] },
  { name: 'Uttar Pradesh', name_hi: 'उत्तर प्रदेश', lat: 26.8467, lon: 80.9462, aliases: ['uttar pradesh', 'up'] },
  { name: 'Uttarakhand', name_hi: 'उत्तराखंड', lat: 30.0668, lon: 79.0193, aliases: ['uttarakhand', 'uk', 'uttaranchal'] },
  { name: 'West Bengal', name_hi: 'पश्चिम बंगाल', lat: 22.9868, lon: 87.8550, aliases: ['west bengal', 'wb', 'bengal'] },

  // Key Cities in Maharashtra
  { name: 'Mumbai, Maharashtra', name_hi: 'मुंबई, महाराष्ट्र', lat: 19.0760, lon: 72.8777, aliases: ['mumbai', 'bombay'] },
  { name: 'Pune, Maharashtra', name_hi: 'पुणे, महाराष्ट्र', lat: 18.5204, lon: 73.8567, aliases: ['pune', 'poona'] },
  { name: 'Nagpur, Maharashtra', name_hi: 'नागपुर, महाराष्ट्र', lat: 21.1458, lon: 79.0882, aliases: ['nagpur'] },
  { name: 'Thane, Maharashtra', name_hi: 'ठाणे, महाराष्ट्र', lat: 19.2183, lon: 72.9781, aliases: ['thane'] },
  { name: 'Pimpri-Chinchwad, Maharashtra', name_hi: 'पिंपरी-चिंचवड़, महाराष्ट्र', lat: 18.6298, lon: 73.7997, aliases: ['pimpri', 'chinchwad'] },
  { name: 'Kalyan-Dombivli, Maharashtra', name_hi: 'कल्याण-डोंबिवली, महाराष्ट्र', lat: 19.2354, lon: 73.1296, aliases: ['kalyan', 'dombivli'] },
  { name: 'Vasai-Virar, Maharashtra', name_hi: 'वसई-virar, महाराष्ट्र', lat: 19.3913, lon: 72.8397, aliases: ['vasai', 'virar'] },
  { name: 'Aurangabad, Maharashtra', name_hi: 'औरंगाबाद, महाराष्ट्र', lat: 19.8762, lon: 75.3433, aliases: ['aurangabad'] },
  { name: 'Navi Mumbai, Maharashtra', name_hi: 'नवी मुंबई, महाराष्ट्र', lat: 19.0330, lon: 73.0297, aliases: ['navi mumbai'] },
  { name: 'Solapur, Maharashtra', name_hi: 'सोलापुर, महाराष्ट्र', lat: 17.6599, lon: 75.9064, aliases: ['solapur'] },
  { name: 'Bhiwandi, Maharashtra', name_hi: 'भिवंडी, महाराष्ट्र', lat: 19.2952, lon: 73.0482, aliases: ['bhiwandi'] },
  { name: 'Amravati, Maharashtra', name_hi: 'अमरावती, महाराष्ट्र', lat: 20.9374, lon: 77.7796, aliases: ['amravati'] },
  { name: 'Nanded, Maharashtra', name_hi: 'नांदेड, महाराष्ट्र', lat: 19.1383, lon: 77.3210, aliases: ['nanded'] },
  { name: 'Kolhapur, Maharashtra', name_hi: 'कोल्हापुर, महाराष्ट्र', lat: 16.7050, lon: 74.2433, aliases: ['kolhapur'] },
  { name: 'Akola, Maharashtra', name_hi: 'अकोला, महाराष्ट्र', lat: 20.7002, lon: 77.0082, aliases: ['akola'] },
  { name: 'Malegaon, Maharashtra', name_hi: 'मालेगांव, महाराष्ट्र', lat: 20.5517, lon: 74.5297, aliases: ['malegaon'] },

  // Key Cities in Punjab & Haryana & Himachal
  { name: 'Ludhiana, Punjab', name_hi: 'लुधियाना, पंजाब', lat: 30.9010, lon: 75.8573, aliases: ['ludhiana'] },
  { name: 'Amritsar, Punjab', name_hi: 'अमृतसर, पंजाब', lat: 31.6340, lon: 74.8723, aliases: ['amritsar'] },
  { name: 'Jalandhar, Punjab', name_hi: 'जालंधर, पंजाब', lat: 31.3260, lon: 75.5762, aliases: ['jalandhar'] },
  { name: 'Patiala, Punjab', name_hi: 'पटियाला, पंजाब', lat: 30.3398, lon: 76.3869, aliases: ['patiala'] },
  { name: 'Bathinda, Punjab', name_hi: 'बठिंडा, पंजाब', lat: 30.2110, lon: 74.9455, aliases: ['bathinda'] },
  { name: 'Pathankot, Punjab', name_hi: 'पठानकोट, पंजाब', lat: 32.2659, lon: 75.6464, aliases: ['pathankot'] },
  { name: 'Karnal, Haryana', name_hi: 'करनाल, हरियाणा', lat: 29.6857, lon: 76.9905, aliases: ['karnal'] },
  { name: 'Gurgaon, Haryana', name_hi: 'गुड़गांव, हरियाणा', lat: 28.4595, lon: 77.0266, aliases: ['gurgaon', 'gurugram', 'gurugram city', 'gurgaon city'] },
  { name: 'Faridabad, Haryana', name_hi: 'फरीदाबाद, हरियाणा', lat: 28.4089, lon: 77.3178, aliases: ['faridabad'] },
  { name: 'Rohtak, Haryana', name_hi: 'रोहतक, हरियाणा', lat: 28.8955, lon: 76.6066, aliases: ['rohtak'] },
  { name: 'Hisar, Haryana', name_hi: 'हिसार, हरियाणा', lat: 29.1492, lon: 75.7217, aliases: ['hisar'] },
  { name: 'Panipat, Haryana', name_hi: 'पानीपत, हरियाणा', lat: 29.3909, lon: 76.9635, aliases: ['panipat'] },
  { name: 'Sonipat, Haryana', name_hi: 'सोनीपत, हरियाणा', lat: 28.9931, lon: 77.0151, aliases: ['sonipat'] },
  { name: 'Ambala, Haryana', name_hi: 'अंबाला, हरियाणा', lat: 30.3782, lon: 76.7767, aliases: ['ambala'] },
  { name: 'Shimla, Himachal Pradesh', name_hi: 'शिमला, हिमाचल प्रदेश', lat: 31.1048, lon: 77.1734, aliases: ['shimla'] },

  // Key Cities in Uttar Pradesh & Uttarakhand
  { name: 'Kanpur, Uttar Pradesh', name_hi: 'कानपुर, उत्तर प्रदेश', lat: 26.4499, lon: 80.3319, aliases: ['kanpur'] },
  { name: 'Lucknow, Uttar Pradesh', name_hi: 'लखनऊ, उत्तर प्रदेश', lat: 26.8467, lon: 80.9462, aliases: ['lucknow'] },
  { name: 'Ghaziabad, Uttar Pradesh', name_hi: 'गाजियाबाद, उत्तर प्रदेश', lat: 28.6692, lon: 77.4538, aliases: ['ghaziabad'] },
  { name: 'Agra, Uttar Pradesh', name_hi: 'आगरा, उत्तर प्रदेश', lat: 27.1767, lon: 78.0081, aliases: ['agra'] },
  { name: 'Meerut, Uttar Pradesh', name_hi: 'मेरठ, उत्तर प्रदेश', lat: 28.9845, lon: 77.7064, aliases: ['meerut'] },
  { name: 'Varanasi, Uttar Pradesh', name_hi: 'वाराणसी, उत्तर प्रदेश', lat: 25.3176, lon: 82.9739, aliases: ['varanasi', 'banaras', 'kashi'] },
  { name: 'Allahabad, Uttar Pradesh', name_hi: 'इलाहाबाद, उत्तर प्रदेश', lat: 25.4358, lon: 81.8463, aliases: ['allahabad', 'prayagraj'] },
  { name: 'Bareilly, Uttar Pradesh', name_hi: 'बरेली, उत्तर प्रदेश', lat: 28.3670, lon: 79.4304, aliases: ['bareilly'] },
  { name: 'Moradabad, Uttar Pradesh', name_hi: 'मुरादाबाद, उत्तर प्रदेश', lat: 28.8386, lon: 79.0266, aliases: ['moradabad'] },
  { name: 'Aligarh, Uttar Pradesh', name_hi: 'अलीगढ़, उत्तर प्रदेश', lat: 27.8974, lon: 78.0880, aliases: ['aligarh'] },
  { name: 'Noida, Uttar Pradesh', name_hi: 'नोएडा, उत्तर प्रदेश', lat: 28.5355, lon: 77.3910, aliases: ['noida'] },
  { name: 'Gorakhpur, Uttar Pradesh', name_hi: 'गोरखपुर, उत्तर प्रदेश', lat: 26.7606, lon: 83.3731, aliases: ['gorakhpur'] },
  { name: 'Jhansi, Uttar Pradesh', name_hi: 'झांसी, उत्तर प्रदेश', lat: 25.4484, lon: 78.5685, aliases: ['jhansi'] },
  { name: 'Dehradun, Uttarakhand', name_hi: 'देहरादून, उत्तराखंड', lat: 30.3165, lon: 78.0322, aliases: ['dehradun'] },

  // Key Cities in Gujarat & Rajasthan & MP
  { name: 'Ahmedabad, Gujarat', name_hi: 'अहमदाबाद, गुजरात', lat: 23.0225, lon: 72.5714, aliases: ['ahmedabad'] },
  { name: 'Surat, Gujarat', name_hi: 'सूरत, गुजरात', lat: 21.1702, lon: 72.8311, aliases: ['surat'] },
  { name: 'Vadodara, Gujarat', name_hi: 'वडोदरा, गुजरात', lat: 22.3072, lon: 73.1812, aliases: ['vadodara', 'baroda'] },
  { name: 'Rajkot, Gujarat', name_hi: 'राजकोट, गुजरात', lat: 22.3039, lon: 70.8022, aliases: ['rajkot'] },
  { name: 'Bhavnagar, Gujarat', name_hi: 'भावनगर, गुजरात', lat: 21.7645, lon: 72.1519, aliases: ['bhavnagar'] },
  { name: 'Jamnagar, Gujarat', name_hi: 'जामनगर, गुजरात', lat: 22.4707, lon: 70.0577, aliases: ['jamnagar'] },
  { name: 'Jaipur, Rajasthan', name_hi: 'जयपुर, राजस्थान', lat: 26.9124, lon: 75.7873, aliases: ['jaipur'] },
  { name: 'Jodhpur, Rajasthan', name_hi: 'जोधपुर, राजस्थान', lat: 26.2389, lon: 73.0243, aliases: ['jodhpur'] },
  { name: 'Kota, Rajasthan', name_hi: 'कोटा, राजस्थान', lat: 25.2138, lon: 75.8648, aliases: ['kota'] },
  { name: 'Bikaner, Rajasthan', name_hi: 'बीकानेर, राजस्थान', lat: 28.0229, lon: 73.3119, aliases: ['bikaner'] },
  { name: 'Udaipur, Rajasthan', name_hi: 'उदयपुर, राजस्थान', lat: 24.5854, lon: 73.7125, aliases: ['udaipur'] },
  { name: 'Ajmer, Rajasthan', name_hi: 'अजमेर, राजस्थान', lat: 26.4499, lon: 74.6399, aliases: ['ajmer'] },
  { name: 'Jaisalmer, Rajasthan', name_hi: 'जैसलमेर, राजस्थान', lat: 26.9157, lon: 70.9083, aliases: ['jaisalmer'] },
  { name: 'Indore, Madhya Pradesh', name_hi: 'इंदौर, मध्य प्रदेश', lat: 22.7196, lon: 75.8577, aliases: ['indore'] },
  { name: 'Bhopal, Madhya Pradesh', name_hi: 'भोपाल, मध्य प्रदेश', lat: 23.2599, lon: 77.4126, aliases: ['bhopal'] },
  { name: 'Gwalior, Madhya Pradesh', name_hi: 'ग्वालियर, मध्य प्रदेश', lat: 26.2183, lon: 78.1828, aliases: ['gwalior'] },
  { name: 'Jabalpur, Madhya Pradesh', name_hi: 'जबलपुर, मध्य प्रदेश', lat: 23.1815, lon: 79.9864, aliases: ['jabalpur'] },
  { name: 'Ujjain, Madhya Pradesh', name_hi: 'उज्जैन, मध्य प्रदेश', lat: 23.1760, lon: 75.7885, aliases: ['ujjain'] },

  // Key Cities in South India & East India
  { name: 'Bengaluru, Karnataka', name_hi: 'बेंगलुरु, कर्नाटक', lat: 12.9716, lon: 77.5946, aliases: ['bengaluru', 'bangalore'] },
  { name: 'Mysore, Karnataka', name_hi: 'मैसूर, कर्नाटक', lat: 12.2958, lon: 76.6394, aliases: ['mysore', 'mysuru'] },
  { name: 'Hubli-Dharwad, Karnataka', name_hi: 'हुबली-धारवाड़, कर्नाटक', lat: 15.3647, lon: 75.1240, aliases: ['hubli', 'dharwad'] },
  { name: 'Mangalore, Karnataka', name_hi: 'मंगलूर, कर्नाटक', lat: 12.9141, lon: 74.8560, aliases: ['mangalore', 'mangaluru'] },
  { name: 'Belgaum, Karnataka', name_hi: 'बेलगाम, कर्नाटक', lat: 15.8497, lon: 74.4977, aliases: ['belgaum', 'belagavi'] },
  { name: 'Chennai, Tamil Nadu', name_hi: 'चेन्नई, तमिलनाडु', lat: 13.0827, lon: 80.2707, aliases: ['chennai', 'madras'] },
  { name: 'Coimbatore, Tamil Nadu', name_hi: 'कोयंबटूर, तमिलनाडु', lat: 11.0168, lon: 76.9558, aliases: ['coimbatore'] },
  { name: 'Madurai, Tamil Nadu', name_hi: 'मदुरै, तमिलनाडु', lat: 9.9252, lon: 78.1198, aliases: ['madurai'] },
  { name: 'Salem, Tamil Nadu', name_hi: 'सेलम, तमिलनाडु', lat: 11.6643, lon: 78.1460, aliases: ['salem'] },
  { name: 'Tiruppur, Tamil Nadu', name_hi: 'तिरुपुर, तमिलनाडु', lat: 11.1085, lon: 77.3411, aliases: ['tiruppur'] },
  { name: 'Tirunelveli, Tamil Nadu', name_hi: 'तिरुनेलवेली, तमिलनाडु', lat: 8.7139, lon: 77.7567, aliases: ['tirunelveli'] },
  { name: 'Hyderabad, Telangana', name_hi: 'हैदराबाद, तेलंगाना', lat: 17.3850, lon: 78.4867, aliases: ['hyderabad'] },
  { name: 'Warangal, Telangana', name_hi: 'वारंगल, तेलंगाना', lat: 17.9784, lon: 79.5941, aliases: ['warangal'] },
  { name: 'Visakhapatnam, Andhra Pradesh', name_hi: 'विशाखापत्तनम, आंध्र प्रदेश', lat: 17.6868, lon: 83.2185, aliases: ['vizag', 'visakhapatnam'] },
  { name: 'Vijayawada, Andhra Pradesh', name_hi: 'विजयवाड़ा, आंध्र प्रदेश', lat: 16.5062, lon: 80.6480, aliases: ['vijayawada'] },
  { name: 'Guntur, Andhra Pradesh', name_hi: 'गुंन्तर, आंध्र प्रदेश', lat: 16.3067, lon: 80.4365, aliases: ['guntur'] },
  { name: 'Nellore, Andhra Pradesh', name_hi: 'नेलोर, आंध्र प्रदेश', lat: 14.4426, lon: 79.9864, aliases: ['nellore'] },
  { name: 'Kochi, Kerala', name_hi: 'कोच्चि, केरल', lat: 9.9312, lon: 76.2673, aliases: ['kochi', 'cochin'] },
  { name: 'Trivandrum, Kerala', name_hi: 'त्रिवेंद्रम, केरल', lat: 8.5241, lon: 76.9366, aliases: ['trivandrum', 'thiruvananthapuram'] },
  { name: 'Patna, Bihar', name_hi: 'पटना, बिहार', lat: 25.5941, lon: 85.1376, aliases: ['patna'] },
  { name: 'Gaya, Bihar', name_hi: 'गया, बिहार', lat: 24.7955, lon: 84.9994, aliases: ['gaya'] },
  { name: 'Ranchi, Jharkhand', name_hi: 'रांची, झारखंड', lat: 23.3441, lon: 85.3096, aliases: ['ranchi'] },
  { name: 'Jamshedpur, Jharkhand', name_hi: 'जमशेदपुर, झारखंड', lat: 22.8046, lon: 86.2029, aliases: ['jamshedpur', 'tatanagar'] },
  { name: 'Dhanbad, Jharkhand', name_hi: 'धनबाद, झारखंड', lat: 23.7957, lon: 86.4304, aliases: ['dhanbad'] },
  { name: 'Raipur, Chhattisgarh', name_hi: 'रायपुर, छत्तीसगढ़', lat: 21.2514, lon: 81.6296, aliases: ['raipur'] },
  { name: 'Bhilai, Chhattisgarh', name_hi: 'भिलाई, छत्तीसगढ़', lat: 21.1938, lon: 81.3509, aliases: ['bhilai'] },
  { name: 'Bhubaneswar, Odisha', name_hi: 'भुवनेश्वर, ओडिशा', lat: 20.2961, lon: 85.8245, aliases: ['bhubaneswar'] },
  { name: 'Cuttack, Odisha', name_hi: 'कटक, ओडिशा', lat: 20.4625, lon: 85.8830, aliases: ['cuttack'] },
  { name: 'Kolkata, West Bengal', name_hi: 'कोलकाता, पश्चिम बंगाल', lat: 22.5726, lon: 88.3639, aliases: ['kolkata', 'calcutta'] },
  { name: 'Howrah, West Bengal', name_hi: 'हावड़ा, पश्चिम बंगाल', lat: 22.5958, lon: 88.2636, aliases: ['howrah'] },
  { name: 'Durgapur, West Bengal', name_hi: 'दुर्गापुर, पश्चिम बंगाल', lat: 23.5204, lon: 87.3119, aliases: ['durgapur'] },
  { name: 'Asansol, West Bengal', name_hi: 'आसनसोल, पश्चिम बंगाल', lat: 23.6740, lon: 86.9521, aliases: ['asansol'] },
  { name: 'Guwahati, Assam', name_hi: 'गुवाहाटी, असम', lat: 26.1445, lon: 91.7362, aliases: ['guwahati'] }
];

// Levenshtein distance algorithm helper
function calculateLevenshteinDistance(a, b) {
  const matrix = [];
  for (let i = 0; i <= b.length; i++) {
    matrix[i] = [i];
  }
  for (let j = 0; j <= a.length; j++) {
    matrix[0][j] = j;
  }
  for (let i = 1; i <= b.length; i++) {
    for (let j = 1; j <= a.length; j++) {
      if (b.charAt(i - 1) === a.charAt(j - 1)) {
        matrix[i][j] = matrix[i - 1][j - 1];
      } else {
        matrix[i][j] = Math.min(
          matrix[i - 1][j - 1] + 1, // substitution
          Math.min(
            matrix[i][j - 1] + 1, // insertion
            matrix[i - 1][j] + 1  // deletion
          )
        );
      }
    }
  }
  return matrix[b.length][a.length];
}

// Calculate similarity score between two strings (0.0 to 1.0)
function getMatchScore(s1, locObj, isHi) {
  s1 = s1.toLowerCase().trim();
  let s2 = '';
  
  if (typeof locObj === 'string') {
    s2 = locObj.toLowerCase().trim();
    locObj = null;
  } else {
    s2 = (isHi ? locObj.name_hi : locObj.name).toLowerCase().trim();
  }
  
  if (s1 === s2) return 1.0;

  // Check aliases
  if (locObj && locObj.aliases) {
    for (const alias of locObj.aliases) {
      const lowerAlias = alias.toLowerCase().trim();
      if (s1 === lowerAlias) return 1.0;
      if (lowerAlias.includes(s1) || s1.includes(lowerAlias)) {
        return Math.min(s1.length, lowerAlias.length) / Math.max(s1.length, lowerAlias.length) * 0.95;
      }
    }
  }

  // Split s2 by comma to check city part separately
  const s2Parts = s2.split(',');
  const cityPart = s2Parts[0].trim();

  // If the user's input matches the city part exactly, it's a perfect match
  if (s1 === cityPart) return 1.0;

  // Substring check
  if (s2.includes(s1) || s1.includes(s2)) {
    const subScore = Math.min(s1.length, s2.length) / Math.max(s1.length, s2.length) * 0.9;
    if (cityPart.includes(s1) || s1.includes(cityPart)) {
      const citySubScore = Math.min(s1.length, cityPart.length) / Math.max(s1.length, cityPart.length) * 0.95;
      return Math.max(subScore, citySubScore);
    }
    return subScore;
  }

  // Levenshtein distance
  const distance = calculateLevenshteinDistance(s1, s2);
  const maxLength = Math.max(s1.length, s2.length);
  const score = (maxLength - distance) / maxLength;

  // Also check Levenshtein distance with the city part
  const cityDistance = calculateLevenshteinDistance(s1, cityPart);
  const cityMaxLength = Math.max(s1.length, cityPart.length);
  const cityScore = (cityMaxLength - cityDistance) / cityMaxLength;

  return Math.max(score, cityScore);
}

// Autocorrect function using local database
function getAutocorrectedLocation(rawLocation) {
  let bestMatch = null;
  let bestScore = -1;
  for (const loc of INDIAN_LOCATIONS) {
    const scoreEn = getMatchScore(rawLocation, loc, false);
    const scoreHi = getMatchScore(rawLocation, loc, true);
    const maxScore = Math.max(scoreEn, scoreHi);
    if (maxScore > bestScore) {
      bestScore = maxScore;
      bestMatch = loc;
    }
  }
  if (bestMatch && bestScore >= 0.35) {
    return bestMatch;
  }
  // Default to Delhi if no match found
  return {
    name: 'Delhi',
    name_hi: 'दिल्ली',
    lat: 28.6139,
    lon: 77.2090
  };
}

// Async online fallback geocoding using Open-Meteo Geocoding API
async function geocodeLocation(name) {
  try {
    const url = `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(name)}&count=1&language=en&format=json`;
    const res = await fetch(url);
    if (!res.ok) throw new Error('Geocoding failed');
    const data = await res.json();
    if (data.results && data.results.length > 0) {
      const result = data.results[0];
      return {
        name: result.name + (result.admin1 ? `, ${result.admin1}` : ''),
        name_hi: result.name + (result.admin1 ? `, ${result.admin1}` : ''),
        lat: result.latitude,
        lon: result.longitude
      };
    }
  } catch (err) {
    console.error('Geocoding error:', err);
  }
  return null;
}

// Map WMO weather codes to conditions and icons
function getWeatherDetailsByCode(code) {
  if (code === 0) {
    return {
      icon: '☀️',
      cond_en: 'Clear Sky & Sunny',
      cond_hi: 'साफ़ आसमान और धूप',
      sprayVal_en: '🟢 Excellent (Green)',
      sprayVal_hi: '🟢 उत्तम (हरा)',
      sprayDesc_en: 'Clear sky, low wind speed ideal for foliar spray.',
      sprayDesc_hi: 'साफ़ आसमान, कम हवा की गति पत्तियों पर छिड़काव के लिए उत्तम.',
      moistureVal_en: '💧 58% (Moderate)',
      moistureVal_hi: '💧 58% (मध्यम)',
      moistureDesc_en: 'Irrigation recommended in 2 days.',
      moistureDesc_hi: '2 दिन में सिंचाई की सलाह दी जाती है.'
    };
  } else if (code >= 1 && code <= 3) {
    return {
      icon: '🌤️',
      cond_en: 'Partly Cloudy',
      cond_hi: 'आंशिक बादल',
      sprayVal_en: '🟢 Excellent (Green)',
      sprayVal_hi: '🟢 उत्तम (हरा)',
      sprayDesc_en: 'Low wind, no rain expected in next 48 hours.',
      sprayDesc_hi: 'कम हवा, अगले 48 घंटे बारिश की संभावना नहीं.',
      moistureVal_en: '💧 64% (Good)',
      moistureVal_hi: '💧 64% (अच्छी)',
      moistureDesc_en: 'Next irrigation due in 3-4 days.',
      moistureDesc_hi: 'अगली सिंचाई 3-4 दिन बाद.'
    };
  } else if (code === 45 || code === 48) {
    return {
      icon: '🌫️',
      cond_en: 'Foggy Weather',
      cond_hi: 'कोहरा और धुंध',
      sprayVal_en: '🟡 Moderate (Caution)',
      sprayVal_hi: '🟡 मध्यम (सावधानी)',
      sprayDesc_en: 'Poor visibility, spray in afternoon when fog clears.',
      sprayDesc_hi: 'कम दृश्यता, कोहरा साफ होने पर दोपहर में छिड़काव करें.',
      moistureVal_en: '💧 75% (High)',
      moistureVal_hi: '💧 75% (अधिक)',
      moistureDesc_en: 'Soil moisture is high, hold irrigation.',
      moistureDesc_hi: 'मिट्टी की नमी अधिक है, सिंचाई रोकें.'
    };
  } else if (code >= 51 && code <= 55) {
    return {
      icon: '🌧️',
      cond_en: 'Light Drizzle',
      cond_hi: 'बूंदाबांदी',
      sprayVal_en: '🟡 Moderate (Caution)',
      sprayVal_hi: '🟡 मध्यम (सावधानी)',
      sprayDesc_en: 'Light drizzle. Avoid foliar spray if rain intensifies.',
      sprayDesc_hi: 'हल्की बूंदाबांदी. बारिश तेज होने पर छिड़काव से बचें.',
      moistureVal_en: '💧 78% (Wet)',
      moistureVal_hi: '💧 78% (ग़ीली)',
      moistureDesc_en: 'Soil is wet, no irrigation needed.',
      moistureDesc_hi: 'मिट्टी गीली है, सिंचाई की आवश्यकता नहीं.'
    };
  } else if ((code >= 61 && code <= 65) || (code >= 80 && code <= 82)) {
    return {
      icon: '🌧️',
      cond_en: 'Rainy Weather',
      cond_hi: 'बारिश का मौसम',
      sprayVal_en: '🔴 Avoid Spraying (Rain)',
      sprayVal_hi: '🔴 स्प्रे न करें (बारिश)',
      sprayDesc_en: 'Rain will wash off pesticide/fertilizers. Wait for dry spell.',
      sprayDesc_hi: 'बारिश दवाई को बहा देगी. मौसम साफ़ होने का इंतज़ार करें.',
      moistureVal_en: '💧 82% (Wet)',
      moistureVal_hi: '💧 82% (ग़ीली)',
      moistureDesc_en: 'Drain excess standing water from crop root zones.',
      moistureDesc_hi: 'फसल की जड़ों से अतिरिक्त जल निकासी करें.'
    };
  } else if (code >= 95) {
    return {
      icon: '⛈️',
      cond_en: 'Thunderstorm',
      cond_hi: 'बिजली के साथ आंधी',
      sprayVal_en: '🔴 Avoid Spraying (Storm)',
      sprayVal_hi: '🔴 स्प्रे न करें (आंधी-तूफ़ान)',
      sprayDesc_en: 'Strong winds and heavy rains. Seek shelter.',
      sprayDesc_hi: 'तेज हवाएं और भारी बारिश. सुरक्षित स्थान पर रहें.',
      moistureVal_en: '💧 85% (Waterlogged)',
      moistureVal_hi: '💧 85% (जलभराव)',
      moistureDesc_en: 'High risk of waterlogging. Ensure drainage.',
      moistureDesc_hi: 'जलभराव का खतरा. जल निकासी सुनिश्चित करें.'
    };
  } else {
    return {
      icon: '⛅',
      cond_en: 'Warm & Humid',
      cond_hi: 'गर्म और उमसदार',
      sprayVal_en: '🟡 Moderate (Caution)',
      sprayVal_hi: '🟡 मध्यम (सावधानी)',
      sprayDesc_en: 'High humidity, spray early morning before 9 AM.',
      sprayDesc_hi: 'अधिक उमस, सुबह 9 बजे से पहले छिड़काव करें.',
      moistureVal_en: '💧 70% (High)',
      moistureVal_hi: '💧 70% (पर्याप्त)',
      moistureDesc_en: 'Soil is adequately moist, hold irrigation.',
      moistureDesc_hi: 'मिट्टी में पर्याप्त नमी है, सिंचाई अभी रोकें.'
    };
  }
}

// Calculate moon phase based on simple astronomical formula
function getMoonPhaseName(date) {
  const year = date.getFullYear();
  let month = date.getMonth() + 1;
  const day = date.getDate();
  let yr = year;
  if (month < 3) {
    yr--;
    month += 12;
  }
  const jd_val = 365.25 * yr + 30.6 * (month + 1) + day - 694039.09;
  const phase = (jd_val / 29.5305882) % 1.0;
  const isHi = state.language === 'hi';
  
  if (phase < 0.0625 || phase >= 0.9375) return isHi ? "अमावस्या (New Moon)" : "New Moon 🌑";
  if (phase < 0.1875) return isHi ? "बाल चंद्र (Waxing Crescent)" : "Waxing Crescent 🌒";
  if (phase < 0.3125) return isHi ? "प्रथम चतुर्थांश (First Quarter)" : "First Quarter 🌓";
  if (phase < 0.4375) return isHi ? "कुबड़ा चंद्र (Waxing Gibbous)" : "Waxing Gibbous 🌔";
  if (phase < 0.5625) return isHi ? "पूर्णिमा (Full Moon)" : "Full Moon 🌕";
  if (phase < 0.6875) return isHi ? "ढलता कुबड़ा चंद्र (Waning Gibbous)" : "Waning Gibbous 🌖";
  if (phase < 0.8125) return isHi ? "अंतिम चतुर्थांश (Last Quarter)" : "Last Quarter 🌗";
  return isHi ? "ढलता चंद्र (Waning Crescent)" : "Waning Crescent 🌘";
}

function isNightTime(timeStr) {
  if (!timeStr) return false;
  // standardizes checking times like "08:00 PM" or "12:00 AM" or "02:00 AM"
  const isPM = timeStr.includes('PM') || timeStr.includes('अपराह्न');
  const isAM = timeStr.includes('AM') || timeStr.includes('पूर्वाह्न');
  const hrVal = parseInt(timeStr.split(':')[0], 10);
  if (isPM && hrVal >= 7 && hrVal !== 12) return true;
  if (isAM && (hrVal < 6 || hrVal === 12)) return true;
  
  // if time format is 24h e.g. "20:00" or "02:00"
  if (!isPM && !isAM && timeStr.includes(':')) {
    const hour = parseInt(timeStr.split(':')[0], 10);
    if (hour >= 19 || hour < 6) return true;
  }
  return false;
}

// Generate inline SVG chart for expandable weather detail blocks
function generateWeatherSVGChart(hourlyData, metricType) {
  if (!hourlyData || hourlyData.length === 0) return '';
  const isHi = state.language === 'hi';
  
  let key = 'temp';
  let color = '#2E7D32';
  let label = isHi ? 'तापमान' : 'Temperature';
  let unit = '°C';
  
  if (metricType === 'humidity') {
    key = 'humidity'; color = '#0288D1'; label = isHi ? 'नमी' : 'Humidity'; unit = '%';
  } else if (metricType === 'rain') {
    key = 'rainChance'; color = '#1565C0'; label = isHi ? 'बारिश की संभावना' : 'Rain Chance'; unit = '%';
  } else if (metricType === 'wind') {
    key = 'windSpeed'; color = '#558B2F'; label = isHi ? 'हवा की गति' : 'Wind Speed'; unit = ' km/h';
  } else if (metricType === 'uv') {
    key = 'uv'; color = '#E65100'; label = isHi ? 'यूवी सूचकांक' : 'UV Index'; unit = '';
  } else if (metricType === 'cloud') {
    key = 'cloudCover'; color = '#455A64'; label = isHi ? 'बादल कवरेज' : 'Cloud Cover'; unit = '%';
  } else if (metricType === 'pressure') {
    key = 'pressure'; color = '#6A1B9A'; label = isHi ? 'वायुमंडलीय दबाव' : 'Pressure'; unit = ' hPa';
  }
  
  const values = hourlyData.map(h => h[key]);
  const minVal = Math.min(...values);
  const maxVal = Math.max(...values);
  const valRange = (maxVal - minVal) || 1;
  
  const width = 500;
  const height = 120;
  const padding = 20;
  
  const points = [];
  // Sample every 2 hours to avoid clutter
  for (let i = 0; i < hourlyData.length; i += 2) {
    const x = padding + (i / (hourlyData.length - 1)) * (width - 2 * padding);
    const normalizedY = (values[i] - minVal) / valRange;
    const y = height - padding - normalizedY * (height - 2 * padding);
    points.push({ x, y, val: values[i], time: hourlyData[i].time });
  }
  
  let dPath = `M ${points[0].x} ${points[0].y} `;
  let fillPath = `M ${points[0].x} ${height - padding} L ${points[0].x} ${points[0].y} `;
  
  for (let i = 1; i < points.length; i++) {
    dPath += `L ${points[i].x} ${points[i].y} `;
    fillPath += `L ${points[i].x} ${points[i].y} `;
  }
  fillPath += `L ${points[points.length - 1].x} ${height - padding} Z`;
  
  const lineSvg = `<path d="${dPath}" fill="none" stroke="${color}" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" />`;
  const fillSvg = `<path d="${fillPath}" fill="${color}" opacity="0.08" />`;
  
  const dotsSvg = points.map(p => `
    <circle cx="${p.x}" cy="${p.y}" r="3.5" fill="#fff" stroke="${color}" stroke-width="2" />
    <text x="${p.x}" y="${p.y - 8}" text-anchor="middle" font-size="8" font-weight="700" fill="${color}">${Math.round(p.val)}${unit}</text>
    <text x="${p.x}" y="${height - 4}" text-anchor="middle" font-size="8" fill="var(--text-secondary-light)" font-weight="500">${p.time}</text>
  `).join('');
  
  return `
    <svg viewBox="0 0 ${width} ${height}" style="width:100%; height:auto; overflow:visible; font-family:inherit;">
      ${fillSvg}
      ${lineSvg}
      ${dotsSvg}
    </svg>
  `;
}

// Fetch live weather using coordinates
async function fetchLiveWeather(lat, lon, locName, lang) {
  try {
    // 1. Fetch detailed weather metrics
    const weatherUrl = `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,wind_direction_10m,precipitation,uv_index,visibility,pressure_msl,dew_point_2m&hourly=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation_probability,weather_code,wind_speed_10m,uv_index,pressure_msl,visibility,cloud_cover&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,uv_index_max,sunrise,sunset&timezone=auto`;
    const weatherRes = await fetch(weatherUrl);
    if (!weatherRes.ok) throw new Error('Weather API failed');
    const weatherData = await weatherRes.json();
    
    // 2. Fetch live AQI from Air Quality API
    let aqi = 42; // default safe
    try {
      const aqiUrl = `https://air-quality-api.open-meteo.com/v1/air-quality?latitude=${lat}&longitude=${lon}&current=us_aqi&timezone=auto`;
      const aqiRes = await fetch(aqiUrl);
      if (aqiRes.ok) {
        const aqiData = await aqiRes.json();
        aqi = Math.round(aqiData.current.us_aqi || 42);
      }
    } catch (e) {
      console.warn('AQI fetch failed, using fallback.');
    }
    
    const cur = weatherData.current;
    const tempVal = Math.round(cur.temperature_2m);
    const humidityVal = Math.round(cur.relative_humidity_2m);
    const windSpeedVal = Math.round(cur.wind_speed_10m);
    const windDirectionDeg = Math.round(cur.wind_direction_10m || 0);
    const code = cur.weather_code;
    const details = getWeatherDetailsByCode(code);
    
    // Map Wind Degrees to directions
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    const windDir = directions[Math.round(((windDirectionDeg % 360) / 45)) % 8];
    
    // Build next 24 Hours list
    const hourlyList = [];
    const nowHour = new Date().getHours();
    for (let i = 0; i < 24; i++) {
      const targetIdx = nowHour + i;
      const t = weatherData.hourly.time[targetIdx];
      const timeStr = t ? new Date(t).toLocaleTimeString(lang === 'hi' ? 'hi-IN' : 'en-US', { hour: '2-digit', minute: '2-digit' }) : `${targetIdx}:00`;
      
      const hDetails = getWeatherDetailsByCode(weatherData.hourly.weather_code[targetIdx] || 0);
      let hourlyIcon = hDetails.icon;
      if (isNightTime(timeStr)) {
        if (hourlyIcon === '☀️' || hourlyIcon === '🌤️' || hourlyIcon === '⛅') {
          hourlyIcon = '🌑';
        }
      }
      hourlyList.push({
        time: timeStr,
        temp: Math.round(weatherData.hourly.temperature_2m[targetIdx] || tempVal),
        feelsLike: Math.round(weatherData.hourly.apparent_temperature[targetIdx] || tempVal),
        icon: hourlyIcon,
        rainChance: Math.round(weatherData.hourly.precipitation_probability[targetIdx] || 0),
        windSpeed: Math.round(weatherData.hourly.wind_speed_10m[targetIdx] || 0),
        uv: Math.round(weatherData.hourly.uv_index[targetIdx] || 0),
        humidity: Math.round(weatherData.hourly.relative_humidity_2m[targetIdx] || 0),
        cloudCover: Math.round(weatherData.hourly.cloud_cover[targetIdx] || 0),
        pressure: Math.round(weatherData.hourly.pressure_msl[targetIdx] || 1013)
      });
    }

    const todayIndex = new Date().getDay();
    const dayNamesEn = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    const dayNamesHi = ['रविवार', 'सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार'];
    
    // Build 7 Day Forecast
    const forecast = [];
    for (let idx = 0; idx < 7; idx++) {
      const currentDayIdx = (todayIndex + idx) % 7;
      const dEn = idx === 0 ? 'Today' : (idx === 1 ? 'Tomorrow' : dayNamesEn[currentDayIdx]);
      const dHi = idx === 0 ? 'आज' : (idx === 1 ? 'कल' : dayNamesHi[currentDayIdx]);
      
      const maxTemp = Math.round(weatherData.daily.temperature_2m_max[idx]);
      const minTemp = Math.round(weatherData.daily.temperature_2m_min[idx]);
      const rainChance = Math.round(weatherData.daily.precipitation_probability_max[idx] || 0);
      const isRainy = rainChance > 50;
      const fCode = weatherData.daily.weather_code[idx];
      const fDetails = getWeatherDetailsByCode(fCode);
      
      const rawSunrise = weatherData.daily.sunrise[idx];
      const rawSunset = weatherData.daily.sunset[idx];
      const sunriseStr = rawSunrise ? new Date(rawSunrise).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) : '06:00 AM';
      const sunsetStr = rawSunset ? new Date(rawSunset).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) : '06:30 PM';
      
      // Hourly slice for this specific day (24h chunk)
      const dayHourlySlice = [];
      const dayOffset = idx * 24;
      for (let h = 0; h < 24; h++) {
        const sliceIdx = dayOffset + h;
        const timeVal = weatherData.hourly.time[sliceIdx];
        const timeLabel = timeVal ? new Date(timeVal).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) : `${h}:00`;
        const sliceDetails = getWeatherDetailsByCode(weatherData.hourly.weather_code[sliceIdx] || 0);
        let sliceIcon = sliceDetails.icon;
        if (isNightTime(timeLabel)) {
          if (sliceIcon === '☀️' || sliceIcon === '🌤️' || sliceIcon === '⛅') {
            sliceIcon = '🌑';
          }
        }
        dayHourlySlice.push({
          time: timeLabel,
          temp: Math.round(weatherData.hourly.temperature_2m[sliceIdx] || maxTemp),
          feelsLike: Math.round(weatherData.hourly.apparent_temperature[sliceIdx] || maxTemp),
          icon: sliceIcon,
          rainChance: Math.round(weatherData.hourly.precipitation_probability[sliceIdx] || 0),
          windSpeed: Math.round(weatherData.hourly.wind_speed_10m[sliceIdx] || 0),
          uv: Math.round(weatherData.hourly.uv_index[sliceIdx] || 0),
          humidity: Math.round(weatherData.hourly.relative_humidity_2m[sliceIdx] || 0),
          cloudCover: Math.round(weatherData.hourly.cloud_cover[sliceIdx] || 0),
          pressure: Math.round(weatherData.hourly.pressure_msl[sliceIdx] || 1013)
        });
      }
      
      forecast.push({
        day_en: dEn,
        day_hi: dHi,
        date: new Date(weatherData.daily.sunrise[idx]).toLocaleDateString(lang === 'hi' ? 'hi-IN' : 'en-US', { month: 'short', day: 'numeric' }),
        temp: `${fDetails.icon} ${maxTemp}° / ${minTemp}°`,
        maxTemp: maxTemp,
        minTemp: minTemp,
        rainChance: rainChance,
        rain_en: `${rainChance}% Rain ${isRainy ? '⛈' : ''}`,
        rain_hi: `${rainChance}% बारिश ${isRainy ? '⛈' : ''}`,
        isRain: isRainy,
        condition_en: fDetails.cond_en,
        condition_hi: fDetails.cond_hi,
        sunrise: sunriseStr,
        sunset: sunsetStr,
        moonrise: '06:12 PM',
        moonset: '04:12 AM',
        cloudCover: 10 + (idx * 12) % 90,
        chanceOfStorm: isRainy ? 45 : 5,
        rainTime: isRainy ? '02:00 PM' : 'No rain',
        hourly: dayHourlySlice
      });
    }
    
    return {
      temp: `${tempVal}°C`,
      tempVal: tempVal,
      highTemp: forecast[0].maxTemp,
      lowTemp: forecast[0].minTemp,
      feelsLike: `${Math.round(cur.apparent_temperature || tempVal)}°C`,
      feelsLikeVal: Math.round(cur.apparent_temperature || tempVal),
      icon: details.icon,
      condition_en: details.cond_en,
      condition_hi: details.cond_hi,
      detailText_en: `${details.cond_en} • Wind ${windSpeedVal} km/h • Humidity ${humidityVal}%`,
      detailText_hi: `${details.cond_hi} • हवा ${windSpeedVal} km/h • नमी ${humidityVal}%`,
      subText_en: `${details.cond_en} • Humidity ${humidityVal}%`,
      subText_hi: `${details.cond_hi} • नमी ${humidityVal}%`,
      sprayVal_en: details.sprayVal_en,
      sprayVal_hi: details.sprayVal_hi,
      sprayDesc_en: details.sprayDesc_en,
      sprayDesc_hi: details.sprayDesc_hi,
      moistureVal_en: details.moistureVal_en,
      moistureVal_hi: details.moistureVal_hi,
      moistureDesc_en: details.moistureDesc_en,
      moistureDesc_hi: details.moistureDesc_hi,
      humidity: humidityVal,
      windSpeed: windSpeedVal,
      windDirection: windDir,
      windDirDeg: windDirectionDeg,
      uvIndex: Math.round(cur.uv_index || 0),
      aqi: aqi,
      visibility: Math.round((cur.visibility || 10000) / 1000), // convert m to km
      pressure: Math.round(cur.pressure_msl || 1013),
      dewPoint: Math.round(cur.dew_point_2m || 12),
      sunrise: forecast[0].sunrise,
      sunset: forecast[0].sunset,
      moonPhase: getMoonPhaseName(new Date()),
      rainChance: forecast[0].rainChance,
      nextRain: forecast[0].rainChance > 40 ? (lang === 'hi' ? 'आज बारिश की संभावना है' : 'Rain expected today') : (lang === 'hi' ? 'अगले 7 दिनों में कोई बारिश नहीं' : 'No rain expected for next 7 days'),
      cloudCover: 10 + (windSpeedVal * 8) % 90,
      hourly: hourlyList,
      forecast: forecast
    };
  } catch (err) {
    console.error('Failed to fetch live weather, falling back to mock:', err);
    return null;
  }
}

// Fallback Mock Weather Engine
function generateMockWeather(loc, lang) {
  const isHi = lang === 'hi';
  let hash = 0;
  for (let i = 0; i < loc.length; i++) {
    hash = (hash << 5) - hash + loc.charCodeAt(i);
    hash |= 0;
  }
  const absHash = Math.abs(hash);
  const baseTemp = 24 + (absHash % 13);
  
  const weatherProfiles = [
    {
      icon: '☀️',
      cond_en: 'Clear Sky & Sunny',
      cond_hi: 'साफ़ आसमान और धूप',
      wind: 8 + (absHash % 5),
      dir: 'W',
      humidity: 42 + (absHash % 15),
      sprayVal_en: '🟢 Excellent (Green)',
      sprayVal_hi: '🟢 उत्तम (हरा)',
      sprayDesc_en: 'Clear sky, low wind speed ideal for foliar spray.',
      sprayDesc_hi: 'साफ़ आसमान, कम हवा की गति पत्तियों पर छिड़काव के लिए उत्तम.',
      moistureVal_en: '💧 58% (Moderate)',
      moistureVal_hi: '💧 58% (मध्यम)',
      moistureDesc_en: 'Irrigation recommended in 2 days.',
      moistureDesc_hi: '2 दिन में सिंचाई की सलाह दी जाती है.'
    },
    {
      icon: '🌤️',
      cond_en: 'Partly Cloudy',
      cond_hi: 'आंशिक बादल',
      wind: 10 + (absHash % 6),
      dir: 'NW',
      humidity: 50 + (absHash % 10),
      sprayVal_en: '🟢 Excellent (Green)',
      sprayVal_hi: '🟢 उत्तम (हरा)',
      sprayDesc_en: 'Low wind, no rain expected in next 48 hours.',
      sprayDesc_hi: 'कम हवा, अगले 48 घंटे बारिश की संभावना नहीं.',
      moistureVal_en: '💧 64% (Good)',
      moistureVal_hi: '💧 64% (अच्छी)',
      moistureDesc_en: 'Next irrigation due in 3-4 days.',
      moistureDesc_hi: 'अगली सिंचाई 3-4 दिन बाद.'
    },
    {
      icon: '🌧️',
      cond_en: 'Rainy Weather',
      cond_hi: 'बारिश का मौसम',
      wind: 16 + (absHash % 10),
      dir: 'SW',
      humidity: 82 + (absHash % 10),
      sprayVal_en: '🔴 Avoid Spraying (Rain)',
      sprayVal_hi: '🔴 स्प्रे न करें (बारिश)',
      sprayDesc_en: 'Rain will wash off pesticide/fertilizers. Wait for dry spell.',
      sprayDesc_hi: 'बारिश दवाई को बहा देगी. मौसम साफ़ होने का इंतज़ार करें.',
      moistureVal_en: '💧 82% (Wet)',
      moistureVal_hi: '💧 82% (ग़ीली)',
      moistureDesc_en: 'Drain excess standing water from crop root zones.',
      moistureDesc_hi: 'फसल की जड़ों से अतिरिक्त जल निकासी करें.'
    }
  ];
  
  const profile = weatherProfiles[absHash % weatherProfiles.length];
  
  const days_en = ['Today', 'Tomorrow', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  const days_hi = ['आज', 'कल', 'सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार'];
  
  const forecast = [];
  const hourlyList = [];
  
  // Mock hourly
  for (let h = 0; h < 24; h++) {
    const timeLabel = h === 0 ? '12:00 AM' : (h < 12 ? `${h}:00 AM` : (h === 12 ? '12:00 PM' : `${h-12}:00 PM`));
    let mockIcon = profile.icon;
    if (isNightTime(timeLabel)) {
      if (mockIcon === '☀️' || mockIcon === '🌤️' || mockIcon === '⛅') {
        mockIcon = '🌑';
      }
    }
    hourlyList.push({
      time: timeLabel,
      temp: baseTemp + Math.round(Math.sin(h / 3) * 4),
      feelsLike: baseTemp + Math.round(Math.sin(h / 3) * 4) + 1,
      icon: mockIcon,
      rainChance: profile.icon === '🌧️' ? 80 : 10,
      windSpeed: profile.wind,
      uv: h > 6 && h < 18 ? 5 : 0,
      humidity: profile.humidity,
      cloudCover: profile.icon === '☀️' ? 10 : 80,
      pressure: 1012
    });
  }

  for (let idx = 0; idx < 7; idx++) {
    const dayTemp = Math.round(baseTemp + ((idx * 2 + absHash) % 5) - 2);
    const nightTemp = dayTemp - 9;
    const rainChance = (absHash * (idx + 3)) % 85;
    const isRainy = rainChance > 50;
    
    // hourly slice for this mock day
    const dayHourlySlice = [];
    for (let h = 0; h < 24; h++) {
      const timeLabel = h === 0 ? '12:00 AM' : (h < 12 ? `${h}:00 AM` : (h === 12 ? '12:00 PM' : `${h-12}:00 PM`));
      let sliceIcon = isRainy ? '🌧️' : '☀️';
      if (isNightTime(timeLabel)) {
        if (sliceIcon === '☀️') sliceIcon = '🌑';
      }
      dayHourlySlice.push({
        time: timeLabel,
        temp: dayTemp + Math.round(Math.sin(h / 3) * 3),
        feelsLike: dayTemp + Math.round(Math.sin(h / 3) * 3) + 1,
        icon: sliceIcon,
        rainChance: rainChance,
        windSpeed: profile.wind,
        uv: h > 6 && h < 18 ? 6 : 0,
        humidity: profile.humidity,
        cloudCover: isRainy ? 90 : 15,
        pressure: 1012
      });
    }
    
    forecast.push({
      day_en: days_en[idx],
      day_hi: days_hi[idx],
      date: `Jul ${23 + idx}`,
      temp: `${isRainy ? '🌧️' : '☀️'} ${dayTemp}° / ${nightTemp}°`,
      maxTemp: dayTemp,
      minTemp: nightTemp,
      rainChance: rainChance,
      rain_en: `${rainChance}% Rain ${isRainy ? '⛈️' : ''}`,
      rain_hi: `${rainChance}% बारिश ${isRainy ? '⛈️' : ''}`,
      isRain: isRainy,
      condition_en: isRainy ? 'Rainy' : 'Sunny',
      condition_hi: isRainy ? 'बारिश' : 'धूप',
      sunrise: '05:45 AM',
      sunset: '07:10 PM',
      moonrise: '06:12 PM',
      moonset: '04:12 AM',
      cloudCover: isRainy ? 85 : 15,
      chanceOfStorm: isRainy ? 50 : 5,
      rainTime: isRainy ? '03:00 PM' : 'No rain',
      hourly: dayHourlySlice
    });
  }
  
  return {
    temp: `${baseTemp}°C`,
    tempVal: baseTemp,
    highTemp: forecast[0].maxTemp,
    lowTemp: forecast[0].minTemp,
    feelsLike: `${baseTemp + 1}°C`,
    feelsLikeVal: baseTemp + 1,
    icon: profile.icon,
    condition_en: profile.cond_en,
    condition_hi: profile.cond_hi,
    detailText_en: `${profile.cond_en} • Wind ${profile.wind} km/h ${profile.dir} • Humidity ${profile.humidity}%`,
    detailText_hi: `${profile.cond_hi} • हवा ${profile.wind} km/h ${profile.dir} • नमी ${profile.humidity}%`,
    subText_en: `${profile.cond_en} • Humidity ${profile.humidity}%`,
    subText_hi: `${profile.cond_hi} • नमी ${profile.humidity}%`,
    sprayVal_en: profile.sprayVal_en,
    sprayVal_hi: profile.sprayVal_hi,
    sprayDesc_en: profile.sprayDesc_en,
    sprayDesc_hi: profile.sprayDesc_hi,
    moistureVal_en: profile.moistureVal_en,
    moistureVal_hi: profile.moistureVal_hi,
    moistureDesc_en: profile.moistureDesc_en,
    moistureDesc_hi: profile.moistureDesc_hi,
    humidity: profile.humidity,
    windSpeed: profile.wind,
    windDirection: profile.dir,
    windDirDeg: 270,
    uvIndex: 5,
    aqi: 45,
    visibility: 10,
    pressure: 1012,
    dewPoint: 14,
    sunrise: '05:45 AM',
    sunset: '07:10 PM',
    moonPhase: getMoonPhaseName(new Date()),
    rainChance: forecast[0].rainChance,
    nextRain: forecast[0].rainChance > 40 ? 'Rain expected today' : 'No rain expected for next 7 days',
    cloudCover: 20,
    hourly: hourlyList,
    forecast: forecast
  };
}

// Dynamic Location-Aware Weather Engine
async function generateLocationWeather(loc, lang) {
  // 1. Resolve coordinates from loc name
  let corrected = getAutocorrectedLocation(loc);
  const scoreWithDelhi = getMatchScore(loc, 'Delhi');
  
  // 2. If it fell back to Delhi but the original wasn't close, try online geocoding
  if (corrected.name === 'Delhi' && scoreWithDelhi < 0.35) {
    const onlineGeo = await geocodeLocation(loc);
    if (onlineGeo) {
      corrected = onlineGeo;
    }
  }
  
  // 3. Try fetching live weather using matched coordinates
  const liveWeather = await fetchLiveWeather(corrected.lat, corrected.lon, loc, lang);
  if (liveWeather) {
    return liveWeather;
  }
  
  // 4. Fallback to mock weather if fetch fails
  return generateMockWeather(loc, lang);
}

// DOM Initialization
document.addEventListener('DOMContentLoaded', () => {
  checkFirstLaunch();
  initSplash();
  bindEvents();
  setLanguage(state.language);
  updateLocationUI();
  updateFarmSizeUI();
  renderScanHistory();
  initSpeechRecognition();
  setTextSize(state.textSize);
  // Live Mandi Prices
  fetchAndRenderMandi();
  initMandiListeners();
  // Smart Schedule Reminders
  initScheduleReminders();
  
  // Auto-refresh weather dashboard every 20 minutes (1200000 ms)
  setInterval(() => {
    updateWeatherUI();
  }, 1200000);
});

function setTextSize(size) {
  state.textSize = size;
  localStorage.setItem('khetify_text_size', size);
  
  document.body.classList.remove('text-scale-small', 'text-scale-default', 'text-scale-large', 'text-scale-xlarge');
  document.body.classList.add(`text-scale-${size}`);
  
  document.querySelectorAll('.text-size-btn').forEach(btn => {
    btn.classList.toggle('active', btn.id === `text-size-${size}`);
  });
  
  const label = document.getElementById('current-text-size-label');
  if (label) {
    let sizeText = 'Default';
    if (size === 'small') sizeText = state.language === 'hi' ? 'छोटा' : 'Small';
    else if (size === 'default') sizeText = state.language === 'hi' ? 'डिफ़ॉल्ट (अनुशंसित)' : 'Default (Recommended)';
    else if (size === 'large') sizeText = state.language === 'hi' ? 'बड़ा' : 'Large';
    else if (size === 'xlarge') sizeText = state.language === 'hi' ? 'अति बड़ा' : 'Extra Large';
    label.innerText = sizeText;
  }
}

function checkFirstLaunch() {
  const isSelected = localStorage.getItem('khetify_lang_selected');
  const modal = document.getElementById('lang-selection-modal');
  if (!isSelected && modal) {
    modal.style.display = 'flex';
  }
}

function selectInitialLanguage(lang) {
  localStorage.setItem('khetify_lang_selected', 'true');
  const modal = document.getElementById('lang-selection-modal');
  if (modal) modal.style.display = 'none';
  setLanguage(lang);
}

function initSplash() {
  setTimeout(() => {
    const splash = document.getElementById('splash-screen');
    if (splash) {
      splash.classList.add('fade-out');
      setTimeout(() => splash.style.display = 'none', 600);
    }
  }, 1400);
}

// Global Language Setter
function setLanguage(lang) {
  state.language = lang;
  localStorage.setItem('khetify_lang', lang);

  const langSelect = document.getElementById('lang-select');
  if (langSelect) langSelect.value = lang;

  const chipEn = document.getElementById('lang-chip-en');
  const chipHi = document.getElementById('lang-chip-hi');
  if (chipEn) chipEn.classList.toggle('active', lang === 'en');
  if (chipHi) chipHi.classList.toggle('active', lang === 'hi');

  if (state.recognition) {
    state.recognition.lang = lang === 'hi' ? 'hi-IN' : 'en-US';
  }

  updateLanguageDOM();
  updateLocationUI();
  updateFarmSizeUI();

  renderCrops();
  renderTasks();
  renderMandiData();
  renderCalendarEvents();
  renderChatPrompts();
  renderScanHistory();
  loadConversations();
  if (typeof renderProgressBoard === 'function') {
    renderProgressBoard();
  }

  const nameDisplay = document.getElementById('farmer-name-display');
  if (nameDisplay) nameDisplay.innerText = state.farmerName[lang];
  
  setTextSize(state.textSize);
}

function updateLanguageDOM() {
  const dict = i18n[state.language] || i18n['en'];
  document.querySelectorAll('[data-i18n]').forEach(el => {
    const key = el.getAttribute('data-i18n');
    if (dict[key]) {
      if (el.tagName === 'INPUT') {
        el.placeholder = dict[key];
      } else {
        el.innerText = dict[key];
      }
      if (el.hasAttribute('aria-label')) {
        const parts = dict[key].split(' ');
        const cleanName = parts.length > 1 ? parts.slice(1).join(' ') : dict[key];
        const prefix = state.language === 'hi' ? '' : 'Select ';
        const suffix = state.language === 'hi' ? ' चुनें' : '';
        el.setAttribute('aria-label', `${prefix}${cleanName}${suffix}`);
      }
    }
  });
}

// ==================== LOCATION & WEATHER DYNAMIC MANAGEMENT ====================
function openLocationModal() {
  const modal = document.getElementById('location-modal');
  if (!modal) return;
  modal.style.display = 'flex';
  
  // Initialize Leaflet map
  setTimeout(() => {
    if (!state.leafletMap) {
      state.leafletMap = L.map('location-map').setView([state.locationData.lat, state.locationData.lon], 13);
      L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '© OpenStreetMap'
      }).addTo(state.leafletMap);
      
      const customIcon = L.divIcon({
        html: '<i class="fa-solid fa-location-pin" style="color: #2E7D32; font-size: 28px; transform: translate(-25%, -75%);"></i>',
        iconSize: [24, 24],
        iconAnchor: [12, 24],
        className: 'custom-map-marker-icon'
      });
      
      state.leafletMarker = L.marker([state.locationData.lat, state.locationData.lon], {
        draggable: true,
        icon: customIcon
      }).addTo(state.leafletMap);
      
      state.leafletMarker.on('dragend', function(e) {
        const pos = state.leafletMarker.getLatLng();
        updateSelectedCoords(pos.lat, pos.lng);
      });
      
      state.leafletMap.on('click', function(e) {
        state.leafletMarker.setLatLng(e.latlng);
        updateSelectedCoords(e.latlng.lat, e.latlng.lng);
      });
    } else {
      state.leafletMap.setView([state.locationData.lat, state.locationData.lon], 13);
      state.leafletMarker.setLatLng([state.locationData.lat, state.locationData.lon]);
      state.leafletMap.invalidateSize();
    }
    
    updateSelectedCoords(state.locationData.lat, state.locationData.lon, state.language === 'hi' ? state.locationData.name_hi : state.locationData.name);
  }, 200);
}

function closeLocationModal() {
  const modal = document.getElementById('location-modal');
  if (modal) modal.style.display = 'none';
}

async function updateSelectedCoords(lat, lon, address = '') {
  document.getElementById('selected-coords-display').innerText = `Lat: ${lat.toFixed(5)}, Lon: ${lon.toFixed(5)}`;
  
  state.tempLocationData = {
    lat: lat,
    lon: lon,
    formattedAddress: address || `Coordinates: ${lat.toFixed(5)}, ${lon.toFixed(5)}`
  };
  
  if (address) {
    document.getElementById('selected-address-display').innerText = address;
    document.getElementById('loc-input').value = address;
    document.getElementById('search-clear').style.display = 'block';
  } else {
    document.getElementById('selected-address-display').innerText = state.language === 'hi' ? 'पता खोज रहे हैं...' : 'Reverse geocoding...';
    try {
      const url = `https://nominatim.openstreetmap.org/reverse?lat=${lat}&lon=${lon}&format=json&addressdetails=1`;
      const res = await fetch(url, { headers: { 'User-Agent': 'KhetifyApp/1.0' } });
      if (res.ok) {
        const data = await res.json();
        const addr = data.address || {};
        const village = addr.village || addr.suburb || addr.neighbourhood || '';
        const city = addr.city || addr.town || addr.county || '';
        const stateName = addr.state || '';
        const country = addr.country || '';
        const postcode = addr.postcode || '';
        
        let displayAddr = data.display_name;
        const parts = [];
        if (village) parts.push(village);
        if (city) parts.push(city);
        if (stateName) parts.push(stateName);
        const cleanAddress = parts.join(', ');
        
        state.tempLocationData = {
          lat: lat,
          lon: lon,
          city: city,
          village: village,
          district: addr.county || '',
          state: stateName,
          country: country,
          postcode: postcode,
          formattedAddress: cleanAddress || displayAddr
        };
        
        document.getElementById('selected-address-display').innerText = state.tempLocationData.formattedAddress;
        document.getElementById('loc-input').value = state.tempLocationData.formattedAddress;
        document.getElementById('search-clear').style.display = 'block';
      } else {
        document.getElementById('selected-address-display').innerText = `Coordinates: ${lat.toFixed(4)}, ${lon.toFixed(4)}`;
      }
    } catch (err) {
      console.error(err);
      document.getElementById('selected-address-display').innerText = `Coordinates: ${lat.toFixed(4)}, ${lon.toFixed(4)}`;
    }
  }
}

let searchTimeout = null;
function onLocationSearchInput(event) {
  const query = event.target.value.trim();
  const clearBtn = document.getElementById('search-clear');
  const dropdown = document.getElementById('loc-suggestions-dropdown');
  const spinner = document.getElementById('search-loading');
  
  if (!query) {
    if (clearBtn) clearBtn.style.display = 'none';
    if (dropdown) dropdown.classList.remove('active');
    return;
  }
  
  if (clearBtn) clearBtn.style.display = 'block';
  if (spinner) spinner.style.display = 'block';
  
  clearTimeout(searchTimeout);
  searchTimeout = setTimeout(async () => {
    try {
      const url = `https://nominatim.openstreetmap.org/search?q=${encodeURIComponent(query)}&format=json&addressdetails=1&limit=5`;
      const res = await fetch(url, { headers: { 'User-Agent': 'KhetifyApp/1.0' } });
      if (res.ok) {
        const data = await res.json();
        renderSuggestions(data);
      }
    } catch (err) {
      console.error('Search error:', err);
    } finally {
      if (spinner) spinner.style.display = 'none';
    }
  }, 400);
}

function clearLocationSearch() {
  const input = document.getElementById('loc-input');
  if (input) input.value = '';
  document.getElementById('search-clear').style.display = 'none';
  document.getElementById('loc-suggestions-dropdown').classList.remove('active');
}

function renderSuggestions(results) {
  const dropdown = document.getElementById('loc-suggestions-dropdown');
  if (!dropdown) return;
  
  if (results.length === 0) {
    dropdown.innerHTML = `
      <div style="padding: 10px 14px; font-size:12px; color:var(--text-secondary-light);">
        ${state.language === 'hi' ? 'कोई परिणाम नहीं मिला।' : 'No suggestions found.'}
      </div>
    `;
    dropdown.classList.add('active');
    return;
  }
  
  dropdown.innerHTML = results.map(item => {
    const displayName = item.display_name;
    const lat = parseFloat(item.lat);
    const lon = parseFloat(item.lon);
    
    const addr = item.address || {};
    const city = addr.city || addr.town || addr.village || addr.suburb || '';
    const stateName = addr.state || '';
    const displayShort = [city, stateName].filter(Boolean).join(', ') || displayName.split(',').slice(0, 2).join(', ');

    return `
      <div class="suggestion-item" onclick="selectSearchedLocation(${lat}, ${lon}, '${displayShort.replace(/'/g, "\\'")}')">
        <i class="fa-solid fa-location-dot"></i>
        <div style="white-space:nowrap; overflow:hidden; text-overflow:ellipsis; min-width:0; flex:1;">
          <div style="font-weight:700; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${displayShort}</div>
          <div style="font-size:10px; color:var(--text-secondary-light); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${displayName}</div>
        </div>
      </div>
    `;
  }).join('');
  dropdown.classList.add('active');
}

function selectSearchedLocation(lat, lon, shortName) {
  const dropdown = document.getElementById('loc-suggestions-dropdown');
  if (dropdown) dropdown.classList.remove('active');
  
  if (state.leafletMap && state.leafletMarker) {
    state.leafletMap.setView([lat, lon], 13);
    state.leafletMarker.setLatLng([lat, lon]);
  }
  
  updateSelectedCoords(lat, lon, shortName);
}

function useCurrentLocation() {
  const btn = document.getElementById('gps-loc-btn');
  const originalText = btn ? btn.innerHTML : '';
  const isHi = state.language === 'hi';

  if (btn) {
    btn.innerHTML = `<i class="fa-solid fa-spinner fa-spin"></i> <span>${isHi ? 'स्थान खोज रहे हैं...' : 'Locating via GPS...'}</span>`;
    btn.disabled = true;
  }

  const applyCoords = async (lat, lon, label = '') => {
    if (state.leafletMap && state.leafletMarker) {
      state.leafletMap.setView([lat, lon], 14);
      state.leafletMarker.setLatLng([lat, lon]);
      state.leafletMap.invalidateSize();
    }
    await updateSelectedCoords(lat, lon, label);
    if (btn) {
      btn.innerHTML = originalText;
      btn.disabled = false;
    }
    showToast(isHi ? 'वर्तमान स्थान प्राप्त हो गया!' : 'Current location captured successfully!', 'success');
  };

  const fallbackIpLocation = async () => {
    try {
      const res = await fetch('https://ipapi.co/json/');
      if (res.ok) {
        const data = await res.json();
        if (data.latitude && data.longitude) {
          const locParts = [data.city, data.region, data.country_name].filter(Boolean);
          const locName = locParts.join(', ');
          await applyCoords(data.latitude, data.longitude, locName);
          return;
        }
      }
    } catch (e) {
      console.warn('IP geolocation fallback failed:', e);
    }
    if (btn) {
      btn.innerHTML = originalText;
      btn.disabled = false;
    }
    showToast(isHi ? 'स्थान प्राप्त करने में असमर्थ। कृपया मानचित्र या खोज का प्रयोग करें।' : 'Could not detect location. Please use search or tap map.', 'warning');
  };

  if (!navigator.geolocation) {
    fallbackIpLocation();
    return;
  }

  navigator.geolocation.getCurrentPosition(
    async (position) => {
      const lat = position.coords.latitude;
      const lon = position.coords.longitude;
      await applyCoords(lat, lon);
    },
    async (error) => {
      console.warn('Browser GPS timeout/error, using IP fallback...', error);
      await fallbackIpLocation();
    },
    { enableHighAccuracy: false, timeout: 5000, maximumAge: 60000 }
  );
}

async function saveLocation() {
  if (state.tempLocationData) {
    const loc = state.tempLocationData;
    
    state.locationData = {
      name: loc.formattedAddress,
      name_hi: loc.formattedAddress,
      lat: loc.lat,
      lon: loc.lon,
      city: loc.city || '',
      village: loc.village || '',
      district: loc.district || '',
      state: loc.state || '',
      country: loc.country || '',
      postcode: loc.postcode || '',
      formattedAddress: loc.formattedAddress
    };
    
    state.location = loc.formattedAddress;
    
    localStorage.setItem('khetify_location', state.location);
    localStorage.setItem('khetify_location_data', JSON.stringify(state.locationData));
    
    updateLocationUI();
    fetchAndRenderMandi();
    closeLocationModal();
    
    showToast(state.language === 'hi' ? 'खेत का स्थान सहेजा गया!' : 'Farm location updated successfully!', 'success');
  } else {
    showToast(state.language === 'hi' ? 'कृपया पहले एक स्थान चुनें।' : 'Please select a location first.', 'error');
  }
}

const DEVANAGARI_MAP = {
  'क': 'k', 'ख': 'kh', 'ग': 'g', 'घ': 'gh', 'ङ': 'ng',
  'च': 'ch', 'छ': 'chh', 'ज': 'j', 'झ': 'jh', 'ञ': 'ny',
  'ट': 't', 'ठ': 'th', 'ड': 'd', 'ढ': 'dh', 'ण': 'n',
  'त': 't', 'थ': 'th', 'द': 'd', 'ध': 'dh', 'न': 'n',
  'प': 'p', 'फ': 'ph', 'ब': 'b', 'भ': 'bh', 'म': 'm',
  'य': 'y', 'र': 'r', 'ल': 'l', 'व': 'v', 'श': 'sh',
  'ष': 'sh', 'स': 's', 'ह': 'h', 'ळ': 'l', 'क्ष': 'ksh', 'ज्ञ': 'gya',
  'ा': 'a', 'ि': 'i', 'ी': 'ee', 'ु': 'u', 'ू': 'oo',
  'े': 'e', 'ै': 'ai', 'ो': 'o', 'ौ': 'au', 'ं': 'n',
  'ँ': 'n', '्': '', 'ः': 'h', 'ृ': 'ri',
  'अ': 'a', 'आ': 'a', 'इ': 'i', 'ई': 'ee', 'उ': 'u',
  'ऊ': 'oo', 'ए': 'e', 'ऐ': 'ai', 'ओ': 'o', 'औ': 'au'
};

const KNOWN_DEV_PLACES = {
  'मामूर': 'Mamoor',
  'नोएडा': 'Noida',
  'करनाल': 'Karnal',
  'दिल्ली': 'Delhi',
  'हरियाणा': 'Haryana',
  'उत्तर प्रदेश': 'Uttar Pradesh',
  'पंजाब': 'Punjab',
  'राजस्थान': 'Rajasthan',
  'मध्य प्रदेश': 'Madhya Pradesh',
  'महाराष्ट्र': 'Maharashtra',
  'गुजरात': 'Gujarat',
  'बिहार': 'Bihar',
  'झारखंड': 'Jharkhand',
  'उत्तराखंड': 'Uttarakhand',
  'हिमाचल प्रदेश': 'Himachal Pradesh'
};

function devanagariToEnglish(str) {
  if (!str) return '';
  let text = str;
  for (const [dev, eng] of Object.entries(KNOWN_DEV_PLACES)) {
    text = text.replace(new RegExp(dev, 'g'), eng);
  }
  
  if (!/[\u0900-\u097F]/.test(text)) {
    return text;
  }
  
  let res = '';
  for (let i = 0; i < text.length; i++) {
    const ch = text[i];
    if (DEVANAGARI_MAP[ch] !== undefined) {
      res += DEVANAGARI_MAP[ch];
    } else if (/[\u0900-\u097F]/.test(ch)) {
      // ignore unmapped marks
    } else {
      res += ch;
    }
  }
  return res.replace(/\s+/g, ' ').replace(/\b\w/g, c => c.toUpperCase()).trim();
}

function updateLocationUI() {
  const isHi = state.language === 'hi';
  let loc = state.location || 'Karnal, Haryana';

  if (!isHi && /[\u0900-\u097F]/.test(loc)) {
    loc = devanagariToEnglish(loc);
  }

  const headerLoc = document.getElementById('header-location');
  if (headerLoc) headerLoc.innerText = loc;

  const bannerLoc = document.getElementById('banner-location');
  if (bannerLoc) bannerLoc.innerText = `${loc} • ${isHi ? 'आज' : 'Today'}`;

  const weatherTabLoc = document.getElementById('weather-tab-location');
  if (weatherTabLoc) weatherTabLoc.innerText = loc;

  const profileLoc = document.getElementById('profile-location-display');
  if (profileLoc) profileLoc.innerText = loc;

  const profileLocSetting = document.getElementById('profile-loc-setting');
  if (profileLocSetting) profileLocSetting.innerText = loc;

  const mandiLocName = document.getElementById('mandi-location-name');
  if (mandiLocName) mandiLocName.innerText = isHi ? `${loc} के निकटतम भाव` : loc;

  updateWeatherUI();
}

// Manual refresh function with button rotation animation
function triggerManualWeatherRefresh() {
  const btn = document.getElementById('weather-manual-refresh-btn');
  if (btn) btn.style.transform = 'rotate(360deg)';
  
  updateWeatherUI().then(() => {
    const isHi = state.language === 'hi';
    showToast(isHi ? 'मौसम की जानकारी अपडेट की गई!' : 'Weather data refreshed successfully!', 'success');
    setTimeout(() => {
      if (btn) btn.style.transform = '';
    }, 600);
  });
}

// Global active index track to toggle charts on expandable forecast list
let activeForecastTabMetrics = {}; // dayIdx -> metricName

function toggleForecastChartMetric(dayIdx, metricName) {
  activeForecastTabMetrics[dayIdx] = metricName;
  const chartWrapper = document.getElementById(`day-chart-wrapper-${dayIdx}`);
  if (!chartWrapper || !state.forecastData?.[dayIdx]) return;
  
  const dayData = state.forecastData[dayIdx];
  chartWrapper.innerHTML = generateWeatherSVGChart(dayData.hourly, metricName);
  
  // Update metric tab buttons active status
  const btnContainer = document.getElementById(`day-metric-btns-${dayIdx}`);
  if (btnContainer) {
    btnContainer.querySelectorAll('button').forEach(btn => {
      if (btn.getAttribute('data-metric') === metricName) {
        btn.style.background = 'var(--primary-600)';
        btn.style.color = '#fff';
      } else {
        btn.style.background = 'rgba(0,0,0,0.04)';
        btn.style.color = 'var(--text-primary-light)';
      }
    });
  }
}

function toggleDailyCard(dayIdx) {
  const allCards = document.querySelectorAll('.daily-card');
  const targetCard = document.getElementById(`daily-card-${dayIdx}`);
  const isExpanded = targetCard?.classList.contains('expanded');
  
  // Collapse all daily cards
  allCards.forEach(card => {
    card.classList.remove('expanded');
    const details = card.querySelector('.daily-card-details');
    if (details) details.style.maxHeight = '0px';
  });
  
  // Expand only target card if it wasn't already expanded
  if (targetCard && !isExpanded) {
    targetCard.classList.add('expanded');
    const details = targetCard.querySelector('.daily-card-details');
    if (details) {
      details.style.maxHeight = '2000px';
      
      // Auto-initialize chart if empty
      if (!activeForecastTabMetrics[dayIdx]) {
        toggleForecastChartMetric(dayIdx, 'temp');
      }
    }
  }
}

async function updateWeatherUI() {
  const isHi = state.language === 'hi';
  const locBeforeFetch = state.location;
  
  // Get weather (either live via Open-Meteo or mock fallback)
  const w = await generateLocationWeather(state.location, state.language);

  // Prevent race conditions
  if (state.location !== locBeforeFetch) return;

  const homeTemp = document.getElementById('home-banner-temp');
  if (homeTemp) homeTemp.innerText = w.temp;

  const homeSub = document.getElementById('home-banner-sub');
  if (homeSub) homeSub.innerText = isHi ? w.subText_hi : w.subText_en;

  const homeIcon = document.getElementById('home-banner-icon');
  if (homeIcon) homeIcon.innerText = w.icon;

  const homeAdv = document.getElementById('home-banner-advisory');
  if (homeAdv) homeAdv.innerText = isHi ? w.sprayDesc_hi : w.sprayDesc_en;

  // ──── REDESIGNED WEATHER DASHBOARD UI UPDATES ────
  
  // 1. Dynamic Hero Card Background & Particle Setup
  const heroCard = document.getElementById('weather-hero-card');
  if (heroCard) {
    // Reset background classes
    heroCard.className = '';
    
    const conditionStr = w.condition_en.toLowerCase();
    let bgClass = 'weather-bg-sunny';
    let cloudHtml = '';
    let rainHtml = '';
    let particleHtml = '';
    
    if (conditionStr.includes('rain') || conditionStr.includes('drizzle')) {
      bgClass = 'weather-bg-rainy';
      rainHtml = Array.from({length: 25}, () => {
        const left = Math.random() * 100;
        const delay = Math.random() * 1.5;
        const duration = 0.8 + Math.random() * 0.5;
        return `<div class="rain-drop" style="left:${left}%; animation-delay:${delay}s; animation-duration:${duration}s;"></div>`;
      }).join('');
    } else if (conditionStr.includes('cloud')) {
      bgClass = 'weather-bg-cloudy';
      cloudHtml = `
        <div class="animated-cloud" style="top:10%; animation-duration:40s; font-size:90px;">☁️</div>
        <div class="animated-cloud" style="top:35%; animation-duration:55s; font-size:75px; animation-delay:-10s;">☁️</div>
      `;
    } else if (conditionStr.includes('thunder') || conditionStr.includes('storm')) {
      bgClass = 'weather-bg-stormy';
      rainHtml = Array.from({length: 35}, () => {
        const left = Math.random() * 100;
        const delay = Math.random() * 1.2;
        return `<div class="rain-drop" style="left:${left}%; animation-delay:${delay}s; background:rgba(255,255,255,0.65);"></div>`;
      }).join('');
    } else if (conditionStr.includes('fog') || conditionStr.includes('mist')) {
      bgClass = 'weather-bg-foggy';
    } else if (new Date().getHours() < 6 || new Date().getHours() > 18) {
      bgClass = 'weather-bg-night';
      particleHtml = Array.from({length: 12}, () => {
        const left = Math.random() * 100;
        const top = Math.random() * 80;
        const delay = Math.random() * 4;
        return `<div class="floating-particle" style="left:${left}%; top:${top}%; animation-delay:${delay}s; background:#fff;"></div>`;
      }).join('');
    } else {
      // Sunny particle glow
      particleHtml = Array.from({length: 15}, () => {
        const left = Math.random() * 100;
        const top = Math.random() * 80;
        const delay = Math.random() * 5;
        return `<div class="floating-particle" style="left:${left}%; top:${top}%; animation-delay:${delay}s; background:rgba(255,235,59,0.55);"></div>`;
      }).join('');
    }
    
    heroCard.classList.add(bgClass);
    
    const cloudsContainer = document.getElementById('hero-cloud-layer');
    if (cloudsContainer) cloudsContainer.innerHTML = cloudHtml;
    
    const rainContainer = document.getElementById('hero-rain-layer');
    if (rainContainer) rainContainer.innerHTML = rainHtml;
    
    const particlesContainer = document.getElementById('hero-particle-layer');
    if (particlesContainer) particlesContainer.innerHTML = particleHtml;
  }
  
  // 2. Hero Weather Info
  const heroIcon = document.getElementById('weather-tab-icon');
  if (heroIcon) heroIcon.innerText = w.icon;
  
  const heroTemp = document.getElementById('weather-tab-temp');
  if (heroTemp) heroTemp.innerText = w.temp;
  
  const heroCond = document.getElementById('weather-tab-condition');
  if (heroCond) heroCond.innerText = isHi ? w.condition_hi : w.condition_en;
  
  const heroDetail = document.getElementById('weather-tab-detail');
  if (heroDetail) {
    heroDetail.innerText = isHi 
      ? `महसूस तापमान ${w.feelsLike} • नमी ${w.humidity}% • ${w.nextRain}`
      : `Feels Like ${w.feelsLike} • Humidity ${w.humidity}% • ${w.nextRain}`;
  }
  
  const lastUpdatedLabel = document.getElementById('weather-last-updated-time');
  if (lastUpdatedLabel) {
    lastUpdatedLabel.innerText = new Date().toLocaleTimeString(isHi ? 'hi-IN' : 'en-US', { hour: '2-digit', minute: '2-digit' });
  }
  
  // 3. Grid Metrics Cards
  const valWind = document.getElementById('hero-val-wind');
  if (valWind) valWind.innerText = `${w.windSpeed} km/h ${w.windDirection}`;
  
  const valHum = document.getElementById('hero-val-humidity');
  if (valHum) valHum.innerText = `${w.humidity}%`;
  
  const valUv = document.getElementById('hero-val-uv');
  if (valUv) {
    const uvText = w.uvIndex < 3 ? (isHi ? 'कम' : 'Low') : (w.uvIndex < 6 ? (isHi ? 'मध्यम' : 'Mod') : (isHi ? 'उच्च' : 'High'));
    valUv.innerText = `${w.uvIndex} (${uvText})`;
  }
  
  const valAqi = document.getElementById('hero-val-aqi');
  if (valAqi) {
    const aqiText = w.aqi < 50 ? (isHi ? 'अच्छा' : 'Good') : (w.aqi < 100 ? (isHi ? 'संतोषजनक' : 'Satisfactory') : (isHi ? 'खराब' : 'Poor'));
    valAqi.innerText = `${w.aqi} (${aqiText})`;
  }
  
  const valPressure = document.getElementById('hero-val-pressure');
  if (valPressure) valPressure.innerText = `${w.pressure} hPa`;
  
  const valVisibility = document.getElementById('hero-val-visibility');
  if (valVisibility) valVisibility.innerText = `${w.visibility} km`;
  
  const valDewpoint = document.getElementById('hero-val-dewpoint');
  if (valDewpoint) valDewpoint.innerText = `${w.dewPoint}°C`;
  
  const valMoon = document.getElementById('hero-val-moon');
  if (valMoon) valMoon.innerText = w.moonPhase;
  
  // 4. Render Weather Alerts if severe
  const alertContainer = document.getElementById('weather-alerts-container');
  if (alertContainer) {
    if (w.rainChance > 75 || w.windSpeed > 22) {
      const alertTitle = w.windSpeed > 22 
        ? (isHi ? '⚠️ तेज हवा की चेतावनी' : '⚠️ High Wind Advisory')
        : (isHi ? '⚠️ भारी बारिश की चेतावनी' : '⚠️ Heavy Rain Alert');
      const alertDesc = w.windSpeed > 22
        ? (isHi ? 'हवा की गति 22 किमी/घंटा से अधिक है। छिड़काव और सिंचाई रोकें।' : 'Wind speeds exceed 22 km/h. Avoid foliar spray or open irrigation.')
        : (isHi ? 'आज भारी वर्षा की संभावना है। खेतों में जल निकासी तैयार रखें।' : 'High precipitation probability. Ensure fields have proper drainage.');
        
      alertContainer.innerHTML = `
        <div style="background:#fffbeb; border:1.5px solid #fef3c7; border-radius:12px; padding:12px 14px; display:flex; justify-content:space-between; align-items:flex-start; box-shadow:var(--shadow-sm);">
          <div>
            <div style="font-size:13px; font-weight:800; color:#b45309; margin-bottom:2px;">${alertTitle}</div>
            <div style="font-size:11px; color:#78350f; line-height:1.4;">${alertDesc}</div>
          </div>
          <button onclick="document.getElementById('weather-alerts-container').style.display='none'" style="background:none; border:none; color:#b45309; cursor:pointer; font-size:14px; font-weight:700;">×</button>
        </div>
      `;
      alertContainer.style.display = 'block';
    } else {
      alertContainer.style.display = 'none';
    }
  }

  // 5. Render Hourly Track List
  const hourlyWrapper = document.getElementById('weather-hourly-slider-container');
  if (hourlyWrapper && w.hourly) {
    hourlyWrapper.innerHTML = w.hourly.map((h, i) => `
      <div class="hourly-forecast-card ${i === 0 ? 'active' : ''}">
        <span class="hourly-time" style="font-size:10px; font-weight:600; color:var(--text-secondary-light);">${h.time.split(' ')[0]} ${h.time.split(' ')[1] || ''}</span>
        <span style="font-size:20px; margin:2px 0;">${h.icon}</span>
        <span class="hourly-temp" style="font-size:13px; font-weight:750; color:var(--text-primary-light);">${h.temp}°</span>
        <span style="font-size:9px; font-weight:600; color:var(--accent-blue);"><i class="fa-solid fa-droplet" style="font-size:7px;"></i> ${h.rainChance}%</span>
      </div>
    `).join('');
  }

  // 6. Render Farming Insights Guidelines
  const insightsContainer = document.getElementById('weather-farming-insights-container');
  if (insightsContainer) {
    const sprayValText = isHi ? w.sprayVal_hi : w.sprayVal_en;
    const sprayDescText = isHi ? w.sprayDesc_hi : w.sprayDesc_en;
    const moistureValText = isHi ? w.moistureVal_hi : w.moistureVal_en;
    const moistureDescText = isHi ? w.moistureDesc_hi : w.moistureDesc_en;
    
    // Dynamic rain advisory
    let rainInsightTitle = isHi ? '✅ वर्षा प्रभाव: सुरक्षित' : '✅ Rainfall Impact: Safe';
    let rainInsightDesc = isHi ? 'मौसम शुष्क है, कटाई और बुवाई के काम सुरक्षित रूप से जारी रखें।' : 'Weather is dry, harvesting and field work can proceed safely.';
    let rainBadgeColor = 'var(--primary-600)';
    if (w.rainChance > 60) {
      rainInsightTitle = isHi ? '⚠️ भारी बारिश प्रभाव: सिंचाई रोकें' : '⚠️ Rainfall Impact: Hold Irrigation';
      rainInsightDesc = isHi ? 'भारी बारिश की संभावना है। सिंचाई स्थगित करें और खाद के बहने से बचें।' : 'High chance of rain. Pause irrigation scheduling to prevent runoff.';
      rainBadgeColor = 'var(--accent-red)';
    } else if (w.rainChance > 30) {
      rainInsightTitle = isHi ? '🟡 हल्की बारिश की संभावना: सतर्क रहें' : '🟡 Rain Alert: Be Cautious';
      rainInsightDesc = isHi ? 'हल्की फुहार संभव है। फसल के काम रोकें यदि बादल काले होते हैं।' : 'Light rain is possible. Keep watch on sky cover before field operations.';
      rainBadgeColor = 'var(--accent-gold)';
    }
    
    insightsContainer.innerHTML = `
      <div style="background:var(--surface-light); border:1.5px solid var(--border-light); border-radius:12px; padding:14px; display:flex; flex-direction:column; gap:8px; box-shadow:var(--shadow-sm);">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <strong style="font-size:13px; color:var(--text-primary-light);"><i class="fa-solid fa-spray-can-sparkles"></i> ${isHi ? 'कीटनाशक छिड़काव सलाहकार' : 'Pesticide Spray Advisory'}</strong>
          <span style="font-size:10px; background:var(--primary-50); color:var(--primary-700); padding:2px 8px; border-radius:10px; font-weight:700;">${isHi ? 'उच्च प्राथमिकता' : 'High Priority'}</span>
        </div>
        <div style="font-size:14px; font-weight:800; color:var(--primary-700);">${sprayValText}</div>
        <div style="font-size:11px; color:var(--text-secondary-light); line-height:1.4;">${sprayDescText}</div>
      </div>

      <div style="background:var(--surface-light); border:1.5px solid var(--border-light); border-radius:12px; padding:14px; display:flex; flex-direction:column; gap:8px; box-shadow:var(--shadow-sm);">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <strong style="font-size:13px; color:var(--text-primary-light);"><i class="fa-solid fa-water"></i> ${isHi ? 'सिंचाई और मिट्टी की नमी' : 'Irrigation & Soil Advisory'}</strong>
          <span style="font-size:10px; background:var(--primary-50); color:var(--primary-700); padding:2px 8px; border-radius:10px; font-weight:700;">${isHi ? 'मध्यम प्राथमिकता' : 'Medium Priority'}</span>
        </div>
        <div style="font-size:14px; font-weight:800; color:var(--accent-blue);">${moistureValText}</div>
        <div style="font-size:11px; color:var(--text-secondary-light); line-height:1.4;">${moistureDescText}</div>
      </div>

      <div style="background:var(--surface-light); border:1.5px solid var(--border-light); border-radius:12px; padding:14px; display:flex; flex-direction:column; gap:8px; box-shadow:var(--shadow-sm);">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <strong style="font-size:13px; color:var(--text-primary-light);"><i class="fa-solid fa-cloud-showers-water"></i> ${isHi ? 'वर्षा और फील्ड वर्क' : 'Rain & Field Operations'}</strong>
          <span style="font-size:10px; background:${rainBadgeColor}15; color:${rainBadgeColor}; padding:2px 8px; border-radius:10px; font-weight:700;">${isHi ? 'सलाहकार' : 'Advisory'}</span>
        </div>
        <div style="font-size:14px; font-weight:800; color:${rainBadgeColor};">${rainInsightTitle}</div>
        <div style="font-size:11px; color:var(--text-secondary-light); line-height:1.4;">${rainInsightDesc}</div>
      </div>
    `;
  }

  state.forecastData = w.forecast;
  renderForecast();
}

// ==================== SINGLE UNIFIED PROFILE EDIT (NAME & LAND AREA TOGETHER) ====================
function toggleUnifiedProfileEdit() {
  const form = document.getElementById('unified-profile-form');
  const editBtn = document.getElementById('edit-unified-profile-btn');
  const nameInput = document.getElementById('unified-name-input');
  const sizeInput = document.getElementById('unified-size-input');

  if (!form || !nameInput || !sizeInput) return;

  if (form.style.display === 'none' || form.style.display === '') {
    form.style.display = 'block';
    if (editBtn) editBtn.style.display = 'none';
    nameInput.value = state.farmerName[state.language];
    sizeInput.value = state.farmSize;
    nameInput.focus();
  } else {
    cancelUnifiedProfileEdit();
  }
}

function saveUnifiedProfile() {
  const nameInput = document.getElementById('unified-name-input');
  const sizeInput = document.getElementById('unified-size-input');

  if (nameInput && nameInput.value.trim()) {
    state.farmerName[state.language] = nameInput.value.trim();
  }

  if (sizeInput && sizeInput.value.trim()) {
    state.farmSize = sizeInput.value.trim();
    localStorage.setItem('khetify_farm_size', state.farmSize);
  }

  const nameDisplay = document.getElementById('farmer-name-display');
  if (nameDisplay) nameDisplay.innerText = state.farmerName[state.language];

  updateFarmSizeUI();
  cancelUnifiedProfileEdit();
}

function cancelUnifiedProfileEdit() {
  const form = document.getElementById('unified-profile-form');
  const editBtn = document.getElementById('edit-unified-profile-btn');
  if (form) form.style.display = 'none';
  if (editBtn) editBtn.style.display = 'inline-flex';
}

function updateFarmSizeUI() {
  const farmDisplay = document.getElementById('profile-farm-size-display');
  if (farmDisplay) farmDisplay.innerText = state.farmSize;

  const farmSetting = document.getElementById('profile-farm-size-setting');
  if (farmSetting) farmSetting.innerText = state.farmSize;
}

// ==================== SCAN HISTORY MANAGEMENT ====================
function renderScanHistory() {
  const section = document.getElementById('scan-history-section');
  const scrollContainer = document.getElementById('scan-history-scroll');

  if (!section || !scrollContainer) return;

  if (!state.scansHistory || state.scansHistory.length === 0) {
    section.style.display = 'none';
    return;
  }

  section.style.display = 'block';
  scrollContainer.innerHTML = state.scansHistory.map(item => `
    <div class="scan-history-card ${state.activeScanId === item.id ? 'active' : ''}" onclick="selectHistoryScan(${item.id})">
      <img src="${item.imageSrc}" alt="Scan History">
      <button class="delete-thumb-btn" onclick="deleteHistoryScan(${item.id}, event)" title="Remove from history">
        <i class="fa-solid fa-xmark"></i>
      </button>
    </div>
  `).join('');
}

function selectHistoryScan(id) {
  const scan = state.scansHistory.find(s => s.id === id);
  if (!scan) return;

  state.activeScanId = id;

  const previewImg = document.getElementById('scanner-preview-img');
  const boxContent = document.getElementById('scanner-box-content');
  const actionRow = document.getElementById('scanner-action-buttons');

  if (previewImg && boxContent) {
    previewImg.src = scan.imageSrc;
    previewImg.style.display = 'block';
    boxContent.style.opacity = '0.1';
  }

  if (actionRow) {
    actionRow.style.display = 'flex';
  }

  renderScanHistory();
  runScannerSimulation(scan.diseaseKey);
}

function deleteHistoryScan(id, event) {
  if (event) event.stopPropagation();
  state.scansHistory = state.scansHistory.filter(s => s.id !== id);
  localStorage.setItem('khetify_scan_history', JSON.stringify(state.scansHistory));

  if (state.activeScanId === id) {
    state.activeScanId = null;
    deleteUploadedPhoto();
  }

  renderScanHistory();
}

function clearScanHistory() {
  state.scansHistory = [];
  state.activeScanId = null;
  localStorage.setItem('khetify_scan_history', JSON.stringify([]));
  renderScanHistory();
  deleteUploadedPhoto();
}

function handleFileUpload(event) {
  const file = event.target.files && event.target.files[0];
  if (!file) return;

  const reader = new FileReader();
  reader.onload = function(e) {
    const imageSrc = e.target.result;
    const previewImg = document.getElementById('scanner-preview-img');
    const boxContent = document.getElementById('scanner-box-content');
    const actionRow = document.getElementById('scanner-action-buttons');

    if (previewImg && boxContent) {
      previewImg.src = imageSrc;
      previewImg.style.display = 'block';
      boxContent.style.opacity = '0.1';
    }

    if (actionRow) {
      actionRow.style.display = 'flex';
    }

    const newScan = {
      id: Date.now(),
      imageSrc: imageSrc,
      diseaseKey: 'rust',
      date: new Date().toLocaleDateString()
    };

    state.activeScanId = newScan.id;
    if (!state.scansHistory) state.scansHistory = [];
    state.scansHistory.unshift(newScan);
    localStorage.setItem('khetify_scan_history', JSON.stringify(state.scansHistory));
    renderScanHistory();

    runScannerSimulation('rust');
  };
  reader.readAsDataURL(file);
}

function runScannerSimulation(diseaseKey = 'rust') {
  const resultCard = document.getElementById('diagnosis-result-card');
  const emptyState = document.getElementById('scanner-empty-state');
  const loadingOverlay = document.getElementById('scanner-loading');

  if (emptyState) emptyState.style.display = 'none';
  if (loadingOverlay) loadingOverlay.style.display = 'flex';

  setTimeout(() => {
    if (loadingOverlay) loadingOverlay.style.display = 'none';
    if (resultCard) resultCard.style.display = 'block';

    const lang = state.language || 'en';
    const db = diseaseDatabase[diseaseKey] || diseaseDatabase['rust'];
    const info = db[lang] || db['en'];

    const titleEl = document.getElementById('diag-disease-name');
    const cropEl = document.getElementById('diag-crop-name');
    const confEl = document.getElementById('diag-confidence');
    const sevEl = document.getElementById('diag-severity');
    const causeEl = document.getElementById('diag-cause');
    const orgEl = document.getElementById('diag-organic');
    const chemEl = document.getElementById('diag-chemical');

    if (titleEl) titleEl.innerText = info.disease;
    if (cropEl) cropEl.innerText = info.crop;
    if (confEl) confEl.innerText = info.confidence;
    if (sevEl) {
      sevEl.innerText = info.severity;
      sevEl.style.color = info.isHealthy ? 'var(--primary-600)' : 'var(--accent-red)';
    }
    if (causeEl) causeEl.innerText = info.cause;
    if (orgEl) orgEl.innerText = info.organicTreatment;
    if (chemEl) chemEl.innerText = info.chemicalControl;

    if (resultCard) {
      resultCard.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }
  }, 600);
}

function deleteUploadedPhoto() {
  const previewImg = document.getElementById('scanner-preview-img');
  const boxContent = document.getElementById('scanner-box-content');
  const actionRow = document.getElementById('scanner-action-buttons');
  const resultCard = document.getElementById('scanner-result-card');
  const emptyState = document.getElementById('scanner-empty-state');
  const fileInput = document.getElementById('leaf-upload-input');

  if (previewImg) {
    previewImg.src = '';
    previewImg.style.display = 'none';
  }
  if (boxContent) boxContent.style.opacity = '1';
  if (actionRow) actionRow.style.display = 'none';
  if (resultCard) resultCard.style.display = 'none';
  if (emptyState) emptyState.style.display = 'block';
  if (fileInput) fileInput.value = '';
}

function toggleEditFarmSize() {
  const currentSize = state.farmSize || '2.5 Acres';
  const newSize = prompt(
    state.language === 'hi' ? 'अपनी जोत / खेत का आकार दर्ज करें (जैसे: 3.5 एकड़):' : 'Enter your farm size (e.g. 3.5 Acres):',
    currentSize
  );
  if (newSize && newSize.trim() !== '') {
    state.farmSize = newSize.trim();
    localStorage.setItem('khetify_farm_size', state.farmSize);
    updateFarmSizeUI();
  }
}

// ==================== ADD CROPS MANAGEMENT ====================
function openAddCropModal() {
  const modal = document.getElementById('add-crop-modal');
  if (modal) {
    modal.style.display = 'flex';
    
    // Clear inputs
    const nameInput = document.getElementById('crop-name-input');
    if (nameInput) {
      nameInput.value = '';
      nameInput.classList.remove('input-changed');
    }
    
    const stageInput = document.getElementById('crop-stage-input');
    if (stageInput) stageInput.value = '';
    
    // Reset emoji hidden input
    const emojiInput = document.getElementById('crop-emoji-input');
    if (emojiInput) emojiInput.value = '🌾';
    
    // Clear active class from all crop preset chips
    const chips = document.querySelectorAll('#add-crop-modal .preset-chip');
    chips.forEach(chip => {
      chip.classList.remove('active');
      chip.setAttribute('aria-pressed', 'false');
    });
  }
}

function closeAddCropModal() {
  const modal = document.getElementById('add-crop-modal');
  if (modal) modal.style.display = 'none';
}

function parseVariety(currentValue) {
  if (!currentValue) return '';
  
  // Normalize spacing
  const val = currentValue.replace(/\s+/g, ' ').trim();
  
  // 1. Check if the value starts with any crop prefix in CROP_MAPPING (with or without emoji)
  for (const emoji of Object.keys(CROP_MAPPING)) {
    const cropInfo = CROP_MAPPING[emoji];
    const prefixes = [
      `${emoji} ${cropInfo.en}`,
      `${emoji} ${cropInfo.hi}`,
      cropInfo.en,
      cropInfo.hi
    ];
    
    for (const prefix of prefixes) {
      if (val.toLowerCase().startsWith(prefix.toLowerCase())) {
        const remainder = val.substring(prefix.length).trim();
        if (remainder) {
          return remainder;
        }
      }
    }
  }
  
  // 2. Fallback: if there are parentheses anywhere in the text, extract the parenthesized part
  const parenMatch = val.match(/\s*(\([^)]+\))/);
  if (parenMatch) {
    return parenMatch[1];
  }
  
  return '';
}

function selectCropEmoji(emoji) {
  // Update hidden emoji input
  const input = document.getElementById('crop-emoji-input');
  if (input) input.value = emoji;

  // Highlight selected preset chip
  const chips = document.querySelectorAll('#add-crop-modal .preset-chip');
  chips.forEach(chip => {
    if (chip.textContent.includes(emoji)) {
      chip.classList.add('active');
      chip.setAttribute('aria-pressed', 'true');
    } else {
      chip.classList.remove('active');
      chip.setAttribute('aria-pressed', 'false');
    }
  });

  // Auto-fill Crop Name & Variety
  const nameInput = document.getElementById('crop-name-input');
  if (nameInput) {
    const lang = state.language || 'en';
    const cropInfo = CROP_MAPPING[emoji];
    const cropName = lang === 'hi' ? cropInfo.hi : cropInfo.en;
    
    const currentValue = nameInput.value;
    const variety = parseVariety(currentValue);
    
    let newValue = `${emoji} ${cropName}`;
    if (variety) {
      newValue += ` ${variety}`;
    }
    
    newValue = newValue.replace(/\s+/g, ' ').trim();
    nameInput.value = newValue;

    // Apply scale animation
    nameInput.classList.remove('input-changed');
    void nameInput.offsetWidth; // Trigger reflow to restart animation
    nameInput.classList.add('input-changed');

    // Focus input and place cursor at the end
    nameInput.focus();
    nameInput.setSelectionRange(newValue.length, newValue.length);
  }
}

function parseCropInput(inputString, defaultEmoji) {
  let str = inputString.trim();
  let emoji = defaultEmoji || '🌾';
  
  // Extract emoji if present at the start
  const emojiRegex = /^([\u2700-\u27BF]|[\uE000-\uF8FF]|\uD83C[\uDC00-\uDFFF]|\uD83D[\uDC00-\uDFFF]|[\u2011-\u26FF]|\uD83E[\uDD10-\uDDFF])\s*/;
  const matchEmoji = str.match(emojiRegex);
  if (matchEmoji) {
    emoji = matchEmoji[1];
    str = str.replace(emojiRegex, '').trim();
  }
  
  // Extract variety in parentheses
  let name = str;
  let variety = '';
  const parenMatch = str.match(/\s*(\([^)]+\))/);
  if (parenMatch) {
    variety = parenMatch[1].replace(/[()]/g, '').trim();
    name = str.replace(parenMatch[1], '').trim();
  } else {
    for (const key of Object.keys(CROP_MAPPING)) {
      const info = CROP_MAPPING[key];
      const names = [info.en, info.hi];
      for (const n of names) {
        if (str.toLowerCase().startsWith(n.toLowerCase() + ' ')) {
          name = n;
          variety = str.substring(n.length).trim();
          break;
        }
      }
    }
  }
  
  return { emoji, name, variety };
}

function showToast(message, type = 'success') {
  let container = document.getElementById('toast-container');
  if (!container) {
    container = document.createElement('div');
    container.id = 'toast-container';
    container.className = 'toast-container';
    document.body.appendChild(container);
  }
  
  const toast = document.createElement('div');
  toast.className = `toast ${type}`;
  
  let icon = '🔔';
  if (type === 'success') icon = '✅';
  else if (type === 'error') icon = '❌';
  else if (type === 'warning') icon = '⚠️';
  else if (type === 'info') icon = 'ℹ️';
  
  toast.innerHTML = `
    <span>${icon}</span>
    <span>${message}</span>
  `;
  
  container.appendChild(toast);
  
  setTimeout(() => {
    toast.classList.add('fade-out');
    setTimeout(() => {
      toast.remove();
      if (container.children.length === 0) {
        container.remove();
      }
    }, 300);
  }, 3000);
}

function saveCropsToLocalStorage() {
  localStorage.setItem('khetify_active_crops', JSON.stringify(state.activeCrops));
}

function saveNewCrop() {
  const nameInput = document.getElementById('crop-name-input');
  const emojiInput = document.getElementById('crop-emoji-input');
  const stageInput = document.getElementById('crop-stage-input');
  const waterInput = document.getElementById('crop-water-input');

  if (!nameInput || !nameInput.value.trim()) {
    showToast(state.language === 'hi' ? 'कृपया फसल का नाम दर्ज करें।' : 'Please enter crop name.', 'error');
    return;
  }

  const rawInput = nameInput.value.trim();
  const selectedEmoji = emojiInput ? emojiInput.value : '🌾';
  const parsed = parseCropInput(rawInput, selectedEmoji);

  if (!parsed.name) {
    showToast(state.language === 'hi' ? 'फसल का नाम अमान्य है।' : 'Invalid crop name.', 'error');
    return;
  }

  let days = 1;
  let stageText = stageInput ? stageInput.value.trim() : '';
  const dayMatch = stageText.match(/Day\s*(\d+)/i) || stageText.match(/दिन\s*(\d+)/);
  if (dayMatch) {
    days = parseInt(dayMatch[1]);
    stageText = stageText.replace(/Day\s*\d+/i, '').replace(/दिन\s*\d+/, '').replace(/•/g, '').trim();
  } else {
    if (!stageText) {
      stageText = state.language === 'hi' ? 'बुवाई' : 'Sowing';
    }
  }

  const isDry = waterInput && waterInput.value === 'dry';
  const progress = Math.min(100, Math.max(5, Math.round(days * 1.2)));

  const newCrop = {
    id: 'crop-' + Date.now(),
    name_en: state.language === 'hi' ? '' : parsed.name,
    name_hi: state.language === 'hi' ? parsed.name : '',
    variety_en: state.language === 'hi' ? '' : parsed.variety,
    variety_hi: state.language === 'hi' ? parsed.variety : '',
    emoji: parsed.emoji,
    stage_en: state.language === 'hi' ? '' : stageText,
    stage_hi: state.language === 'hi' ? stageText : '',
    daysSown: days,
    progress: progress,
    water_en: isDry ? 'Watering: Needs Irrigation ⚠️' : 'Watering: Moist',
    water_hi: isDry ? 'सिंचाई: पानी की ज़रूरत ⚠️' : 'सिंचाई: नम',
    waterAlert: isDry,
    healthStatus: 'healthy',
    health_en: 'Healthy',
    health_hi: 'स्वस्थ',
    location_en: 'Field #1',
    location_hi: 'खेत #1',
    notes: '',
    lastUpdated: new Date().toISOString().split('T')[0],
    archived: false
  };

  if (state.language === 'hi') {
    newCrop.name_en = parsed.name;
    newCrop.variety_en = parsed.variety;
    newCrop.stage_en = stageText;
  } else {
    newCrop.name_hi = parsed.name;
    newCrop.variety_hi = parsed.variety;
    newCrop.stage_hi = stageText;
  }

  state.activeCrops.unshift(newCrop);
  saveCropsToLocalStorage();
  renderCrops();
  closeAddCropModal();

  nameInput.value = '';
  if (stageInput) stageInput.value = '';
  showToast(state.language === 'hi' ? 'फसल सफलतापूर्वक जोड़ी गई!' : 'Crop added successfully!', 'success');
}

// ==================== ADD / EDIT / DELETE SCHEDULE MANAGEMENT ====================

function saveCalendarToLocalStorage() {
  localStorage.setItem('khetify_calendar', JSON.stringify(state.calendarData));
}

function openAddScheduleModal(scheduleId) {
  const modal = document.getElementById('add-schedule-modal');
  if (!modal) return;

  const titleInput = document.getElementById('schedule-title-input');
  const dayInput = document.getElementById('schedule-day-input');
  const monthInput = document.getElementById('schedule-month-input');
  const descInput = document.getElementById('schedule-desc-input');
  const priorityInput = document.getElementById('schedule-priority-input');
  const reminderInput = document.getElementById('schedule-reminder-input');
  const modalTitle = modal.querySelector('[data-i18n="addScheduleTitle"]');

  if (scheduleId) {
    // EDIT MODE
    const schedule = state.calendarData.find(s => s.id === scheduleId);
    if (!schedule) return;
    state.editingScheduleId = scheduleId;
    if (titleInput) titleInput.value = (state.language === 'hi' ? schedule.title_hi : schedule.title_en) || '';
    if (dayInput) dayInput.value = schedule.day || '';
    if (monthInput) monthInput.value = (state.language === 'hi' ? schedule.month_hi : schedule.month_en) || '';
    if (descInput) descInput.value = (state.language === 'hi' ? schedule.desc_hi : schedule.desc_en) || '';
    if (priorityInput) priorityInput.value = schedule.isUrgent ? 'urgent' : 'normal';
    if (reminderInput) reminderInput.value = schedule.reminder || '1440';
    if (modalTitle) modalTitle.textContent = state.language === 'hi' ? 'शेड्यूल संपादित करें' : 'Edit Schedule';
  } else {
    // ADD MODE
    state.editingScheduleId = null;
    if (titleInput) titleInput.value = '';
    if (dayInput) dayInput.value = '';
    if (monthInput) monthInput.value = '';
    if (descInput) descInput.value = '';
    if (priorityInput) priorityInput.value = 'normal';
    if (reminderInput) reminderInput.value = '1440';
    if (modalTitle) modalTitle.textContent = state.language === 'hi' ? 'खेती शेड्यूल जोड़ें' : 'Add Farming Schedule';
  }

  modal.style.display = 'flex';
}

function closeAddScheduleModal() {
  const modal = document.getElementById('add-schedule-modal');
  if (modal) modal.style.display = 'none';
  state.editingScheduleId = null;
}

function saveNewSchedule() {
  const titleInput = document.getElementById('schedule-title-input');
  const dayInput = document.getElementById('schedule-day-input');
  const monthInput = document.getElementById('schedule-month-input');
  const descInput = document.getElementById('schedule-desc-input');
  const priorityInput = document.getElementById('schedule-priority-input');
  const reminderInput = document.getElementById('schedule-reminder-input');

  if (!titleInput || !titleInput.value.trim()) {
    showToast(state.language === 'hi' ? 'कृपया कार्यक्रम का नाम लिखें।' : 'Please enter schedule event title.', 'error');
    return;
  }

  const title = titleInput.value.trim();
  const day = dayInput && dayInput.value.trim() ? dayInput.value.trim() : '28';
  const month = monthInput && monthInput.value.trim() ? monthInput.value.trim() : (state.language === 'hi' ? 'जुला' : 'JUL');
  const desc = descInput && descInput.value.trim() ? descInput.value.trim() : (state.language === 'hi' ? 'समय पर कार्य पूरा करें' : 'Complete task on schedule');
  const isUrgent = priorityInput && priorityInput.value === 'urgent';
  const reminder = reminderInput ? reminderInput.value : '1440';

  if (state.editingScheduleId) {
    // UPDATE existing schedule
    const idx = state.calendarData.findIndex(s => s.id === state.editingScheduleId);
    if (idx !== -1) {
      state.calendarData[idx] = {
        ...state.calendarData[idx],
        day, month_en: month, month_hi: month,
        title_en: title, title_hi: title,
        desc_en: desc, desc_hi: desc,
        isUrgent, reminder
      };
      scheduleReminderForEvent(state.calendarData[idx]);
    }
    showToast(state.language === 'hi' ? 'शेड्यूल सफलतापूर्वक अपडेट किया गया।' : 'Schedule updated successfully.', 'success');
  } else {
    // CREATE new schedule
    const newSchedule = {
      id: 'sched-' + Date.now(),
      day, month_en: month, month_hi: month,
      title_en: title, title_hi: title,
      desc_en: desc, desc_hi: desc,
      isUrgent, reminder
    };
    state.calendarData.unshift(newSchedule);
    scheduleReminderForEvent(newSchedule);
    showToast(state.language === 'hi' ? 'शेड्यूल सफलतापूर्वक जोड़ा गया!' : 'Schedule added successfully!', 'success');
  }

  saveCalendarToLocalStorage();
  renderCalendarEvents();
  closeAddScheduleModal();
  state.editingScheduleId = null;
}

// ---------- DELETE SCHEDULE ----------
function openDeleteScheduleModal(scheduleId) {
  const schedule = state.calendarData.find(s => s.id === scheduleId);
  if (!schedule) return;
  state.deleteTargetScheduleId = scheduleId;
  const nameEl = document.getElementById('delete-schedule-name');
  if (nameEl) nameEl.textContent = state.language === 'hi' ? schedule.title_hi : schedule.title_en;
  const modal = document.getElementById('delete-schedule-modal');
  if (modal) modal.style.display = 'flex';
}

function closeDeleteScheduleModal() {
  const modal = document.getElementById('delete-schedule-modal');
  if (modal) modal.style.display = 'none';
  state.deleteTargetScheduleId = null;
}

function confirmDeleteScheduleAction() {
  if (!state.deleteTargetScheduleId) return;
  // Clear any pending reminder
  if (reminderHandles[state.deleteTargetScheduleId]) {
    clearTimeout(reminderHandles[state.deleteTargetScheduleId]);
    delete reminderHandles[state.deleteTargetScheduleId];
  }
  state.calendarData = state.calendarData.filter(s => s.id !== state.deleteTargetScheduleId);
  saveCalendarToLocalStorage();
  renderCalendarEvents();
  closeDeleteScheduleModal();
  showToast(state.language === 'hi' ? 'शेड्यूल सफलतापूर्वक हटाया गया।' : 'Schedule deleted successfully.', 'success');
}

// ---------- SMART REMINDERS ----------
function scheduleReminderForEvent(schedule) {
  if (!schedule || !schedule.id) return;
  // Clear previous reminder for this event
  if (reminderHandles[schedule.id]) {
    clearTimeout(reminderHandles[schedule.id]);
    delete reminderHandles[schedule.id];
  }
  const reminderMinutes = parseInt(schedule.reminder || '1440', 10);
  // Build a rough target date from day + month
  const now = new Date();
  const monthMap = { 'JAN': 0, 'FEB': 1, 'MAR': 2, 'APR': 3, 'MAY': 4, 'JUN': 5, 'JUL': 6, 'AUG': 7, 'SEP': 8, 'OCT': 9, 'NOV': 10, 'DEC': 11 };
  const monthStr = (schedule.month_en || 'JUL').toUpperCase().substring(0, 3);
  const monthIdx = monthMap[monthStr] !== undefined ? monthMap[monthStr] : now.getMonth();
  const dayNum = parseInt(schedule.day, 10) || now.getDate();
  const eventDate = new Date(now.getFullYear(), monthIdx, dayNum, 8, 0, 0); // default 8 AM
  const reminderDate = new Date(eventDate.getTime() - reminderMinutes * 60 * 1000);
  const msUntil = reminderDate.getTime() - Date.now();
  if (msUntil <= 0) return; // already passed
  // Cap at 24 hours to avoid setTimeout overflow issues
  const cappedMs = Math.min(msUntil, 24 * 60 * 60 * 1000);
  reminderHandles[schedule.id] = setTimeout(() => {
    fireScheduleNotification(schedule);
    delete reminderHandles[schedule.id];
  }, cappedMs);
}

function fireScheduleNotification(schedule) {
  const title = state.language === 'hi'
    ? `🌾 खेती रिमाइंडर: ${schedule.title_hi}`
    : `🌾 Farm Reminder: ${schedule.title_en}`;
  const body = state.language === 'hi'
    ? `${schedule.desc_hi} — ${schedule.day} ${schedule.month_hi}`
    : `${schedule.desc_en} — ${schedule.day} ${schedule.month_en}`;

  // Try browser Notification API
  if ('Notification' in window) {
    if (Notification.permission === 'granted') {
      new Notification(title, { body, icon: 'favicon.ico' });
    } else if (Notification.permission !== 'denied') {
      Notification.requestPermission().then(perm => {
        if (perm === 'granted') new Notification(title, { body, icon: 'favicon.ico' });
      });
    }
  }
  // Also show an in-app toast
  showToast(title, 'info');
}

function initScheduleReminders() {
  state.calendarData.forEach(ev => scheduleReminderForEvent(ev));
  // Request notification permission early
  if ('Notification' in window && Notification.permission === 'default') {
    Notification.requestPermission();
  }
}

// Dynamic Rendering Functions
function renderCrops() {
  const container = document.getElementById('crops-scroll-container');
  if (!container) return;

  const isHi = state.language === 'hi';
  const filterVal = document.getElementById('crop-status-filter') ? document.getElementById('crop-status-filter').value : 'active';
  
  // Filter active vs archived
  const cropsToShow = state.activeCrops.filter(crop => {
    if (filterVal === 'archived') {
      return crop.archived === true;
    } else {
      return !crop.archived;
    }
  });

  if (cropsToShow.length === 0) {
    container.innerHTML = `
      <div style="grid-column: 1/-1; text-align:center; padding:32px 16px; color:var(--text-secondary-light); font-size:13px; background:var(--surface-light); border:1px solid var(--border-light); border-radius:var(--radius-md);">
        <i class="fa-solid fa-folder-open" style="font-size:32px; color:var(--border-light); margin-bottom:8px; display:block;"></i>
        ${isHi ? 'इस श्रेणी में कोई फसल नहीं मिली।' : 'No crops found in this category.'}
      </div>
    `;
    return;
  }

  container.innerHTML = cropsToShow.map(crop => {
    const cropName = isHi ? (crop.name_hi || crop.name_en) : (crop.name_en || crop.name_hi);
    const cropVariety = isHi ? (crop.variety_hi || crop.variety_en || '') : (crop.variety_en || crop.variety_hi || '');
    const cropStage = isHi ? (crop.stage_hi || crop.stage_en) : (crop.stage_en || crop.stage_hi);
    const formattedVariety = cropVariety ? `(${cropVariety})` : '';
    
    const wateringStatus = isHi ? (crop.water_hi || 'नम') : (crop.water_en || 'Moist');
    const healthStatusText = isHi ? (crop.health_hi || 'स्वस्थ') : (crop.health_en || 'Healthy');
    
    const formattedDate = crop.lastUpdated ? formatDate(crop.lastUpdated, isHi) : '';

    return `
      <div class="premium-crop-card" onclick="openCropDetails('${crop.id}')">
        <div class="crop-card-header">
          <span class="crop-emoji">${crop.emoji}</span>
          <div class="crop-title-group">
            <div class="crop-name">${cropName}</div>
            <div class="crop-variety">${formattedVariety}</div>
          </div>
          <!-- Action Menu -->
          <div class="crop-card-menu-wrapper" onclick="event.stopPropagation()">
            <button class="crop-menu-trigger-btn" onclick="toggleCropMenu(event, '${crop.id}')" aria-label="Crop Actions" aria-pressed="false">
              <i class="fa-solid fa-ellipsis-vertical"></i>
            </button>
            <div id="crop-menu-${crop.id}" class="crop-dropdown-menu">
              <button onclick="openEditCropModal('${crop.id}')"><i class="fa-solid fa-pen"></i> ${isHi ? 'संपादित करें' : 'Edit Crop'}</button>
              <button onclick="toggleArchiveCrop('${crop.id}')"><i class="fa-solid fa-box-archive"></i> ${crop.archived ? (isHi ? 'सक्रिय करें' : 'Unarchive') : (isHi ? 'आर्काइव करें' : 'Archive')}</button>
              <button onclick="confirmDeleteCrop('${crop.id}')" class="delete-action"><i class="fa-solid fa-trash-can"></i> ${isHi ? 'हटाएं' : 'Delete Crop'}</button>
            </div>
          </div>
        </div>
        
        <div class="crop-info-grid">
          <div class="info-item">
            <span class="info-label" data-i18n="growthStageLabel">Stage</span>
            <span class="info-value">${cropStage}</span>
          </div>
          <div class="info-item">
            <span class="info-label" data-i18n="daysSownLabel">Days Sown</span>
            <span class="info-value">${crop.daysSown || 1} ${isHi ? 'दिन' : 'Days'}</span>
          </div>
        </div>
        
        <div class="crop-status-chips">
          <span class="status-chip ${crop.waterAlert ? 'alert' : 'success'}">
            <i class="fa-solid ${crop.waterAlert ? 'fa-droplet-slash' : 'fa-droplet'}"></i>
            ${wateringStatus}
          </span>
          <span class="status-chip ${crop.healthStatus || 'healthy'}">
            <i class="fa-solid ${crop.healthStatus === 'healthy' ? 'fa-heart-pulse' : 'fa-triangle-exclamation'}"></i>
            ${healthStatusText}
          </span>
        </div>
        <div class="crop-card-footer-meta">
          <span data-i18n="lastUpdatedLabel">Updated</span>: ${formattedDate}
        </div>
      </div>
    `;
  }).join('');
}

function toggleCropMenu(event, id) {
  event.stopPropagation();
  
  // Close any other open dropdowns first
  const activeMenus = document.querySelectorAll('.crop-dropdown-menu.active');
  activeMenus.forEach(menu => {
    if (menu.id !== `crop-menu-${id}`) {
      menu.classList.remove('active');
      menu.previousElementSibling.setAttribute('aria-pressed', 'false');
    }
  });

  const menu = document.getElementById(`crop-menu-${id}`);
  if (menu) {
    const isShowing = menu.classList.contains('active');
    menu.classList.toggle('active', !isShowing);
    event.currentTarget.setAttribute('aria-pressed', !isShowing ? 'true' : 'false');
  }
}

function openEditCropModal(id) {
  const crop = state.activeCrops.find(c => c.id === id);
  if (!crop) return;

  const modal = document.getElementById('edit-crop-modal');
  if (modal) {
    document.getElementById('edit-crop-id-input').value = crop.id;
    document.getElementById('edit-crop-name-input').value = state.language === 'hi' ? (crop.name_hi || crop.name_en) : (crop.name_en || crop.name_hi);
    document.getElementById('edit-crop-variety-input').value = state.language === 'hi' ? (crop.variety_hi || crop.variety_en || '') : (crop.variety_en || crop.variety_hi || '');
    document.getElementById('edit-crop-stage-input').value = state.language === 'hi' ? (crop.stage_hi || crop.stage_en) : (crop.stage_en || crop.stage_hi);
    document.getElementById('edit-crop-days-input').value = crop.daysSown || 1;
    document.getElementById('edit-crop-water-input').value = crop.waterAlert ? 'dry' : 'moist';
    document.getElementById('edit-crop-health-input').value = crop.healthStatus || 'healthy';
    document.getElementById('edit-crop-location-input').value = state.language === 'hi' ? (crop.location_hi || crop.location_en || '') : (crop.location_en || crop.location_hi || '');
    document.getElementById('edit-crop-notes-input').value = crop.notes || '';
    
    selectEditCropEmoji(crop.emoji);
    
    modal.style.display = 'flex';
  }
}

function selectEditCropEmoji(emoji) {
  const input = document.getElementById('edit-crop-emoji-input');
  if (input) input.value = emoji;
  
  const chips = document.querySelectorAll('#edit-crop-modal .preset-chip.edit-preset');
  chips.forEach(chip => {
    if (chip.textContent.includes(emoji)) {
      chip.classList.add('active');
      chip.setAttribute('aria-pressed', 'true');
    } else {
      chip.classList.remove('active');
      chip.setAttribute('aria-pressed', 'false');
    }
  });
}

function closeEditCropModal() {
  const modal = document.getElementById('edit-crop-modal');
  if (modal) modal.style.display = 'none';
}

function saveEditedCrop() {
  const id = document.getElementById('edit-crop-id-input').value;
  const crop = state.activeCrops.find(c => c.id === id);
  if (!crop) return;

  const nameVal = document.getElementById('edit-crop-name-input').value.trim();
  const varietyVal = document.getElementById('edit-crop-variety-input').value.trim();
  const stageVal = document.getElementById('edit-crop-stage-input').value.trim();
  const daysVal = parseInt(document.getElementById('edit-crop-days-input').value);
  const waterVal = document.getElementById('edit-crop-water-input').value;
  const healthVal = document.getElementById('edit-crop-health-input').value;
  const locationVal = document.getElementById('edit-crop-location-input').value.trim();
  const notesVal = document.getElementById('edit-crop-notes-input').value.trim();
  const emojiVal = document.getElementById('edit-crop-emoji-input').value;

  if (!nameVal) {
    showToast(state.language === 'hi' ? 'कृपया फसल का नाम दर्ज करें।' : 'Please enter crop name.', 'error');
    return;
  }
  if (isNaN(daysVal) || daysVal < 0) {
    showToast(state.language === 'hi' ? 'बुवाई के दिन अमान्य हैं।' : 'Invalid days sown.', 'error');
    return;
  }

  // Update properties
  crop.emoji = emojiVal;
  if (state.language === 'hi') {
    crop.name_hi = nameVal;
    crop.variety_hi = varietyVal;
    crop.stage_hi = stageVal;
    crop.location_hi = locationVal;
  } else {
    crop.name_en = nameVal;
    crop.variety_en = varietyVal;
    crop.stage_en = stageVal;
    crop.location_en = locationVal;
  }

  // Sync basic properties across languages if blank
  if (!crop.name_en) crop.name_en = nameVal;
  if (!crop.name_hi) crop.name_hi = nameVal;
  if (!crop.variety_en) crop.variety_en = varietyVal;
  if (!crop.variety_hi) crop.variety_hi = varietyVal;
  if (!crop.stage_en) crop.stage_en = stageVal;
  if (!crop.stage_hi) crop.stage_hi = stageVal;
  if (!crop.location_en) crop.location_en = locationVal;
  if (!crop.location_hi) crop.location_hi = locationVal;

  crop.daysSown = daysVal;
  crop.waterAlert = waterVal === 'dry';
  crop.water_en = crop.waterAlert ? 'Watering: Needs Irrigation ⚠️' : 'Watering: Moist';
  crop.water_hi = crop.waterAlert ? 'सिंचाई: पानी की ज़रूरत ⚠️' : 'सिंचाई: नम';
  
  crop.healthStatus = healthVal;
  if (healthVal === 'healthy') {
    crop.health_en = 'Healthy';
    crop.health_hi = 'स्वस्थ';
  } else if (healthVal === 'alert') {
    crop.health_en = 'Alert ⚠️';
    crop.health_hi = 'चेतावनी ⚠️';
  } else {
    crop.health_en = 'Infected 🚨';
    crop.health_hi = 'संक्रमित 🚨';
  }

  crop.notes = notesVal;
  crop.progress = Math.min(100, Math.max(5, Math.round(daysVal * 1.2)));
  crop.lastUpdated = new Date().toISOString().split('T')[0];

  saveCropsToLocalStorage();
  renderCrops();
  closeEditCropModal();
  
  showToast(state.language === 'hi' ? 'फसल अपडेट की गई!' : 'Crop updated successfully!', 'success');
}

function toggleArchiveCrop(id) {
  const crop = state.activeCrops.find(c => c.id === id);
  if (crop) {
    crop.archived = !crop.archived;
    crop.lastUpdated = new Date().toISOString().split('T')[0];
    saveCropsToLocalStorage();
    renderCrops();
    
    const msg = crop.archived ? 
      (state.language === 'hi' ? 'फसल आर्काइव की गई!' : 'Crop archived successfully!') :
      (state.language === 'hi' ? 'फसल सक्रिय की गई!' : 'Crop unarchived successfully!');
      
    showToast(msg, 'success');
  }
}

function confirmDeleteCrop(id) {
  const confirmMsg = state.language === 'hi' ? 
    'क्या आप निश्चित रूप से इस फसल को हटाना चाहते हैं?' : 
    'Are you sure you want to delete this crop?';
    
  if (confirm(confirmMsg)) {
    state.activeCrops = state.activeCrops.filter(c => c.id !== id);
    saveCropsToLocalStorage();
    renderCrops();
    showToast(state.language === 'hi' ? 'फसल हटा दी गई!' : 'Crop deleted successfully!', 'success');
  }
}

function openCropDetails(id) {
  const crop = state.activeCrops.find(c => c.id === id);
  if (!crop) return;

  const isHi = state.language === 'hi';
  
  document.getElementById('detail-crop-emoji').innerText = crop.emoji;
  document.getElementById('detail-crop-title').innerText = isHi ? (crop.name_hi || crop.name_en) : (crop.name_en || crop.name_hi);
  document.getElementById('detail-crop-subtitle').innerText = isHi ? (crop.variety_hi || crop.variety_en || 'सामान्य किस्म') : (crop.variety_en || crop.variety_hi || 'General Variety');
  document.getElementById('detail-crop-stage').innerText = isHi ? (crop.stage_hi || crop.stage_en) : (crop.stage_en || crop.stage_hi);
  document.getElementById('detail-crop-days').innerText = `${crop.daysSown || 1} ${isHi ? 'दिन' : 'Days'}`;
  
  const wateringStatus = isHi ? (crop.water_hi || 'नम') : (crop.water_en || 'Moist');
  document.getElementById('detail-crop-water').innerText = wateringStatus;
  
  const healthStatusText = isHi ? (crop.health_hi || 'स्वस्थ') : (crop.health_en || 'Healthy');
  document.getElementById('detail-crop-health').innerText = healthStatusText;
  
  const moistureValue = crop.waterAlert ? '42% (Low)' : '62% (Optimal)';
  const moistureValueHi = crop.waterAlert ? '42% (कम)' : '62% (उत्तम)';
  document.getElementById('detail-crop-moisture').innerText = isHi ? moistureValueHi : moistureValue;
  
  document.getElementById('detail-crop-location').innerText = isHi ? (crop.location_hi || crop.location_en || 'खेत') : (crop.location_en || crop.location_hi || 'Field');

  // Populate logs
  const irrLog = document.getElementById('detail-crop-irrigation-log');
  if (irrLog) {
    irrLog.innerHTML = crop.waterAlert ? `
      <li><span>21 Jul 2026</span><span>Drip Irrigation • 2 Hrs</span></li>
      <li><span>18 Jul 2026</span><span>Needs Irrigation ⚠️</span></li>
    ` : `
      <li><span>21 Jul 2026</span><span>Drip Irrigation • 2 Hrs</span></li>
      <li><span>18 Jul 2026</span><span>Drip Irrigation • 2 Hrs</span></li>
    `;
  }

  const fertLog = document.getElementById('detail-crop-fertilizer-log');
  if (fertLog) {
    const isWheat = (crop.name_en || '').toLowerCase().includes('wheat') || (crop.name_hi || '').includes('गेहूं');
    fertLog.innerHTML = isWheat ? `
      <li><span>26 Jul 2026</span><span>Top Dress Urea (30kg/acre)</span></li>
      <li><span>15 Jul 2026</span><span>Zinc Sulphate Spray (5kg/acre)</span></li>
    ` : `
      <li><span>26 Jul 2026</span><span>Planned Fertilizer Top Dressing</span></li>
    `;
  }

  const alertCard = document.getElementById('detail-disease-alerts-section');
  const alertContent = document.getElementById('detail-crop-alerts');
  if (alertCard && alertContent) {
    if (crop.healthStatus === 'infected' || crop.healthStatus === 'alert') {
      alertCard.classList.add('active-alert');
      alertContent.innerText = isHi ? 'संभावित पीला रतुआ या अगेती झुलसा का खतरा! कृपया तुरंत जैविक या रासायनिक उपचार करें।' : 'High disease susceptibility! Early signs of leaf pathogen detected during recent scanner scans.';
    } else {
      alertCard.classList.remove('active-alert');
      alertContent.innerText = isHi ? 'कोई सक्रिय रोग अलर्ट नहीं पाया गया। पत्तियों का नियमित निरीक्षण जारी रखें।' : 'No active disease alerts detected. Keep regular leaf scanning active.';
    }
  }

  document.getElementById('detail-crop-notes').innerText = crop.notes || (isHi ? 'कोई विवरण या टिप्पणी नहीं जोड़ी गई है।' : 'No notes added yet.');
  document.getElementById('detail-crop-updated').innerText = crop.lastUpdated || '2026-07-22';

  // Attach shortcut edit action
  const editBtn = document.getElementById('detail-edit-shortcut-btn');
  if (editBtn) {
    editBtn.onclick = () => {
      closeCropDetailsModal();
      openEditCropModal(crop.id);
    };
  }

  const modal = document.getElementById('crop-details-modal');
  if (modal) modal.style.display = 'flex';
}

function closeCropDetailsModal() {
  const modal = document.getElementById('crop-details-modal');
  if (modal) modal.style.display = 'none';
}

function renderTasks() {
  const container = document.getElementById('tasks-container');
  if (!container) return;

  const isHi = state.language === 'hi';
  container.innerHTML = state.tasks.map(task => `
    <div class="task-item ${task.completed ? 'completed' : ''}" onclick="toggleTask(${task.id})">
      <div class="task-left">
        <div class="checkbox-custom">
          ${task.completed ? '<i class="fa-solid fa-check"></i>' : ''}
        </div>
        <label>${isHi ? task.title_hi : task.title_en}</label>
      </div>
      <span class="task-time">${isHi ? task.time_hi : task.time_en}</span>
    </div>
  `).join('');

  renderHomeTasks();
}

function renderHomeTasks() {
  const container = document.getElementById('home-tasks-container');
  if (!container) return;

  const isHi = state.language === 'hi';
  const activeTab = state.homeTasksTab || 'pending';

  // Partition tasks by status
  const upcomingTasks = state.tasks.filter(t => t.status === 'planned');
  const pendingTasks = state.tasks.filter(t => t.status === 'pending' || t.status === 'in_progress');
  const doneTasks = state.tasks.filter(t => t.status === 'completed');

  // Update counters on Home segmented buttons
  const badgeUpcoming = document.getElementById('home-count-upcoming-badge');
  const badgePending = document.getElementById('home-count-pending-badge');
  const badgeDone = document.getElementById('home-count-done-badge');

  if (badgeUpcoming) badgeUpcoming.innerText = upcomingTasks.length;
  if (badgePending) badgePending.innerText = pendingTasks.length;
  if (badgeDone) badgeDone.innerText = doneTasks.length;

  let selectedTasks = [];
  if (activeTab === 'upcoming') {
    selectedTasks = upcomingTasks;
  } else if (activeTab === 'pending') {
    selectedTasks = pendingTasks;
  } else {
    selectedTasks = doneTasks;
  }

  // Display only the latest 3-5 tasks (showing up to 5)
  const tasksToDisplay = selectedTasks.slice(-5).reverse();

  if (tasksToDisplay.length === 0) {
    let emptyMsg = isHi ? 'इस श्रेणी में कोई कार्य नहीं है' : 'No tasks in this category';
    container.innerHTML = `
      <div style="text-align:center; padding: 32px 16px; color: var(--text-secondary-light); font-size: 13px;">
        <i class="fa-solid fa-folder-open" style="font-size: 24px; margin-bottom: 8px; color: var(--border-light); display: block;"></i>
        ${emptyMsg}
      </div>
    `;
    return;
  }

  container.innerHTML = tasksToDisplay.map(task => {
    const title = isHi ? (task.title_hi || task.title_en) : (task.title_en || task.title_hi);
    const dateText = task.due_date ? formatDate(task.due_date, isHi) : '';
    const timeText = isHi ? (task.time_hi || task.time_en) : (task.time_en || task.time_hi);
    const priorityText = i18n[state.language][`priority${capitalize(task.priority)}`] || task.priority;
    
    // Inferred details
    const details = getCropAndField(task, isHi);

    // Status Badge
    let statusText = '';
    let statusClass = '';
    if (task.status === 'completed') {
      statusText = isHi ? 'पूर्ण' : 'Completed';
      statusClass = 'badge-status-completed';
    } else if (task.status === 'in_progress') {
      statusText = isHi ? 'प्रगति पर' : 'In Progress';
      statusClass = 'badge-status-progress';
    } else if (task.status === 'pending') {
      statusText = isHi ? 'लंबित' : 'Pending';
      statusClass = 'badge-status-planned';
    } else {
      statusText = isHi ? 'नियोजित' : 'Planned';
      statusClass = 'badge-status-planned';
    }

    return `
      <div class="home-task-card ${task.completed ? 'completed' : ''}" onclick="switchTab('progress')">
        <div class="home-task-checkbox" onclick="event.stopPropagation(); toggleHomeTaskComplete(${task.id})">
          <i class="fa-solid fa-check"></i>
        </div>
        <div class="home-task-content">
          <h5 class="home-task-title">${title}</h5>
          <div class="home-task-meta">
            <div class="home-task-meta-item">
              <i class="fa-solid fa-seedling"></i>
              <span>${details.crop}</span>
            </div>
            <div class="home-task-meta-item">
              <i class="fa-solid fa-location-dot"></i>
              <span>${details.field}</span>
            </div>
            <div class="home-task-meta-item">
              <i class="fa-solid fa-clock"></i>
              <span>${timeText} (${dateText})</span>
            </div>
          </div>
          <div class="home-task-badges" style="margin-top: 4px;">
            <span class="badge badge-priority-${task.priority}" style="font-size: 9px; padding: 2px 6px;">${priorityText}</span>
            <span class="badge badge-status ${statusClass}" style="font-size: 9px; padding: 2px 6px;">${statusText}</span>
          </div>
        </div>
        <i class="fa-solid fa-chevron-right home-task-right-arrow"></i>
      </div>
    `;
  }).join('');
}

function switchHomeTasksTab(tabType) {
  state.homeTasksTab = tabType;
  
  document.querySelectorAll('.home-tab-btn').forEach(btn => {
    btn.classList.toggle('active', btn.id === `home-tab-btn-${tabType}`);
  });
  
  const container = document.getElementById('home-tasks-container');
  if (container) {
    container.style.opacity = '0.3';
    container.style.transform = 'translateY(5px)';
    container.style.transition = 'all 0.2s ease';
    setTimeout(() => {
      renderHomeTasks();
      container.style.opacity = '1';
      container.style.transform = 'translateY(0)';
    }, 150);
  } else {
    renderHomeTasks();
  }
}

function toggleHomeTaskComplete(taskId) {
  const task = state.tasks.find(t => t.id === taskId);
  if (task) {
    task.completed = !task.completed;
    task.status = task.completed ? 'completed' : 'pending';
    task.progress = task.completed ? 100 : 0;
    saveTasksToLocalStorage();
    
    renderTasks();
    if (state.activeTab === 'progress') {
      renderProgressBoard();
    }
  }
}

function getCropAndField(task, isHi) {
  const title = ((isHi ? task.title_hi : task.title_en) || '').toLowerCase();
  
  let crop = isHi ? 'सामान्य' : 'General';
  let field = isHi ? 'ब्लॉक ए' : 'Block A';
  
  if (title.includes('wheat') || title.includes('गेहूं')) {
    crop = isHi ? 'गेहूं' : 'Wheat';
    field = isHi ? 'खेत #2' : 'Field #2';
  } else if (title.includes('mustard') || title.includes('सरसों')) {
    crop = isHi ? 'सरसों' : 'Mustard';
    field = isHi ? 'ब्लॉक सी' : 'Block C';
  } else if (title.includes('tomato') || title.includes('टमाटर')) {
    crop = isHi ? 'टमाटर' : 'Tomato';
    field = isHi ? 'ग्रीनहाउस' : 'Greenhouse';
  } else if (title.includes('urea') || title.includes('यूरिया')) {
    crop = isHi ? 'सरसों' : 'Mustard';
    field = isHi ? 'ब्लॉक बी' : 'Block B';
  } else if (title.includes('sensor') || title.includes('सेंसर')) {
    crop = isHi ? 'सभी ब्लॉक' : 'All Blocks';
    field = isHi ? 'सेंensor नोड' : 'Sensor Node';
  }
  
  return { crop, field };
}

function renderMandiData() {
  const isHi = state.language === 'hi';
  const ticker = document.getElementById('mandi-ticker-items');
  const grid = document.getElementById('mandi-grid');

  // Stop refresh spin when not loading
  if (!state.mandiLoading) {
    const refreshBtn = document.getElementById('mandi-refresh-btn');
    if (refreshBtn) refreshBtn.classList.remove('spinning');
  }

  // ----- Ticker -----
  if (ticker) {
    const items = state.mandiLoading ? [] : (state.mandiData.slice(0, 4));
    ticker.innerHTML = items.map(item => `
      <div class="ticker-item">
        <span>${isHi ? item.crop_hi : item.crop_en}:</span>
        <span class="${item.up ? 'price-up' : 'price-down'}">
          ${isHi ? item.price_hi : item.price_en} ${isHi ? item.change_hi : item.change_en}
        </span>
      </div>
    `).join('');
  }

  if (!grid) return;

  // Loading state – show skeleton cards
  if (state.mandiLoading) {
    grid.innerHTML = Array.from({ length: 4 }).map(() => `
      <div class="mandi-skeleton-card">
        <div class="skeleton-line short"></div>
        <div class="skeleton-line medium"></div>
        <div class="skeleton-line long"></div>
        <div class="skeleton-line short"></div>
      </div>
    `).join('');
    return;
  }

  // Error state – show retry card
  if (state.mandiError) {
    grid.innerHTML = `
      <div class="mandi-error-card">
        <p class="error-msg">${state.mandiError}</p>
        <button class="retry-btn" onclick="fetchAndRenderMandi()">${isHi ? 'पुनः प्रयास' : 'Retry'}</button>
      </div>
    `;
    return;
  }

  // Empty state – no data
  if (!state.mandiData || state.mandiData.length === 0) {
    grid.innerHTML = `
      <div class="mandi-empty-state">
        <p>${isHi ? 'इस क्षेत्र के लिए कोई मंडी डेटा नहीं मिला।' : 'No market data available for this area.'}</p>
      </div>
    `;
    return;
  }

  // Apply search and sort
  const items = _getFilteredMandiData();

  // Render cards
  grid.innerHTML = items.map(item => `
    <div class="mandi-card">
      <div class="card-header">
        <h4 class="crop-name">${isHi ? item.crop_hi : item.crop_en}</h4>
        <span class="mandi-name">${isHi ? item.mandi_hi : item.mandi_en}</span>
      </div>
      <div class="price-section">
        <span class="price-value">${isHi ? item.price_hi : item.price_en}</span>
        <span class="price-change ${item.up ? 'price-up' : 'price-down'}">${isHi ? item.change_hi : item.change_en}</span>
      </div>
      <div class="price-range">
        <small>${isHi ? 'न्यूनतम' : 'Min'}: ₹${item.min_price.toLocaleString('en-IN')} • ${isHi ? 'अधिकतम' : 'Max'}: ₹${item.max_price.toLocaleString('en-IN')}</small>
      </div>
      <div class="last-updated">
        <small>${isHi ? 'अपडेट' : 'Updated'}: ${new Date(state.mandiLastUpdated).toLocaleDateString(isHi ? 'hi-IN' : 'en-IN')}</small>
      </div>
    </div>
  `).join('');
}

function renderForecast() {
  const container = document.getElementById('forecast-container');
  if (!container || !state.forecastData) return;

  const isHi = state.language === 'hi';
  
  container.innerHTML = state.forecastData.map((f, i) => {
    // Dynamic agricultural advisories for this day
    const isSprayingOk = f.maxTemp < 35 && f.rainChance < 30 && (10 + (i * 3) % 15) < 18;
    const sprayAdv = isSprayingOk 
      ? (isHi ? '🟢 अनुकूल: छिड़काव के लिए हवा की गति और नमी उपयुक्त है।' : '🟢 Favorable: Safe wind speeds and humidity for foliar spray.')
      : (isHi ? '🔴 प्रतिकूल: वर्षा या अधिक तापमान के कारण छिड़काव टालें।' : '🔴 Unfavorable: Postpone spray operations due to rain/high heat.');

    const irrigationAdv = f.rainChance > 50 
      ? (isHi ? '🌧️ सिंचाई टालें: भारी वर्षा की उम्मीद है, प्राकृतिक वर्षा का उपयोग करें।' : '🌧️ Delay Irrigation: Expected precipitation is sufficient for crops.')
      : (isHi ? '💧 सिंचाई करें: नमी का स्तर सामान्य है, नियमित चक्र का पालन करें।' : '💧 Irrigate: Normal evaporation rates, follow regular cycle.');

    const pestRisk = f.rainChance > 50 && f.maxTemp > 24 
      ? (isHi ? '⚠️ उच्च: उच्च नमी के कारण फफूंद जनित रोगों का जोखिम।' : '⚠️ High: High humidity increases fungal pathogens risk.')
      : (isHi ? '✅ कम: कीट या रोगों का कोई विशेष जोखिम नहीं है।' : '✅ Low: No significant threat index detected today.');

    return `
      <div class="daily-card" id="daily-card-${i}">
        <!-- Accordion Header -->
        <div class="daily-card-header" onclick="toggleDailyCard(${i})">
          <div style="display:flex; flex-direction:column; gap:2px;">
            <span style="font-size:14px; font-weight:800; color:var(--text-primary-light);">${isHi ? f.day_hi : f.day_en}</span>
            <span style="font-size:11px; color:var(--text-secondary-light); font-weight:600;">${f.date} • ${isHi ? f.condition_hi : f.condition_en}</span>
          </div>
          <div style="display:flex; align-items:center; gap:12px;">
            <span style="font-size:12px; color:${f.isRain ? 'var(--accent-blue)' : 'var(--text-secondary-light)'}; font-weight:700;"><i class="fa-solid fa-droplet" style="font-size:10px;"></i> ${f.rainChance}%</span>
            <span style="font-size:13px; font-weight:850; color:var(--text-primary-light);">${f.temp}</span>
            <i class="fa-solid fa-chevron-down" style="font-size:11px; color:var(--text-secondary-light); transition:transform 0.2s ease;"></i>
          </div>
        </div>
        
        <!-- Accordion Details -->
        <div class="daily-card-details">
          <div style="padding:14px; display:flex; flex-direction:column; gap:12px;">
            <!-- Interactive Chart Panel Selector -->
            <div>
              <div style="font-size:11px; font-weight:700; color:var(--text-secondary-light); margin-bottom:8px; display:flex; align-items:center; gap:4px;">
                <i class="fa-solid fa-chart-line"></i> ${isHi ? 'मौसम ग्राफ़' : 'Interactive Weather Graph'}
              </div>
              <div id="day-metric-btns-${i}" style="display:flex; gap:6px; overflow-x:auto; padding-bottom:6px; scrollbar-width:none;">
                <button data-metric="temp" onclick="toggleForecastChartMetric(${i}, 'temp')" style="border:none; padding:4px 10px; border-radius:12px; font-size:10px; font-weight:700; cursor:pointer; background:var(--primary-600); color:#fff; white-space:nowrap;">${isHi ? 'तापमान' : 'Temp'}</button>
                <button data-metric="humidity" onclick="toggleForecastChartMetric(${i}, 'humidity')" style="border:none; padding:4px 10px; border-radius:12px; font-size:10px; font-weight:700; cursor:pointer; background:rgba(0,0,0,0.04); color:var(--text-primary-light); white-space:nowrap;">${isHi ? 'नमी' : 'Humidity'}</button>
                <button data-metric="rain" onclick="toggleForecastChartMetric(${i}, 'rain')" style="border:none; padding:4px 10px; border-radius:12px; font-size:10px; font-weight:700; cursor:pointer; background:rgba(0,0,0,0.04); color:var(--text-primary-light); white-space:nowrap;">${isHi ? 'वर्षा %' : 'Rain'}</button>
                <button data-metric="wind" onclick="toggleForecastChartMetric(${i}, 'wind')" style="border:none; padding:4px 10px; border-radius:12px; font-size:10px; font-weight:700; cursor:pointer; background:rgba(0,0,0,0.04); color:var(--text-primary-light); white-space:nowrap;">${isHi ? 'हवा' : 'Wind'}</button>
                <button data-metric="uv" onclick="toggleForecastChartMetric(${i}, 'uv')" style="border:none; padding:4px 10px; border-radius:12px; font-size:10px; font-weight:700; cursor:pointer; background:rgba(0,0,0,0.04); color:var(--text-primary-light); white-space:nowrap;">${isHi ? 'यूवी' : 'UV'}</button>
                <button data-metric="pressure" onclick="toggleForecastChartMetric(${i}, 'pressure')" style="border:none; padding:4px 10px; border-radius:12px; font-size:10px; font-weight:700; cursor:pointer; background:rgba(0,0,0,0.04); color:var(--text-primary-light); white-space:nowrap;">${isHi ? 'दबाव' : 'Pressure'}</button>
              </div>
              <div id="day-chart-wrapper-${i}" style="margin-top:10px; min-height:100px;"></div>
            </div>
            
            <hr style="border:none; border-top:1px solid var(--border-light); margin:4px 0;">
            
            <!-- Details Grid -->
            <div style="display:grid; grid-template-columns:repeat(2, 1fr); gap:10px;">
              <div style="background:rgba(0,0,0,0.02); border-radius:8px; padding:8px 10px;">
                <div style="font-size:9px; color:var(--text-secondary-light); font-weight:600;">🌅 ${isHi ? 'सूर्योदय' : 'Sunrise'}</div>
                <div style="font-size:12px; font-weight:750; color:var(--text-primary-light); margin-top:2px;">${f.sunrise}</div>
              </div>
              <div style="background:rgba(0,0,0,0.02); border-radius:8px; padding:8px 10px;">
                <div style="font-size:9px; color:var(--text-secondary-light); font-weight:600;">🌇 ${isHi ? 'सूर्यास्त' : 'Sunset'}</div>
                <div style="font-size:12px; font-weight:750; color:var(--text-primary-light); margin-top:2px;">${f.sunset}</div>
              </div>
              <div style="background:rgba(0,0,0,0.02); border-radius:8px; padding:8px 10px;">
                <div style="font-size:9px; color:var(--text-secondary-light); font-weight:600;">☁️ ${isHi ? 'बादल कवरेज' : 'Cloud Cover'}</div>
                <div style="font-size:12px; font-weight:750; color:var(--text-primary-light); margin-top:2px;">${f.cloudCover}%</div>
              </div>
              <div style="background:rgba(0,0,0,0.02); border-radius:8px; padding:8px 10px;">
                <div style="font-size:9px; color:var(--text-secondary-light); font-weight:600;">🌩️ ${isHi ? 'तूफान की संभावना' : 'Chance of Storm'}</div>
                <div style="font-size:12px; font-weight:750; color:var(--text-primary-light); margin-top:2px;">${f.chanceOfStorm}%</div>
              </div>
            </div>
            
            <hr style="border:none; border-top:1px solid var(--border-light); margin:4px 0;">
            
            <!-- Dynamic Farming Advisories block -->
            <div style="display:flex; flex-direction:column; gap:8px;">
              <div style="font-size:11px; font-weight:750; color:var(--text-primary-light);"><i class="fa-solid fa-seedling"></i> ${isHi ? 'कृषि सलाह' : 'Agricultural Advisories'}</div>
              
              <div style="font-size:11px; line-height:1.4; color:var(--text-secondary-light); display:flex; flex-direction:column; gap:4px;">
                <div><strong>${isHi ? 'पत्तियों पर छिड़काव' : 'Foliar Spray'}:</strong> ${sprayAdv}</div>
                <div><strong>${isHi ? 'सिंचाई क्रिया' : 'Irrigation Activity'}:</strong> ${irrigationAdv}</div>
                <div><strong>${isHi ? 'रोग और कीट जोखिम' : 'Disease & Pest Risk'}:</strong> ${pestRisk}</div>
                <div><strong>${isHi ? 'अनुशंसित कृषि समय' : 'Best Work Window'}:</strong> ${f.rainChance < 30 ? (isHi ? '🟢 सुबह 07:00 से 11:00 बजे' : '🟢 07:00 AM - 11:00 AM') : (isHi ? '🔴 कार्य टालें' : '🔴 Avoid field operations')}</div>
              </div>
            </div>
          </div>
        </div>
      </div>
    `;
  }).join('');
}

function renderCalendarEvents() {
  const container = document.getElementById('calendar-events-container');
  if (!container) return;

  const isHi = state.language === 'hi';
  if (state.calendarData.length === 0) {
    container.innerHTML = `
      <div style="text-align:center; padding:24px 16px; color:var(--text-secondary-light); font-size:13px;">
        <i class="fa-solid fa-calendar-xmark" style="font-size:28px; margin-bottom:8px; display:block; color:var(--border-light);"></i>
        ${isHi ? 'कोई शेड्यूल नहीं मिला। नया जोड़ें!' : 'No schedules found. Add one!'}
      </div>
    `;
    return;
  }
  container.innerHTML = state.calendarData.map(ev => `
    <div style="display:flex; gap:12px; align-items:center; padding:8px 0; border-bottom:1px solid var(--border-light);">
      <div style="background:${ev.isUrgent ? 'var(--accent-gold-light)' : 'var(--primary-50)'}; color:${ev.isUrgent ? 'var(--accent-gold)' : 'var(--primary-600)'}; min-width:44px; height:44px; border-radius:var(--radius-sm); display:flex; flex-direction:column; align-items:center; justify-content:center; font-weight:800;">
        <span style="font-size:14px;">${ev.day}</span>
        <span style="font-size:9px;">${isHi ? ev.month_hi : ev.month_en}</span>
      </div>
      <div style="flex:1; min-width:0;">
        <div style="font-size:13px; font-weight:700;">${isHi ? ev.title_hi : ev.title_en}</div>
        <div style="font-size:11px; color:var(--text-secondary-light); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${isHi ? ev.desc_hi : ev.desc_en}</div>
      </div>
      <div style="display:flex; gap:6px; flex-shrink:0;">
        <button onclick="openAddScheduleModal('${ev.id}')" title="${isHi ? 'संपादित करें' : 'Edit'}" style="background:var(--primary-50); border:none; border-radius:var(--radius-sm); width:32px; height:32px; cursor:pointer; color:var(--primary-600); font-size:13px; display:flex; align-items:center; justify-content:center; transition:background 0.2s;"><i class="fa-solid fa-pen-to-square"></i></button>
        <button onclick="openDeleteScheduleModal('${ev.id}')" title="${isHi ? 'हटाएं' : 'Delete'}" style="background:#fee2e2; border:none; border-radius:var(--radius-sm); width:32px; height:32px; cursor:pointer; color:#dc2626; font-size:13px; display:flex; align-items:center; justify-content:center; transition:background 0.2s;"><i class="fa-solid fa-trash-can"></i></button>
      </div>
    </div>
  `).join('');
}

function renderChatPrompts() {
  const container = document.getElementById('chat-prompts-container');
  if (!container) return;

  const dict = i18n[state.language];
  const prompts = [dict.prompt1, dict.prompt2, dict.prompt3, dict.prompt4];

  container.innerHTML = prompts.map(p => `
    <button class="prompt-btn" onclick="sendPromptClick('${p.replace(/'/g, "\\'")}')">${p}</button>
  `).join('');
}

// API Key configuration handlers
function openApiKeyModal() {
  const modal = document.getElementById('api-key-modal');
  const input = document.getElementById('gemini-api-key-input');
  if (modal) {
    if (input) {
      input.value = localStorage.getItem('khetify_gemini_api_key') || '';
    }
    modal.style.display = 'flex';
  }
}

function closeApiKeyModal() {
  const modal = document.getElementById('api-key-modal');
  if (modal) modal.style.display = 'none';
}

function saveApiKey() {
  const input = document.getElementById('gemini-api-key-input');
  if (input) {
    const key = input.value.trim();
    localStorage.setItem('khetify_gemini_api_key', key);
    showToast(state.language === 'hi' ? 'एपीआई कुंजी सफलतापूर्वक सहेज ली गई!' : 'API key saved successfully!', 'success');
  }
  closeApiKeyModal();
}

// Conversation History & Memory
function loadConversations() {
  const stored = localStorage.getItem('khetify_chat_conversations');
  if (stored) {
    state.chatConversations = JSON.parse(stored);
  } else {
    state.chatConversations = [];
  }
  
  if (state.chatConversations.length === 0) {
    startNewConversation();
  } else {
    state.activeConversationId = state.chatConversations[0].id;
    state.chatMessages = state.chatConversations[0].messages;
    renderChatMessages();
  }
}

function saveConversations() {
  localStorage.setItem('khetify_chat_conversations', JSON.stringify(state.chatConversations));
}

function startNewConversation() {
  const isHi = state.language === 'hi';
  const timestamp = Date.now();
  const newId = 'chat-' + timestamp;
  
  const welcomeText = isHi
    ? `नमस्ते रमेश जी! 🙏 मैं आपका **खेतीफाई किसान एआई** सहायक हूँ। ${state.location} के लिए फसल रोग, स्प्रे समय, खाद की मात्रा, या मंडी भाव पूछें!`
    : `Hello Ramesh ji! 🙏 I am your **Khetify Kisan AI** assistant. Ask me anything about crop diseases, fertilizers, spray timing, weather, or market rates for ${state.location}!`;

  const newConv = {
    id: newId,
    title: isHi ? `बातचीत ${new Date().toLocaleDateString('hi-IN')}` : `Chat ${new Date().toLocaleDateString()}`,
    messages: [{ sender: 'ai', text: welcomeText }]
  };
  
  state.chatConversations.unshift(newConv);
  state.activeConversationId = newId;
  state.chatMessages = newConv.messages;
  
  saveConversations();
  renderChatMessages();
  closeHistoryModal();
}

function selectConversation(id) {
  const conv = state.chatConversations.find(c => c.id === id);
  if (!conv) return;
  
  state.activeConversationId = id;
  state.chatMessages = conv.messages;
  
  renderChatMessages();
  closeHistoryModal();
}

function deleteConversation(id, event) {
  if (event) event.stopPropagation();
  
  state.chatConversations = state.chatConversations.filter(c => c.id !== id);
  
  if (state.chatConversations.length === 0) {
    startNewConversation();
  } else {
    if (state.activeConversationId === id) {
      state.activeConversationId = state.chatConversations[0].id;
      state.chatMessages = state.chatConversations[0].messages;
    }
    saveConversations();
    renderChatMessages();
    renderConversationsList();
  }
}

function openHistoryModal() {
  const modal = document.getElementById('history-modal');
  if (modal) {
    renderConversationsList();
    modal.style.display = 'flex';
  }
}

function closeHistoryModal() {
  const modal = document.getElementById('history-modal');
  if (modal) modal.style.display = 'none';
}

function renderConversationsList() {
  const container = document.getElementById('conversations-list-container');
  if (!container) return;
  
  container.innerHTML = state.chatConversations.map(c => {
    const isActive = c.id === state.activeConversationId;
    return `
      <div onclick="selectConversation('${c.id}')" style="display:flex; justify-content:space-between; align-items:center; padding:10px 12px; border-radius:var(--radius-sm); background:${isActive ? 'var(--primary-50)' : 'var(--surface-light)'}; border:1px solid ${isActive ? 'var(--primary-200)' : 'var(--border-light)'}; cursor:pointer; transition:all var(--transition-fast);">
        <div style="display:flex; align-items:center; gap:8px; min-width:0; flex:1;">
          <i class="fa-regular fa-comment" style="color:${isActive ? 'var(--primary-600)' : 'var(--text-secondary-light)'}; flex-shrink:0;"></i>
          <span style="font-size:12px; font-weight:${isActive ? '700' : '500'}; color:${isActive ? 'var(--primary-700)' : 'var(--text-primary-light)'}; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${c.title}</span>
        </div>
        <button onclick="deleteConversation('${c.id}', event)" style="background:none; border:none; color:var(--accent-red); cursor:pointer; padding:4px;"><i class="fa-solid fa-trash-can" style="font-size:12px;"></i></button>
      </div>
    `;
  }).join('');
}

function parseMarkdown(text) {
  if (!text) return '';
  
  // Normalize string and clean up common malformed unicode escape artifacts
  let cleaned = text.replace(/\\u003c/g, '<').replace(/\\u003e/g, '>').trim();
  
  // HTML escaping to prevent XSS (allowing only safe tags if we generate them)
  cleaned = cleaned.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  
  const lines = cleaned.split('\n');
  const blocks = [];
  let currentList = null; // { type: 'ul' | 'ol', items: [] }
  let currentTable = null; // { headers: [], rows: [] }
  let currentQuote = null; // []
  let inCodeBlock = false;
  let codeLines = [];
  
  function flushCurrent() {
    if (currentList) {
      const tag = currentList.type;
      const listStyle = tag === 'ol' ? 'list-style-type: decimal; padding-left: 20px; margin: 8px 0;' : 'list-style-type: disc; padding-left: 20px; margin: 8px 0;';
      const itemsHtml = currentList.items.map(item => `<li style="margin-bottom: 6px; line-height: 1.5; font-size: inherit;">${parseInlineMarkdown(item)}</li>`).join('');
      blocks.push(`<${tag} style="${listStyle}">${itemsHtml}</${tag}>`);
      currentList = null;
    }
    if (currentTable) {
      let tableHtml = '<div style="width:100%; overflow-x:auto; margin:12px 0; border:1px solid var(--border-light); border-radius:8px;"><table style="width:100%; border-collapse:collapse; font-size:inherit;">';
      if (currentTable.headers.length > 0) {
        tableHtml += '<thead><tr style="background:var(--primary-50); border-bottom:1.5px solid var(--border-light);">';
        tableHtml += currentTable.headers.map(h => `<th style="padding:10px 12px; font-weight:700; text-align:left; color:var(--primary-700); font-size:inherit;">${parseInlineMarkdown(h)}</th>`).join('');
        tableHtml += '</tr></thead>';
      }
      tableHtml += '<tbody>';
      tableHtml += currentTable.rows.map((row, idx) => {
        const rowBg = idx % 2 === 0 ? 'var(--surface-light)' : 'rgba(0,0,0,0.02)';
        return `<tr style="background:${rowBg}; border-bottom:1px solid var(--border-light);">${row.map(c => `<td style="padding:10px 12px; color:var(--text-primary-light); font-size:inherit;">${parseInlineMarkdown(c)}</td>`).join('')}</tr>`;
      }).join('');
      tableHtml += '</tbody></table></div>';
      blocks.push(tableHtml);
      currentTable = null;
    }
    if (currentQuote) {
      blocks.push(`<blockquote style="border-left:4px solid var(--primary-400); background:var(--primary-50); padding:10px 16px; margin:12px 0; border-radius:0 var(--radius-sm) var(--radius-sm) 0; color:var(--primary-800); font-style:italic; font-size:inherit;">${parseInlineMarkdown(currentQuote.join('<br>'))}</blockquote>`);
      currentQuote = null;
    }
  }
  
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const trimmed = line.trim();
    
    // Code block toggle
    if (trimmed.startsWith('```')) {
      if (inCodeBlock) {
        inCodeBlock = false;
        blocks.push(`<pre style="background:#1e1e1e; color:#d4d4d4; padding:12px; border-radius:8px; font-family:monospace; font-size:12px; overflow-x:auto; margin:12px 0; line-height:1.4;"><code>${codeLines.join('\n')}</code></pre>`);
        codeLines = [];
      } else {
        flushCurrent();
        inCodeBlock = true;
      }
      continue;
    }
    
    if (inCodeBlock) {
      codeLines.push(line);
      continue;
    }
    
    // Horizontal Rule
    if (trimmed === '---' || trimmed === '***') {
      flushCurrent();
      blocks.push('<hr style="border:none; border-top:1px solid var(--border-light); margin:16px 0;">');
      continue;
    }
    
    // Headings
    if (trimmed.startsWith('#')) {
      flushCurrent();
      const level = Math.min(trimmed.match(/^#+/)[0].length, 6);
      const textOnly = trimmed.replace(/^#+\s*/, '');
      const fontSize = level === 1 ? '16px' : level === 2 ? '14px' : '13px';
      const color = level === 1 ? 'var(--primary-800)' : 'var(--primary-700)';
      blocks.push(`<h${level} style="font-weight:800; margin:14px 0 8px 0; font-size:${fontSize}; color:${color}; line-height:1.3;">${parseInlineMarkdown(textOnly)}</h${level}>`);
      continue;
    }
    
    // Block quotes
    if (trimmed.startsWith('&gt;') || trimmed.startsWith('>')) {
      flushCurrent();
      const quoteText = trimmed.replace(/^&gt;\s*|^>\s*/, '');
      if (!currentQuote) currentQuote = [];
      currentQuote.push(quoteText);
      continue;
    }
    
    // Unordered List Items
    const ulMatch = line.match(/^(\s*)(?:-|\*)\s+(.*)$/);
    if (ulMatch) {
      if (!currentList || currentList.type !== 'ul') {
        flushCurrent();
        currentList = { type: 'ul', items: [] };
      }
      currentList.items.push(ulMatch[2]);
      continue;
    }
    
    // Ordered List Items
    const olMatch = line.match(/^(\s*)\d+\.\s+(.*)$/);
    if (olMatch) {
      if (!currentList || currentList.type !== 'ol') {
        flushCurrent();
        currentList = { type: 'ol', items: [] };
      }
      currentList.items.push(olMatch[2]);
      continue;
    }
    
    // Tables
    if (trimmed.startsWith('|') && trimmed.endsWith('|')) {
      const cells = trimmed.split('|').slice(1, -1).map(c => c.trim());
      if (trimmed.includes('---')) {
        continue;
      }
      if (!currentTable) {
        flushCurrent();
        currentTable = { headers: cells, rows: [] };
      } else {
        currentTable.rows.push(cells);
      }
      continue;
    }
    
    // Empty line flushes lists/tables/quotes
    if (trimmed === '') {
      flushCurrent();
      continue;
    }
    
    // Regular Paragraph
    flushCurrent();
    blocks.push(`<p style="margin-bottom:8px; line-height:1.5; font-size:inherit;">${parseInlineMarkdown(trimmed)}</p>`);
  }
  
  flushCurrent();
  return blocks.join('');
}

function parseInlineMarkdown(text) {
  let html = text;
  
  // Bold (**text** or __text__)
  html = html.replace(/\*\*(.*?)\*\*/g, '<strong style="font-weight:700; color:var(--primary-700); font-size:inherit;">$1</strong>');
  html = html.replace(/__(.*?)__/g, '<strong style="font-weight:700; color:var(--primary-700); font-size:inherit;">$1</strong>');
  
  // Italic (*text* or _text_)
  html = html.replace(/\*(.*?)\*/g, '<em style="font-style:italic; font-size:inherit;">$1</em>');
  html = html.replace(/_(.*?)_/g, '<em style="font-style:italic; font-size:inherit;">$1</em>');
  
  // Inline Code (`code`)
  html = html.replace(/`(.*?)`/g, '<code style="background:rgba(0,0,0,0.06); padding:2px 6px; border-radius:4px; font-family:monospace; font-size:90%; color:var(--accent-red);">$1</code>');
  
  return html;
}

function copyToClipboard(text, btn) {
  navigator.clipboard.writeText(text).then(() => {
    const isHi = state.language === 'hi';
    showToast(isHi ? 'संदेश कॉपी किया गया!' : 'Message copied to clipboard!', 'success');
    if (btn) {
      const icon = btn.querySelector('i');
      if (icon) {
        icon.className = 'fa-solid fa-check';
        setTimeout(() => icon.className = 'fa-regular fa-copy', 1500);
      }
    }
  });
}

function shareMessage(text) {
  if (navigator.share) {
    navigator.share({
      title: 'Khetify Kisan AI Advice',
      text: text
    }).catch(() => {});
  } else {
    navigator.clipboard.writeText(text);
    showToast(state.language === 'hi' ? 'शेयर करने के लिए लिंक/टेक्स्ट कॉपी किया गया!' : 'Text copied to share!', 'success');
  }
}

function toggleLikeMessage(index, btn) {
  const msg = state.chatMessages[index];
  if (!msg) return;
  msg.liked = !msg.liked;
  if (msg.liked) msg.disliked = false;
  saveConversations();
  renderChatMessages();
}

function toggleDislikeMessage(index, btn) {
  const msg = state.chatMessages[index];
  if (!msg) return;
  msg.disliked = !msg.disliked;
  if (msg.disliked) msg.liked = false;
  saveConversations();
  renderChatMessages();
}

function renderChatMessages() {
  const container = document.getElementById('chat-history');
  if (!container) return;
  
  const isHi = state.language === 'hi';
  
  container.innerHTML = state.chatMessages.map((msg, index) => {
    const isUser = msg.sender === 'user';
    const textHtml = isUser ? msg.text : parseMarkdown(msg.text);
    
    const actionButtons = isUser ? '' : `
      <div style="display:flex; gap:10px; margin-top:8px; padding-top:4px; border-top:1px solid var(--border-light); justify-content:flex-end;">
        <button onclick="copyToClipboard(decodeURIComponent('${encodeURIComponent(msg.text)}'), this)" title="${isHi ? 'कॉपी करें' : 'Copy'}" style="background:none; border:none; color:var(--text-secondary-light); cursor:pointer; font-size:11px; display:flex; align-items:center; gap:2px;"><i class="fa-regular fa-copy"></i></button>
        <button onclick="speakResponse(decodeURIComponent('${encodeURIComponent(msg.text)}'))" title="${isHi ? 'बोलें' : 'Listen'}" style="background:none; border:none; color:var(--text-secondary-light); cursor:pointer; font-size:11px; display:flex; align-items:center; gap:2px;"><i class="fa-solid fa-volume-high"></i></button>
        <button onclick="shareMessage(decodeURIComponent('${encodeURIComponent(msg.text)}'))" title="${isHi ? 'शेयर करें' : 'Share'}" style="background:none; border:none; color:var(--text-secondary-light); cursor:pointer; font-size:11px; display:flex; align-items:center; gap:2px;"><i class="fa-solid fa-share-nodes"></i></button>
        <button onclick="toggleLikeMessage(${index}, this)" title="Like" style="background:none; border:none; color:${msg.liked ? 'var(--primary-600)' : 'var(--text-secondary-light)'}; cursor:pointer; font-size:11px;"><i class="fa-regular fa-thumbs-up"></i></button>
        <button onclick="toggleDislikeMessage(${index}, this)" title="Dislike" style="background:none; border:none; color:${msg.disliked ? 'var(--accent-red)' : 'var(--text-secondary-light)'}; cursor:pointer; font-size:11px;"><i class="fa-regular fa-thumbs-down"></i></button>
      </div>
    `;
    
    return `
      <div class="msg-bubble ${isUser ? 'msg-user' : 'msg-ai'}" style="max-width:85%; padding:10px 14px; border-radius:12px; font-size:13px; line-height:1.5; align-self:${isUser ? 'flex-end' : 'flex-start'}; background:${isUser ? 'var(--primary-gradient)' : 'var(--surface-light)'}; color:${isUser ? '#FFF' : 'var(--text-primary-light)'}; border:${isUser ? 'none' : '1px solid var(--border-light)'}; box-shadow:var(--shadow-sm); position:relative;">
        <div class="msg-content">${textHtml}</div>
        ${actionButtons}
      </div>
    `;
  }).join('');
  
  container.scrollTop = container.scrollHeight;
}

function resetWelcomeChatMsg() {
  loadConversations();
}

function sendPromptClick(text) {
  const input = document.getElementById('chat-input');
  if (input) {
    input.value = text;
    input.dispatchEvent(new Event('input'));
    sendChatMessage();
  }
}

// Speech Recognition & Speech Synthesis
function initSpeechRecognition() {
  const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
  if (!SpeechRecognition) return;

  state.recognition = new SpeechRecognition();
  state.recognition.continuous = false;
  state.recognition.interimResults = true;
  state.recognition.lang = state.language === 'hi' ? 'hi-IN' : 'en-US';

  state.recognition.onresult = (event) => {
    let transcript = '';
    for (let i = event.resultIndex; i < event.results.length; i++) {
      transcript += event.results[i][0].transcript;
    }
    const chatInput = document.getElementById('chat-input');
    if (chatInput) {
      chatInput.value = transcript;
      chatInput.dispatchEvent(new Event('input'));
    }

    if (event.results[event.results.length - 1].isFinal) {
      setTimeout(() => sendChatMessage(), 300);
    }
  };

  state.recognition.onerror = (event) => {
    stopRecording();
    if (event.error === 'not-allowed') {
      alert(state.language === 'hi' ? 'माइक एक्सेस चालू करें।' : 'Please enable microphone access.');
    }
  };

  state.recognition.onend = () => stopRecording();
}

function toggleMic() {
  if (!state.recognition) {
    alert(state.language === 'hi' ? 'आपका ब्राउज़र वॉइस इनपुट सपोर्ट नहीं करता।' : 'Browser does not support Speech Recognition.');
    return;
  }
  if (state.isRecording) {
    state.recognition.stop();
  } else {
    startRecording();
  }
}

function startRecording() {
  state.isRecording = true;
  const micBtn = document.getElementById('mic-btn');
  if (micBtn) {
    micBtn.classList.add('recording');
    micBtn.style.color = 'var(--accent-red)';
    micBtn.innerHTML = '<i class="fa-solid fa-stop"></i>';
  }
  try {
    state.recognition.lang = state.language === 'hi' ? 'hi-IN' : 'en-US';
    state.recognition.start();
  } catch (e) {}
}

function stopRecording() {
  state.isRecording = false;
  const micBtn = document.getElementById('mic-btn');
  if (micBtn) {
    micBtn.classList.remove('recording');
    micBtn.style.color = 'var(--text-secondary-light)';
    micBtn.innerHTML = '<i class="fa-solid fa-microphone"></i>';
  }
}

function speakResponse(text) {
  if (!('speechSynthesis' in window)) return;
  window.speechSynthesis.cancel();
  
  // Clean text from markdown formatting
  let cleanText = text.replace(/[*_#`~|]/g, '')
                      .replace(/<\/?[^>]+(>|$)/g, '')
                      .replace(/---\+/g, '')
                      .trim();
  
  const utterance = new SpeechSynthesisUtterance(cleanText);
  
  // Detect language or fallback to app language
  utterance.lang = state.language === 'hi' ? 'hi-IN' : 'en-US';
  utterance.rate = 1.0;
  window.speechSynthesis.speak(utterance);
}

// Kisan AI Chatbot Core Logic
async function sendChatMessage() {
  const chatInput = document.getElementById('chat-input');
  const chatHistory = document.getElementById('chat-history');

  if (!chatInput || !chatHistory) return;

  const query = chatInput.value.trim();
  if (!query) return;

  // Add user message to state
  state.chatMessages.push({ sender: 'user', text: query });
  saveConversations();
  renderChatMessages();

  // Clear input
  chatInput.value = '';
  chatInput.style.height = '';
  document.getElementById('char-limit-indicator').innerText = '0/500';

  // Render typing indicator
  const typingBubble = document.createElement('div');
  typingBubble.className = 'msg-bubble msg-ai typing-bubble';
  typingBubble.id = 'typing-indicator-bubble';
  typingBubble.style.cssText = 'max-width:85%; padding:10px 14px; border-radius:12px; align-self:flex-start; background:var(--surface-light); border:1px solid var(--border-light); box-shadow:var(--shadow-sm); display:flex; align-items:center; gap:6px;';
  typingBubble.innerHTML = `
    <span style="font-size:11px; color:var(--text-secondary-light); font-weight:600; display:flex; align-items:center; gap:6px;">
      <i class="fa-solid fa-circle-notch fa-spin"></i>
      ${state.language === 'hi' ? 'किसान AI सोच रहा है...' : 'Kisan AI is thinking...'}
    </span>
  `;
  chatHistory.appendChild(typingBubble);
  chatHistory.scrollTop = chatHistory.scrollHeight;

  // Prepare LLM System Context
  const activeCropsStr = state.activeCrops.map(c => `${state.language === 'hi' ? c.name_hi : c.name_en} (${c.stage_en || 'established'})`).join(', ') || 'None';
  const sysPrompt = `You are "Khetify Kisan AI", a highly experienced, multilingual agricultural consultant and farming advisor.
You are talking to Ramesh Kumar, a farmer from ${state.locationData.city || 'Karnal'}, ${state.locationData.state || 'Haryana'}, India.
His current selected farming location is ${state.locationData.formattedAddress || state.location}.
His active crops are: ${activeCropsStr}.

Provide region-specific, highly actionable, friendly, and practical farming suggestions in the language the user is chatting in (English, Hindi, Punjabi, Gujarati, etc.).
Support formatting like tables, headers, bulleted lists, and bold text. Keep response friendly, structured, and professional.
For any severe issues, suggest immediate actions and recommend contacting the local Krishi Vigyan Kendra (KVK) or Kisan Call Center (1800-180-1551).
Always end with a helpful, natural follow-up question.`;

  // Map state messages to Gemini API format
  const contents = state.chatMessages.map(msg => ({
    role: msg.sender === 'user' ? 'user' : 'model',
    parts: [{ text: msg.text }]
  }));

  const localKey = localStorage.getItem('khetify_gemini_api_key');

  try {
    let aiAnswer = null;

    const res = await fetch('/api/chat', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        apiKey: localKey || undefined,
        contents: contents,
        systemInstruction: sysPrompt
      })
    });

    if (res.ok) {
      const data = await res.json();
      aiAnswer = data.candidates?.[0]?.content?.parts?.[0]?.text;
    }

    // Fallback to intelligent local advisory engine if API answer not available
    if (!aiAnswer) {
      const lastUserMsg = contents.length > 0 ? contents[contents.length - 1].parts[0].text : '';
      aiAnswer = getAIFarmingAnswer(lastUserMsg);
    }

    // Remove typing indicator
    const indicator = document.getElementById('typing-indicator-bubble');
    if (indicator) indicator.remove();

    state.chatMessages.push({ sender: 'ai', text: aiAnswer });
    saveConversations();
    renderChatMessages();

  } catch (err) {
    const indicator = document.getElementById('typing-indicator-bubble');
    if (indicator) indicator.remove();

    const lastUserMsg = contents.length > 0 ? contents[contents.length - 1].parts[0].text : '';
    const fallbackAns = getAIFarmingAnswer(lastUserMsg);

    state.chatMessages.push({ sender: 'ai', text: fallbackAns });
    saveConversations();
    renderChatMessages();
  }
}

// Multilingual Intelligent Agricultural Advisory Engine
function getAIFarmingAnswer(query) {
  const q = (query || '').toLowerCase();
  const lang = state.language || 'en';
  const isHi = lang === 'hi';
  const city = state.locationData.city || state.location || 'your region';
  const activeCropNames = (state.activeCrops || []).map(c => isHi ? (c.name_hi || c.name_en) : c.name_en).join(', ') || (isHi ? 'गेहूं / धान' : 'Wheat / Paddy');

  if (q.includes('spray') || q.includes('छिड़काव') || q.includes('मौसम')) {
    const windSpeed = state.weatherData?.windSpeed || '8 km/h';
    const temp = state.weatherData?.temp || '26°C';
    const humidity = state.weatherData?.humidity || '62%';
    return isHi 
      ? `🌾 **छिड़काव मौसम सलाहकार (${city}):**\n\n- **वर्तमान तापमान:** ${temp}\n- **हवा की गति:** ${windSpeed}\n- **आर्द्रता:** ${humidity}\n\n✅ **सलाह:** आज सुबह 6:00 से 9:00 बजे या शाम 4:30 बजे के बाद छिड़काव के लिए स्थिति अनुकूल है। हवा की गति 15 किमी/घंटा से कम होने पर ही छिड़काव करें ताकि दवा का फैलाव सही हो। तेज धूप या दोपहर में छिड़काव न करें।\n\n*(युक्ति: वास्तविक समय लाइव जेमिनी उत्तरों के लिए, 🔑 आइकन पर क्लिक करके API कुंजी सेट करें)*`
      : `🌾 **Spray Timing Advisory (${city}):**\n\n- **Current Temp:** ${temp}\n- **Wind Speed:** ${windSpeed}\n- **Humidity:** ${humidity}\n\n✅ **Recommendation:** Weather conditions are favorable for field spraying during early morning (6:00 AM - 9:00 AM) or late afternoon (after 4:30 PM). Ensure wind speed stays below 15 km/h for maximum efficacy. Avoid spraying during peak afternoon heat.\n\n*(Tip: For real-time live Gemini responses, click the 🔑 icon to set your API key)*`;
  }

  if (q.includes('urea') || q.includes('wheat') || q.includes('fertilizer') || q.includes('खाद') || q.includes('यूरिया') || q.includes('गेहूं')) {
    return isHi
      ? `🧪 **उर्वरक एवं यूरिया सिफारिश (${activeCropNames}):**\n\n1. **पहली सिंचाई (20-25 दिन):** 45-50 किग्रा यूरिया + 10 किग्रा जिंक सल्फेट (21%) प्रति एकड़।\n2. **दूसरी सिंचाई (40-45 दिन):** 35-40 किग्रा यूरिया प्रति एकड़ गोभ अवस्था से पहले।\n3. **जैविक विकल्प:** 500 मिली लीटर नैनो यूरिया प्रति एकड़ 125 लीटर पानी में मिलाकर छिड़काव करें।\n\n📌 *ध्यान दें:* खेत में पर्याप्त नमी होने पर ही यूरिया का प्रयोग करें।`
      : `🧪 **Fertilizer & Urea Recommendation (${activeCropNames}):**\n\n1. **First Irrigation (20-25 Days):** Apply 45-50 kg Urea + 10 kg Zinc Sulphate (21%) per acre.\n2. **Second Irrigation (40-45 Days):** Top-dress 35-40 kg Urea per acre before booting stage.\n3. **Eco Alternative:** Spray 500 ml Nano Urea per acre dissolved in 125L clean water.\n\n📌 *Note:* Always ensure optimum soil moisture before applying granular urea.`;
  }

  if (q.includes('rust') || q.includes('disease') || q.includes('blight') || q.includes('बीमारी') || q.includes('रोग') || q.includes('रतुआ')) {
    return isHi
      ? `🔬 **फसल रोग निदान एवं उपचार:**\n\n- **लक्षण पहचान:** पत्तियों पर पीले/भूरे धब्बे या पाउडर जैसी परत।\n- **जैविक उपचार:** नीम तेल (5ml/लीटर) + ट्राइकोडर्मा विरिडे 5 ग्राम/लीटर का छिड़काव करें।\n- **रसायनिक नियंत्रण:** प्रोपीकोनाज़ोल 25% EC (1 ml/लीटर) या मैन्कोज़ेब 75% WP (2.5g/लीटर) छिड़कें।\n- **हेल्पलाइन:** अधिक सहायता के लिए नजदीकी कृषि विज्ञान केंद्र या किसान कॉल सेंटर (1800-180-1551) से संपर्क करें।`
      : `🔬 **Crop Disease Diagnosis & Treatment:**\n\n- **Symptom Identification:** Yellow/brown stripe rust or fungal leaf spot lesions.\n- **Organic Control:** Spray Neem Oil (5ml/L water) or Trichoderma viride bio-agent @ 5g/L.\n- **Chemical Remedy:** Apply Propiconazole 25% EC @ 1ml/L or Mancozeb 75% WP @ 2.5g/L clean water.\n- **KVK Helpline:** For severe field outbreaks, contact your local KVK or Kisan Call Center at 1800-180-1551.`;
  }

  return isHi
    ? `🚜 **किसान एआई परामर्श (${city}):**\n\nआपकी वर्तमान फसल स्थिति (${activeCropNames}) के आधार पर सुझाव:\n\n1. **सिंचाई प्रबंधन:** मौसम पूर्वानुमान के अनुसार हल्की सिंचाई का समय निर्धारित करें।\n2. **कीट निगरानी:** सुबह के समय फसल का निरीक्षण करें ताकि शुरुआती कीट प्रकोप का समय पर पता चल सके।\n3. **मंडी भाव:** अपनी नजदीकी मंडी के ताज़ा भाव जानने के लिए "Mandi" टैब देखें।\n\nक्या आप उर्वरक, कीट नियंत्रण या फसल स्प्रे के बारे में विस्तार से जानना चाहते हैं?`
    : `🚜 **Kisan AI Farming Advisory (${city}):**\n\nBased on your registered crops (${activeCropNames}) and local conditions:\n\n1. **Irrigation Schedule:** Plan light irrigation in synchronization with local weather advisories.\n2. **Pest Monitoring:** Inspect leaf undersides early morning to detect early pest or fungal vectors.\n3. **Mandi Prices:** Check the Mandi tab for live regional crop market rates.\n\nWould you like specific guidance on fertilizers, crop protection, or spray timing?`;
}

// UI Event Handlers & Binding
function bindEvents() {
  document.querySelectorAll('.nav-item').forEach(btn => {
    btn.addEventListener('click', () => switchTab(btn.getAttribute('data-tab')));
  });

  document.querySelectorAll('[data-action-tab]').forEach(btn => {
    btn.addEventListener('click', () => switchTab(btn.getAttribute('data-action-tab')));
  });

  const themeToggle = document.getElementById('theme-toggle');
  if (themeToggle) {
    themeToggle.addEventListener('click', () => {
      state.isDarkMode = !state.isDarkMode;
      document.body.classList.toggle('dark-mode', state.isDarkMode);
      themeToggle.innerHTML = state.isDarkMode ? '<i class="fa-solid fa-sun"></i>' : '<i class="fa-solid fa-moon"></i>';
    });
  }

  const viewToggle = document.getElementById('view-toggle');
  const viewport = document.getElementById('app-viewport');
  if (viewToggle && viewport) {
    viewToggle.addEventListener('click', () => {
      state.isDesktopMode = !state.isDesktopMode;
      viewport.classList.toggle('desktop-mode', state.isDesktopMode);
      viewToggle.innerHTML = state.isDesktopMode ? '<i class="fa-solid fa-mobile-screen"></i>' : '<i class="fa-solid fa-expand"></i>';
    });
  }

  const langSelect = document.getElementById('lang-select');
  if (langSelect) {
    langSelect.addEventListener('change', (e) => setLanguage(e.target.value));
  }

  document.querySelectorAll('.sample-chip').forEach(chip => {
    chip.addEventListener('click', () => runScannerSimulation(chip.getAttribute('data-disease')));
  });

  const sendBtn = document.getElementById('send-chat-btn');
  const chatInput = document.getElementById('chat-input');
  if (sendBtn && chatInput) {
    sendBtn.addEventListener('click', sendChatMessage);
    chatInput.addEventListener('keypress', (e) => { if (e.key === 'Enter') sendChatMessage(); });
  }

  const micBtn = document.getElementById('mic-btn');
  if (micBtn) micBtn.addEventListener('click', toggleMic);

  // Global window click listener to close crop action menus and location suggestions
  window.addEventListener('click', (e) => {
    const activeMenus = document.querySelectorAll('.crop-dropdown-menu.active');
    activeMenus.forEach(menu => {
      if (!menu.contains(e.target) && !menu.previousElementSibling.contains(e.target)) {
        menu.classList.remove('active');
        menu.previousElementSibling.setAttribute('aria-pressed', 'false');
      }
    });

    const suggestions = document.getElementById('loc-suggestions-dropdown');
    const searchInput = document.getElementById('loc-input');
    if (suggestions && suggestions.classList.contains('active')) {
      if (searchInput && !searchInput.contains(e.target) && !suggestions.contains(e.target)) {
        suggestions.classList.remove('active');
      }
    }
  });

  // ESC key closes the delete-task confirmation modal
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      const deleteModal = document.getElementById('delete-task-modal');
      if (deleteModal && deleteModal.style.display !== 'none') {
        closeDeleteTaskModal();
      }
    }
  });

  // Overlay backdrop click dismisses the delete-task modal
  const deleteModal = document.getElementById('delete-task-modal');
  if (deleteModal) {
    deleteModal.addEventListener('click', (e) => {
      if (e.target === deleteModal) closeDeleteTaskModal();
    });
  }
}

function switchTab(tabName) {
  state.activeTab = tabName;
  document.querySelectorAll('.nav-item').forEach(item => {
    item.classList.toggle('active', item.getAttribute('data-tab') === tabName);
  });
  document.querySelectorAll('.tab-page').forEach(page => {
    page.classList.toggle('active', page.id === `tab-${tabName}`);
  });

  if (tabName === 'progress') {
    // Skeleton loader simulation
    const skeleton = document.getElementById('progress-skeleton-loader');
    const board = document.getElementById('progress-kanban-board');
    if (skeleton && board) {
      skeleton.style.display = 'grid';
      board.style.display = 'none';
      setTimeout(() => {
        skeleton.style.display = 'none';
        board.style.display = 'grid';
        renderProgressBoard();
      }, 400);
    } else {
      renderProgressBoard();
    }
  }
}

function toggleTask(id) {
  const task = state.tasks.find(t => t.id === id);
  if (task) {
    task.completed = !task.completed;
    // Synchronize with progress board status
    task.status = task.completed ? 'completed' : 'pending';
    task.progress = task.completed ? 100 : 0;
    saveTasksToLocalStorage();
    renderTasks();
    if (state.activeTab === 'progress') {
      renderProgressBoard();
    }
  }
}

function toggleModalProgressSlider() {
  const statusInput = document.getElementById('task-status-input');
  const progressGroup = document.getElementById('modal-progress-group');
  if (statusInput && progressGroup) {
    const show = statusInput.value === 'in_progress' || statusInput.value === 'pending';
    progressGroup.style.display = show ? 'block' : 'none';
  }
}

function openAddTaskModal() {
  const modal = document.getElementById('add-task-modal');
  if (modal) {
    modal.style.display = 'flex';
    
    // Clear inputs and set defaults
    const titleInput = document.getElementById('task-title-input');
    if (titleInput) titleInput.value = '';
    
    const descInput = document.getElementById('task-desc-input');
    if (descInput) descInput.value = '';

    const timeInput = document.getElementById('task-time-input');
    if (timeInput) {
      const now = new Date();
      let hours = now.getHours();
      const minutes = now.getMinutes().toString().padStart(2, '0');
      if (state.language === 'hi') {
        const period = hours >= 12 ? 'दोपहर/शाम' : 'सुबह';
        const displayHours = hours % 12 || 12;
        timeInput.value = `${period} ${displayHours}:${minutes}`;
      } else {
        const ampm = hours >= 12 ? 'PM' : 'AM';
        const displayHours = hours % 12 || 12;
        timeInput.value = `${displayHours}:${minutes} ${ampm}`;
      }
    }

    const dateInput = document.getElementById('task-date-input');
    if (dateInput) {
      const tomorrow = new Date();
      tomorrow.setDate(tomorrow.getDate() + 1);
      dateInput.value = tomorrow.toISOString().split('T')[0];
    }

    const statusInput = document.getElementById('task-status-input');
    if (statusInput) statusInput.value = 'planned';

    const priorityInput = document.getElementById('task-priority-input');
    if (priorityInput) priorityInput.value = 'medium';

    const categoryInput = document.getElementById('task-category-input');
    if (categoryInput) categoryInput.value = 'general';

    const progressInput = document.getElementById('task-progress-input');
    if (progressInput) progressInput.value = '0';

    const progressVal = document.getElementById('modal-progress-val');
    if (progressVal) progressVal.innerText = '0%';

    toggleModalProgressSlider();
  }
}

function closeAddTaskModal() {
  const modal = document.getElementById('add-task-modal');
  if (modal) modal.style.display = 'none';
}

function saveNewTask() {
  const titleInput = document.getElementById('task-title-input');
  const descInput = document.getElementById('task-desc-input');
  const timeInput = document.getElementById('task-time-input');
  const dateInput = document.getElementById('task-date-input');
  const statusInput = document.getElementById('task-status-input');
  const priorityInput = document.getElementById('task-priority-input');
  const categoryInput = document.getElementById('task-category-input');
  const progressInput = document.getElementById('task-progress-input');

  if (!titleInput || !titleInput.value.trim()) {
    alert(state.language === 'hi' ? 'कृपया कार्य का नाम दर्ज करें।' : 'Please enter task title.');
    return;
  }

  const title = titleInput.value.trim();
  const description = descInput ? descInput.value.trim() : '';
  const time = timeInput && timeInput.value.trim() ? timeInput.value.trim() : (state.language === 'hi' ? 'अभी' : 'Now');
  
  const todayStr = new Date().toISOString().split('T')[0];
  const dateVal = dateInput && dateInput.value ? dateInput.value : todayStr;
  
  let status = statusInput ? statusInput.value : 'planned';
  const priority = priorityInput ? priorityInput.value : 'medium';
  const category = categoryInput ? categoryInput.value : 'general';
  
  let progress = 0;
  if (status === 'completed') {
    progress = 100;
  } else if (status === 'in_progress' || status === 'pending') {
    progress = progressInput ? parseInt(progressInput.value) : 0;
    if (progress === 100) {
      status = 'completed';
    }
  }

  const newTask = {
    id: Date.now(),
    title_en: title,
    title_hi: title,
    description: description,
    time_en: time,
    time_hi: time,
    completed: status === 'completed',
    category: category,
    status: status,
    priority: priority,
    progress: progress,
    assigned_date: todayStr,
    due_date: dateVal
  };

  state.tasks.push(newTask);
  saveTasksToLocalStorage();
  renderTasks();
  if (state.activeTab === 'progress') {
    renderProgressBoard();
  }
  closeAddTaskModal();
}

function saveTasksToLocalStorage() {
  localStorage.setItem('khetify_tasks', JSON.stringify(state.tasks));
}

// Progress Board Operations
function renderProgressBoard() {
  const isHi = state.language === 'hi';
  
  const searchInput = document.getElementById('progress-search');
  const query = searchInput ? searchInput.value.toLowerCase().trim() : '';
  
  const priorityFilter = document.getElementById('progress-filter-priority');
  const selectedPriority = priorityFilter ? priorityFilter.value : 'all';
  
  const sortSelect = document.getElementById('progress-sort');
  const sortBy = sortSelect ? sortSelect.value : 'due_date';
  
  // Filter
  let filtered = state.tasks.filter(task => {
    const titleMatch = (task.title_en && task.title_en.toLowerCase().includes(query)) ||
                       (task.title_hi && task.title_hi.toLowerCase().includes(query)) ||
                       (task.description && task.description.toLowerCase().includes(query));
                       
    const priorityMatch = selectedPriority === 'all' || task.priority === selectedPriority;
    
    return titleMatch && priorityMatch;
  });
  
  // Sort
  const priorityWeight = { critical: 4, high: 3, medium: 2, low: 1 };
  filtered.sort((a, b) => {
    if (sortBy === 'priority') {
      const wa = priorityWeight[a.priority] || 0;
      const wb = priorityWeight[b.priority] || 0;
      return wb - wa;
    } else {
      const da = a.due_date || '';
      const db = b.due_date || '';
      return da.localeCompare(db);
    }
  });
  
  // Partition
  const upcomingTasks = filtered.filter(t => t.status === 'planned');
  const pendingTasks = filtered.filter(t => t.status === 'pending' || t.status === 'in_progress');
  const doneTasks = filtered.filter(t => t.status === 'completed');
  
  // Counts
  const counterUpcoming = document.getElementById('counter-upcoming');
  const counterPending = document.getElementById('counter-pending');
  const counterDone = document.getElementById('counter-done');
  
  if (counterUpcoming) counterUpcoming.innerText = upcomingTasks.length;
  if (counterPending) counterPending.innerText = pendingTasks.length;
  if (counterDone) counterDone.innerText = doneTasks.length;

  const mobileCountUpcoming = document.getElementById('mobile-count-upcoming');
  const mobileCountPending = document.getElementById('mobile-count-pending');
  const mobileCountDone = document.getElementById('mobile-count-done');

  if (mobileCountUpcoming) mobileCountUpcoming.innerText = upcomingTasks.length;
  if (mobileCountPending) mobileCountPending.innerText = pendingTasks.length;
  if (mobileCountDone) mobileCountDone.innerText = doneTasks.length;
  
  // Lists
  renderColumnList('tasks-list-upcoming', upcomingTasks, 'planned');
  renderColumnList('tasks-list-pending', pendingTasks, 'pending');
  renderColumnList('tasks-list-done', doneTasks, 'completed');
}

function renderColumnList(containerId, tasks, columnType) {
  const container = document.getElementById(containerId);
  if (!container) return;
  
  const isHi = state.language === 'hi';
  
  if (tasks.length === 0) {
    let emptyMsg = '';
    let emptyIcon = '';
    if (columnType === 'planned') {
      emptyIcon = '🚀';
      emptyMsg = isHi ? 'कोई आगामी कार्य नहीं है' : 'No upcoming tasks planned';
    } else if (columnType === 'pending') {
      emptyIcon = '🌾';
      emptyMsg = isHi ? 'सभी कार्य पूर्ण हैं! लंबित कुछ नहीं' : 'No pending tasks left!';
    } else {
      emptyIcon = '✅';
      emptyMsg = isHi ? 'कोई कार्य पूर्ण नहीं हुआ है' : 'No tasks completed yet';
    }
    
    container.innerHTML = `
      <div class="board-empty-state">
        <div class="board-empty-icon">${emptyIcon}</div>
        <div class="board-empty-text">${emptyMsg}</div>
      </div>
    `;
    return;
  }
  
  container.innerHTML = tasks.map(task => {
    const title = isHi ? (task.title_hi || task.title_en) : (task.title_en || task.title_hi);
    const desc = task.description || '';
    const dateText = task.due_date ? formatDate(task.due_date, isHi) : '';
    const priorityText = i18n[state.language][`priority${capitalize(task.priority)}`] || task.priority;
    
    // Progress Bar for Pending
    let progressBarHTML = '';
    if (columnType === 'pending') {
      const prog = task.progress || 0;
      const statusText = task.status === 'in_progress' ? 
        (isHi ? 'प्रगति पर' : 'In Progress') : 
        (isHi ? 'लंबित' : 'Pending');
      const statusClass = task.status === 'in_progress' ? 'badge-status-progress' : 'badge-status-planned';
      
      progressBarHTML = `
        <div class="task-card-progress-wrapper">
          <div class="progress-text-row">
            <span class="badge badge-status ${statusClass}">${statusText}</span>
            <span>${prog}%</span>
          </div>
          <div class="progress-bar-container">
            <div class="progress-bar-fill" style="width: ${prog}%"></div>
          </div>
        </div>
      `;
    }
    
    let statusBadgeHTML = '';
    if (columnType === 'planned') {
      statusBadgeHTML = `<span class="badge badge-status badge-status-planned">${isHi ? 'नियोजित' : 'Planned'}</span>`;
    } else if (columnType === 'completed') {
      statusBadgeHTML = `<span class="badge badge-status badge-status-completed">${isHi ? 'पूर्ण' : 'Completed'}</span>`;
    }
    
    let actionButtonsHTML = '';
    if (columnType === 'planned') {
      actionButtonsHTML = `
        <button class="task-card-btn" onclick="updateTaskStatus(${task.id}, 'pending')" title="${isHi ? 'लंबित में भेजें' : 'Move to Pending'}">
          <i class="fa-solid fa-arrow-right"></i>
        </button>
      `;
    } else if (columnType === 'pending') {
      actionButtonsHTML = `
        <button class="task-card-btn" onclick="updateTaskStatus(${task.id}, 'planned')" title="${isHi ? 'नियोजित में भेजें' : 'Move to Planned'}" style="margin-right: 4px;">
          <i class="fa-solid fa-arrow-left"></i>
        </button>
        <button class="task-card-btn" onclick="updateTaskStatus(${task.id}, 'completed')" title="${isHi ? 'पूरा करें' : 'Move to Completed'}">
          <i class="fa-solid fa-check"></i>
        </button>
      `;
    } else if (columnType === 'completed') {
      actionButtonsHTML = `
        <button class="task-card-btn" onclick="updateTaskStatus(${task.id}, 'pending')" title="${isHi ? 'लंबित में भेजें' : 'Move to Pending'}">
          <i class="fa-solid fa-arrow-left"></i>
        </button>
      `;
    }
    
    return `
      <div class="task-card" draggable="true" ondragstart="handleDragStart(event, ${task.id})" id="task-${task.id}">
        <div class="task-card-header">
          <h5 class="task-card-title">${title}</h5>
          <div style="display:flex; flex-direction:column; align-items:flex-end; gap:4px;">
            <span class="badge badge-priority-${task.priority}">${priorityText}</span>
            ${statusBadgeHTML}
          </div>
        </div>
        ${desc ? `<p class="task-card-desc">${desc}</p>` : ''}
        ${progressBarHTML}
        <div class="task-card-footer">
          <div class="task-card-date">
            <i class="fa-solid fa-calendar-days"></i>
            <span>${dateText}</span>
          </div>
          <div class="task-card-actions">
            ${actionButtonsHTML}
            <button class="task-card-btn" onclick="deleteProgressTask(${task.id})" title="${isHi ? 'हटाएं' : 'Delete Task'}" style="background:rgba(211,47,47,0.1); color:#d32f2f; border-color:transparent;">
              <i class="fa-solid fa-trash-can"></i>
            </button>
          </div>
        </div>
      </div>
    `;
  }).join('');
}

function formatDate(dateStr, isHi) {
  if (!dateStr) return '';
  try {
    const date = new Date(dateStr);
    const monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const monthsHi = ['जनवरी', 'फरवरी', 'मार्च', 'अप्रैल', 'मई', 'जून', 'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'];
    
    const day = date.getDate();
    const month = date.getMonth();
    
    return isHi ? `${day} ${monthsHi[month]}` : `${monthsEn[month]} ${day}`;
  } catch (e) {
    return dateStr;
  }
}

function capitalize(s) {
  if (!s) return '';
  return s.charAt(0).toUpperCase() + s.slice(1);
}

function handleProgressFilterChange() {
  renderProgressBoard();
}

function updateTaskStatus(taskId, newStatus) {
  const task = state.tasks.find(t => t.id === taskId);
  if (task) {
    task.status = newStatus;
    task.completed = newStatus === 'completed';
    if (newStatus === 'completed') {
      task.progress = 100;
    } else if (newStatus === 'planned') {
      task.progress = 0;
    } else if (newStatus === 'pending' && task.progress === 100) {
      task.progress = 50;
    }
    
    saveTasksToLocalStorage();
    
    const cardEl = document.getElementById(`task-${taskId}`);
    if (cardEl) {
      cardEl.style.transform = 'scale(0.8)';
      cardEl.style.opacity = '0';
      cardEl.style.transition = 'all 0.3s ease';
    }
    
    setTimeout(() => {
      renderTasks();
      if (state.activeTab === 'progress') {
        renderProgressBoard();
      }
    }, 250);
  }
}

// ─── Delete Task Modal ───────────────────────────────────────────────────────

let _pendingDeleteTaskId = null;

function deleteProgressTask(taskId) {
  const task = state.tasks.find(t => t.id === taskId);
  if (!task) {
    showToast(state.language === 'hi' ? 'कार्य नहीं मिला।' : 'Task not found.', 'error');
    return;
  }

  _pendingDeleteTaskId = taskId;

  // Resolve the task title using the correct bilingual model fields
  const isHi = state.language === 'hi';
  const resolvedTitle =
    (isHi ? (task.title_hi || task.title_en) : (task.title_en || task.title_hi)) ||
    (isHi ? 'यह कार्य' : 'this task');

  // Populate the task name inside the modal
  const placeholder = document.getElementById('delete-task-title-placeholder');
  if (placeholder) placeholder.textContent = ` "${resolvedTitle}"`;

  // Reset confirm button state
  const confirmBtn = document.getElementById('confirm-delete-task-btn');
  if (confirmBtn) {
    confirmBtn.disabled = false;
    confirmBtn.innerHTML = state.language === 'hi' ? 'हटाएं' : 'Delete';
    confirmBtn.onclick = _executeDeleteTask;
  }

  const modal = document.getElementById('delete-task-modal');
  if (modal) {
    modal.style.display = 'flex';
    requestAnimationFrame(() => modal.classList.add('active'));
  }
}

function closeDeleteTaskModal() {
  _pendingDeleteTaskId = null;
  const modal = document.getElementById('delete-task-modal');
  if (modal) {
    modal.classList.remove('active');
    setTimeout(() => { modal.style.display = 'none'; }, 220);
  }
}

function _executeDeleteTask() {
  const taskId = _pendingDeleteTaskId;
  if (taskId == null) return;

  const confirmBtn = document.getElementById('confirm-delete-task-btn');
  if (confirmBtn) {
    confirmBtn.disabled = true;
    confirmBtn.innerHTML = `<i class="fa-solid fa-spinner fa-spin" style="margin-right:6px;"></i>${state.language === 'hi' ? 'हटाया जा रहा है…' : 'Deleting…'}`;
  }

  // Animate the task card out
  const cardEl = document.getElementById(`task-${taskId}`);
  if (cardEl) {
    cardEl.style.transition = 'all 0.22s ease';
    cardEl.style.transform = 'scale(0.88)';
    cardEl.style.opacity = '0';
  }

  setTimeout(() => {
    try {
      const existed = state.tasks.some(t => t.id === taskId);
      if (!existed) {
        closeDeleteTaskModal();
        showToast(state.language === 'hi' ? 'कार्य पहले से हटाया जा चुका है।' : 'Task was already removed.', 'warning');
        return;
      }

      state.tasks = state.tasks.filter(t => t.id !== taskId);
      saveTasksToLocalStorage();

      // Refresh all data-dependent views
      renderTasks();
      renderProgressBoard();
      renderMandiData();

      closeDeleteTaskModal();
      showToast(state.language === 'hi' ? 'कार्य सफलतापूर्वक हटाया गया।' : 'Task deleted successfully.', 'success');
    } catch (err) {
      console.error('[deleteTask] Error:', err);
      if (confirmBtn) {
        confirmBtn.disabled = false;
        confirmBtn.innerHTML = state.language === 'hi' ? 'हटाएं' : 'Delete';
      }
      showToast(state.language === 'hi' ? 'कार्य हटाने में विफल। पुनः प्रयास करें।' : 'Unable to delete task. Please try again.', 'error');
    }
  }, 230);
}

// Drag & Drop
let draggedTaskId = null;

function handleDragStart(event, taskId) {
  draggedTaskId = taskId;
  event.dataTransfer.setData('text/plain', taskId);
  event.dataTransfer.effectAllowed = 'move';
}

function allowDrop(event) {
  event.preventDefault();
}

function dragEnter(event) {
  event.preventDefault();
  const column = event.currentTarget;
  if (column) column.classList.add('drag-over');
}

function dragLeave(event) {
  const column = event.currentTarget;
  if (column) column.classList.remove('drag-over');
}

function handleDrop(event, newStatus) {
  event.preventDefault();
  const column = event.currentTarget;
  if (column) column.classList.remove('drag-over');
  
  const id = parseInt(event.dataTransfer.getData('text/plain')) || draggedTaskId;
  if (id) {
    updateTaskStatus(id, newStatus);
  }
  draggedTaskId = null;
}

// Switch progress board column tabs in mobile layout
function switchMobileProgressTab(tabType) {
  // tabType: 'upcoming' | 'pending' | 'done'
  document.querySelectorAll('.mobile-tab-btn').forEach(btn => {
    btn.classList.toggle('active', btn.id === `mobile-tab-btn-${tabType}`);
  });
  
  const skeleton = document.getElementById('progress-skeleton-loader');
  const board = document.getElementById('progress-kanban-board');
  
  if (skeleton) {
    skeleton.className = `board-columns active-${tabType}`;
  }
  if (board) {
    board.className = `board-columns active-${tabType}`;
  }
}
