// Hosted URL (production) — Render free tier, sleeps after 15 min idle.
// API base is '$baseUrl/api/v1'; call sites append '/api/v1/...'.
// Keep the active line first: scripts/generate_sitemaps.dart regex-reads the first `baseUrl =`.
const String baseUrl = 'https://screener-backend2.onrender.com';
// const String baseUrl = 'https://screener-backend-production-c7e2.up.railway.app';

// Ved's System
// const String baseUrl = 'http://127.0.0.1:8000';
// Amish System
// const String baseUrl = 'https://apparent-merely-flea.ngrok-free.app';
// Ved's ngrok
// const String baseUrl = 'https://7ff4a9386939.ngrok-free.app';
// Testing Backend URL
// const String baseUrl = 'https://screener-backend-testing.up.railway.app';

// Removed: payments discontinued (Razorpay gone)
// Razorpay Live Keys
// const String razorpayKey = 'rzp_live_RGK2oJTZJjfC6e';
// Razorpay Test Keys
//  const String razorpayKey = 'rzp_test_XidzC4i83Alevs';
