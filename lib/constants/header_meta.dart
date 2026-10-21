// Auto-generated header metadata map.
// Edit the entries below to change header short label, hover/full label, and unit.

// Columns the backend dropped. It returns 400 if a saved screen or
// preferred-ratios request includes them, so strip them from anything we
// load (old saved prefs) or send.
const Set<String> kRemovedColumns = {
  'average_return_on_equity_5years',
  'change_in_promoter_holding',
  'pledged_percentage',
  'profit_growth_5years',
  'sales_growth_5years',
};

List<String> withoutRemovedColumns(Iterable<String> columns) =>
    columns.where((c) => !kRemovedColumns.contains(c)).toList();

const Map<String, Map<String, String>> headerMeta = {

  's_no': {
    'label': 'S.No.',
    'hover': 'Serial number',
    'unit': ''
  },

  'name': {
    'label': 'Name',
    'hover': 'Company name',
    'unit': ''
  },

  // bse_code now holds the NSE symbol (e.g. "RELIANCE"), not a BSE number.
  'bse_code': {
    // 'label': 'BSE',
    // 'hover': 'BSE code',
    'label': 'Symbol',
    'hover': 'NSE symbol',
    'unit': ''
  },
  'average_return_on_equity_3years': {
    'label': 'ROE 3Yr',
    'hover': 'Average return on equity (3 years)',
    'unit': '%'
  },
  // Removed: column dropped by backend (API returns 400 if sent)
  // 'average_return_on_equity_5years': {
    // 'label': 'ROE 5Yr',
    // 'hover': 'Average return on equity (5 years)',
    // 'unit': '%'
  // },
  // Removed: column dropped by backend (API returns 400 if sent)
  // 'change_in_promoter_holding': {
    // 'label': 'Prom Chg',
    // 'hover': 'Change in promoter holding',
    // 'unit': '%'
  // },
  'current_ratio': {
    'label': 'Current R.',
    'hover': 'Current ratio',
    'unit': ''
  },
  'debt_to_equity': {
    'label': 'D/E',
    'hover': 'Debt to equity ratio',
    'unit': ''
  },
  'earnings_yield': {
    'label': 'Earn Yld',
    'hover': 'Earnings yield',
    'unit': '%'
  },
  'enterprise_value': {
    'label': 'EV',
    'hover': 'Enterprise value',
    'unit': '₹.Cr.'
  },
  'evebitda': {
    'label': 'EV/EBITDA',
    'hover': 'Enterprise value / EBITDA',
    'unit': ''
  },
  'industry': {
    'label': 'Industry',
    'hover': 'Industry',
    'unit': ''
  },
  'industry_pe': {
    'label': 'Ind P/E',
    'hover': 'Industry P/E',
    'unit': ''
  },
  'interest_coverage_ratio': {
    'label': 'Int Cov',
    'hover': 'Interest coverage ratio',
    'unit': ''
  },
  'inventory_turnover_ratio': {
    'label': 'Inv Turn',
    'hover': 'Inventory turnover ratio',
    'unit': ''
  },
  'macd': {
    'label': 'MACD',
    'hover': 'MACD indicator',
    'unit': ''
  },
  'net_profit': {
    'label': 'Net Profit',
    'hover': 'Net profit',
    'unit': '₹.Cr.'
  },
  'net_profit_latest_quarter': {
    'label': 'NP Qtr',
    'hover': 'Net profit (latest quarter)',
    'unit': '₹.Cr.'
  },
  'opm_last_year': {
    'label': 'OPM LY',
    'hover': 'Operating profit margin (last year)',
    'unit': '%'
  },
  'peg_ratio': {
    'label': 'PEG',
    'hover': 'PEG ratio',
    'unit': ''
  },
  // Removed: column dropped by backend (API returns 400 if sent)
  // 'pledged_percentage': {
    // 'label': 'Pledged %',
    // 'hover': 'Pledged shares percent',
    // 'unit': '%'
  // },
  'price_to_book_value': {
    'label': 'P/B',
    'hover': 'Price to book value',
    'unit': ''
  },
  'price_to_earning': {
    'label': 'P/E',
    'hover': 'Price to earnings',
    'unit': ''
  },
  'price_to_free_cash_flow': {
    'label': 'P/FCF',
    'hover': 'Price to free cash flow',
    'unit': ''
  },
  'price_to_sales': {
    'label': 'P/S',
    'hover': 'Price to sales',
    'unit': ''
  },
  'profit_after_tax': {
    'label': 'PAT',
    'hover': 'Profit after tax',
    'unit': '₹.Cr.'
  },
  'profit_after_tax_last_year': {
    'label': 'PAT LY',
    'hover': 'Profit after tax (last year)',
    'unit': '₹.Cr.'
  },
  'profit_after_tax_latest_quarter': {
    'label': 'PAT Qtr',
    'hover': 'Profit after tax (latest quarter)',
    'unit': '₹.Cr.'
  },
  'profit_before_tax_last_year': {
    'label': 'PBT LY',
    'hover': 'Profit before tax (last year)',
    'unit': '₹.Cr.'
  },
  'profit_growth': {
    'label': 'Profit Gr%',
    'hover': 'Profit growth',
    'unit': '%'
  },
  'profit_growth_3years': {
    'label': 'Profit Gr 3Y',
    'hover': 'Profit growth (3 years)',
    'unit': '%'
  },
  // Removed: column dropped by backend (API returns 400 if sent)
  // 'profit_growth_5years': {
    // 'label': 'Profit Gr 5Y',
    // 'hover': 'Profit growth (5 years)',
    // 'unit': '%'
  // },
  'promoter_holding': {
    'label': 'Promoter %',
    // 'hover': 'Promoter holding percent',
    'hover': 'Promoter holding (approx.)',
    'unit': '%'
  },
  'quick_ratio': {
    'label': 'Quick R.',
    'hover': 'Quick ratio',
    'unit': ''
  },
  'return_on_assets': {
    'label': 'ROA',
    'hover': 'Return on assets',
    'unit': '%'
  },
  'return_on_capital_employed': {
    'label': 'ROCE',
    'hover': 'Return on capital employed',
    'unit': '%'
  },
  'return_on_equity': {
    'label': 'ROE',
    'hover': 'Return on equity',
    'unit': '%'
  },
  'return_over_1year': {
    'label': '1Yr Ret %',
    'hover': 'Return over 1 year',
    'unit': '%'
  },
  'return_over_3months': {
    'label': '3M Ret %',
    'hover': 'Return over 3 months',
    'unit': '%'
  },
  'return_over_3years': {
    'label': '3Yr Ret %',
    'hover': 'Return over 3 years',
    'unit': '%'
  },
  'return_over_5years': {
    'label': '5Yr Ret %',
    'hover': 'Return over 5 years',
    'unit': '%'
  },
  'return_over_6months': {
    'label': '6M Ret %',
    'hover': 'Return over 6 months',
    'unit': '%'
  },
  'rsi': {
    'label': 'RSI',
    'hover': 'Relative Strength Index',
    'unit': ''
  },
  'sales_growth': {
    'label': 'Sales Gr%',
    'hover': 'Sales growth',
    'unit': '%'
  },
  'sales_growth_3years': {
    'label': 'Sales Gr 3Y',
    'hover': 'Sales growth (3 years)',
    'unit': '%'
  },
  // Removed: column dropped by backend (API returns 400 if sent)
  // 'sales_growth_5years': {
    // 'label': 'Sales Gr 5Y',
    // 'hover': 'Sales growth (5 years)',
    // 'unit': '%'
  // },
  'sales_latest_quarter': {
    'label': 'Sales Qtr',
    'hover': 'Sales (latest quarter)',
    'unit': '₹.Cr.'
  },
  'sales_preceding_year': {
    'label': 'Sales LY',
    'hover': 'Sales (preceding year)',
    'unit': '₹.Cr.'
  },
  'working_capital': {
    'label': 'Working Cap',
    'hover': 'Working capital',
    'unit': '₹.Cr.'
  },
  'yoy_quarterly_profit_growth': {
    'label': 'YoY Qtr Profit %',
    'hover': 'Year-over-year quarterly profit growth',
    'unit': '%'
  },
  'yoy_quarterly_sales_growth': {
    'label': 'YoY Qtr Sales %',
    'hover': 'Year-over-year quarterly sales growth',
    'unit': '%'
  },
  'ticker': {
    'label': 'Ticker',
    'hover': 'Trading ticker / symbol',
    'unit': ''
  },

  // Additional API fields / aliases requested by user
  'current_price': {
    'label': 'CMP',
    'hover': 'Current Market Price',
    'unit': '₹'
  },

  'debt': {
    'label': 'Debt',
    'hover': 'Total debt',
    'unit': '₹.Cr.'
  },
  'dividend_yield': {
    'label': 'Div Yld',
    'hover': 'Dividend Yield',
    'unit': '%'
  },
  'eps': {
    'label': 'EPS',
    'hover': 'Earnings per share',
    'unit': '₹'
  },
  'market_capitalization': {
    'label': 'Mar Cap',
    'hover': 'Market Capitalization',
    'unit': '₹.Cr.'
  },

  'sales': {
    'label': 'Sales',
    'hover': 'Sales (latest)',
    'unit': '₹.Cr.'
  },
  'volume': {
    'label': 'Vol.',
    'hover': 'Trading Volume',
    'unit': ''
  },
  'opm': {
    'label': 'OPM',
    'hover': 'Operating profit margin',
    'unit': '%'
  },

  // Fallback: you can add any other keys here
};

// End of header_meta.dart
