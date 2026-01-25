// Small hard-coded registry of popular screens with SEO hints.
// Keep this file minimal; you can later load from JSON or a backend.
const Map<String, Map<String, dynamic>> popularScreens = {
  'promoter-stake-increase-in-fundamentally-strong-companies': {
    'title': 'Promoter Stake Increase in Fundamentally Strong Companies',
    'slug': 'promoter-stake-increase-in-fundamentally-strong-companies',
    'description': '''The screen identifies fundamentally strong companies where promoters have increased their equity stake, a signal often interpreted as management’s confidence in the business’s long-term prospects. The filter focuses on companies with a market capitalization greater than 500, ensuring a baseline level of scale and stability while excluding very small or illiquid stocks.

To assess operational efficiency and capital allocation quality, the screen applies a Return on Capital Employed (ROCE) threshold greater than 20%, highlighting businesses that generate strong operating profits relative to the capital invested in them. In addition, it requires an average Return on Equity (ROE) above 20% over both the last 3 years and the last 5 years, ensuring that profitability is not only high but also consistent across market cycles.

The key behavioral signal in this screen is a positive change in promoter holding, indicating that promoters have increased their ownership in the company. Such increases are often viewed as a sign of conviction, alignment with minority shareholders, and belief in future growth, as promoters are committing additional capital to their own businesses.

By combining promoter stake increases with high and sustained profitability metrics, this screen helps investors identify quality companies where strong financial performance is reinforced by insider confidence. It is particularly useful for long-term investors seeking fundamentally sound businesses with aligned ownership and a demonstrated ability to compound capital efficiently over time.''',
    'keywords': [
      'promoter buying signals',
      'promoter stake increase',
      'promoter stake increase screener',
      'promoter holding increase stocks',
      'fundamentally strong companies screener',
      'high ROCE high ROE stocks',
      'insider buying India stocks',
      'promoter buying signals',
      'ROCE>20',
      'ROE>20',
      'stock screener',
      'fundamental screener'
    ],
    'priority': 0.92
  }
  ,
  'oversold-stocks-as-per-rsi': {
    'title': 'Oversold Stocks as per RSI (0-30)',
    'slug': 'oversold-stocks-as-per-rsi',
    'description': '''The screen identifies stocks with a Relative Strength Index (RSI) between 0 and 30, a widely used technical indicator that signals oversold market conditions. An RSI in this range typically suggests that selling pressure may have been excessive and that the stock could be nearing a potential reversal or short-term price stabilization. Traders and investors often use this criterion to spot momentum exhaustion, evaluate mean-reversion opportunities, and identify stocks that may be undervalued in the near term. This screen is particularly useful for swing traders and short-term investors looking to time entries after sharp pullbacks, while also serving as a starting point for deeper fundamental or technical analysis.''',
    'keywords': [
      'oversold stocks RSI 30',
      'RSI between 0 and 30 stocks',
      'RSI oversold stock screener',
      'technical analysis RSI screener',
      'RSI based stock filter',
      'relative strength index oversold'
    ],
    'priority': 0.75
  }
  ,
  'peter-lynch58-growth-at-reasonable-price-40garp41': {
    'title': 'Peter Lynch — Growth At Reasonable Price (GARP)',
    'slug': 'peter-lynch58-growth-at-reasonable-price-40garp41',
    'description': '''Lynch focused on fast-growing companies with reasonable valuations, emphasizing the PEG ratio and strong balance sheets.''',
    'keywords': [
      'Peter Lynch GARP strategy',
      'growth at reasonable price stocks',
      'GARP investing screener',
      'Peter Lynch stock picks',
      'PEG ratio growth stocks'
    ],
    'priority': 0.8
  },
  'carl-icahn58-activist-value': {
    'title': 'Carl Icahn Style Activist Value Screener',
    'slug': 'carl-icahn58-activist-value',
    'description': '''Icahn targets undervalued companies where he can influence management to unlock value. This screener looks for companies trading below intrinsic value with signs of activist opportunity — low valuation multiples, meaningful insider/insider-like ownership, and catalyst potential for operational or capital-structure improvements. Use this to find candidates where shareholder activism or management change could unlock value for long-term investors.''',
    'keywords': [
      'Carl Icahn activist investor',
      'Carl Icahn value investing',
      'Icahn style activist value',
      'activist value investing strategy',
      'activist value stock screener'
    ],
    'priority': 0.85
  },
  
  'the-benjamin-graham-value-screener': {
    'title': 'The Benjamin Graham Value Screener',
    'slug': 'the-benjamin-graham-value-screener',
    'description': '''Benjamin Graham, widely regarded as the founder of value investing, taught Warren Buffett the principle of acquiring stocks that sell well under their intrinsic worth.''',
    'keywords': [
      'Benjamin Graham value screener',
      'Graham value investing strategy',
      'classic value stock screener',
      'father of value investing stocks',
      'Graham Buffett value approach'
    ],
    'priority': 0.82
  },

  'cigar-butt-by-warren-buffet': {
    'title': 'Cigar-Butt Investing — Early Buffett Strategy',
    'slug': 'cigar-butt-by-warren-buffet',
    'description': '''In his early days, Warren Buffett focused on companies priced below their net working capital and carrying minimal debt. This 'cigar-butt' approach sought deeply undervalued firms where simple balance-sheet metrics suggested the company was worth more dead than alive, offering investors an asymmetric margin of safety.''',
    'keywords': [
      'cigar-butt investing Buffett',
      'Warren Buffett cigar butt strategy',
      'net working capital value stocks',
      'low debt undervalued companies',
      'Buffett early value investing'
    ],
    'priority': 0.78
  },

 };

