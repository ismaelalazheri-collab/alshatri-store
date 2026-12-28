const fs = require('fs');
const path = require('path');

const DOMAIN = 'https://alshatri.online';
const PUBLIC_DIR = path.join(__dirname, '..', 'public');

const POLICY_PATHS = {
  return: '/return-policy/',
  shipping: '/shipping-policy/'
};

const RETURN_POLICY = {
  title: 'سياسة الاسترجاع والاستبدال | الشاطري لمواد البناء',
  heading: 'سياسة الاسترجاع والاستبدال',
  description: 'تعرف على شروط ومدة وإجراءات الاسترجاع والاستبدال لدى شركة علي الشاطري التجارية لمواد البناء والعوازل.',
  sections: [
    ['مدة الاسترجاع', [
      'يمكن إرجاع المنتجات خلال 14 يومًا من تاريخ الشراء.',
      'المنتجات المعيبة قابلة للإرجاع خلال 30 يومًا من تاريخ الشراء.'
    ]],
    ['شروط قبول الاسترجاع', [
      'يجب أن يكون المنتج بحالته الأصلية وغير مستخدم.',
      'يجب تقديم الفاتورة أو الإيصال عند طلب الاسترجاع.',
      'المنتجات المخصصة أو المصنوعة حسب الطلب غير قابلة للإرجاع، إلا عند وجود عيب في التصنيع.'
    ]],
    ['إجراءات الاسترجاع واسترداد المبلغ', [
      'تواصل معنا عبر الهاتف أو البريد الإلكتروني أو واتساب لطلب الاسترجاع.',
      'يتم فحص المنتج والتحقق من استيفائه لشروط السياسة قبل قبول الطلب.',
      'يتم استرداد المبلغ خلال 7 إلى 14 يوم عمل بعد الفحص والقبول.'
    ]]
  ]
};

const SHIPPING_POLICY = {
  title: 'سياسة الشحن والتوصيل | الشاطري لمواد البناء',
  heading: 'سياسة الشحن والتوصيل',
  description: 'تعرف على نطاق ومدة الشحن والتوصيل لدى شركة علي الشاطري التجارية لمواد البناء والعوازل.',
  sections: [
    ['رسوم التوصيل', [
      'التوصيل مجاني داخل مدينة جدة.',
      'يتوفر التوصيل المجاني في بعض مناطق المملكة حسب موقع العميل وتوفر الخدمة.'
    ]],
    ['مدة التوصيل', [
      'مدة التوصيل الحالية من 6 إلى 8 ساعات داخل نطاق الخدمة.'
    ]],
    ['الاستفسار عن التوصيل', [
      'تختلف إمكانية التوصيل بحسب موقع العميل وتوفر الخدمة. يرجى التواصل معنا قبل الطلب لتأكيد النطاق والمدة المتوقعة.'
    ]]
  ]
};

function escapeHtml(value) {
  return String(value || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function policyHtml(policy, urlPath) {
  const canonical = `${DOMAIN}${urlPath}`;
  const sections = policy.sections.map(([title, items]) => `
      <section class="policy-section">
        <h2>${escapeHtml(title)}</h2>
        <ul>${items.map(item => `<li>${escapeHtml(item)}</li>`).join('')}</ul>
      </section>`).join('');

  const jsonLd = JSON.stringify({
    '@context': 'https://schema.org',
    '@type': 'WebPage',
    name: policy.title,
    description: policy.description,
    url: canonical,
    inLanguage: 'ar',
    isPartOf: { '@type': 'WebSite', name: 'الشاطري لمواد البناء', url: `${DOMAIN}/` }
  }, null, 2);

  return `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${escapeHtml(policy.title)}</title>
  <meta name="description" content="${escapeHtml(policy.description)}">
  <meta name="robots" content="index, follow, max-image-preview:large">
  <link rel="canonical" href="${canonical}">
  <link rel="icon" type="image/png" href="/assets/images/logo.png">
  <style>
    :root { color-scheme: light; --primary: #01417E; --ink: #172033; --muted: #526176; --line: #dfe7f0; --surface: #fff; --page: #f6f9fc; }
    * { box-sizing: border-box; }
    body { margin: 0; background: var(--page); color: var(--ink); font-family: Arial, "Tahoma", sans-serif; line-height: 1.9; }
    header { background: var(--primary); color: #fff; padding: 20px 16px; }
    .nav, main, footer { max-width: 860px; margin: 0 auto; }
    .nav { display: flex; justify-content: space-between; align-items: center; gap: 16px; }
    .brand { color: #fff; text-decoration: none; font-weight: 700; }
    .back { color: #fff; text-decoration: none; opacity: .92; }
    main { padding: 34px 16px 52px; }
    .card { background: var(--surface); border: 1px solid var(--line); border-radius: 18px; padding: 28px; box-shadow: 0 8px 24px rgba(20, 49, 82, .06); }
    h1 { color: var(--primary); font-size: clamp(25px, 4vw, 36px); line-height: 1.35; margin: 0 0 12px; }
    .intro { color: var(--muted); margin: 0 0 26px; }
    .policy-section { border-top: 1px solid var(--line); padding-top: 20px; margin-top: 22px; }
    h2 { color: var(--primary); font-size: 21px; margin: 0 0 8px; }
    ul { margin: 0; padding-right: 22px; }
    li { margin: 6px 0; }
    .contact { background: #eef5fb; border-radius: 14px; padding: 18px; margin-top: 28px; }
    .contact strong { color: var(--primary); }
    .policy-links { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 26px; }
    .policy-links a { color: var(--primary); font-weight: 700; }
    footer { color: var(--muted); padding: 0 16px 28px; font-size: 13px; }
    @media (max-width: 560px) { .card { padding: 21px 18px; } .nav { align-items: flex-start; flex-direction: column; gap: 5px; } }
  </style>
  <script type="application/ld+json">${jsonLd}</script>
</head>
<body>
  <header><div class="nav"><a class="brand" href="/">الشاطري لمواد البناء</a><a class="back" href="/">العودة إلى الرئيسية</a></div></header>
  <main>
    <article class="card">
      <h1>${escapeHtml(policy.heading)}</h1>
      <p class="intro">${escapeHtml(policy.description)}</p>
      ${sections}
      <div class="contact"><strong>للاستفسارات:</strong><br>الهاتف: 0573166318<br>البريد الإلكتروني: najeebaslan2019@gmail.com<br>واتساب: 0573166318</div>
      <nav class="policy-links" aria-label="روابط السياسات"><a href="${POLICY_PATHS.return}">سياسة الاسترجاع والاستبدال</a><a href="${POLICY_PATHS.shipping}">سياسة الشحن والتوصيل</a></nav>
    </article>
  </main>
  <footer>© ${new Date().getFullYear()} شركة علي الشاطري التجارية. جميع الحقوق محفوظة.</footer>
</body>
</html>
`;
}

function generatePolicyPages() {
  const pages = [
    [POLICY_PATHS.return, RETURN_POLICY],
    [POLICY_PATHS.shipping, SHIPPING_POLICY]
  ];
  for (const [urlPath, policy] of pages) {
    const outputDir = path.join(PUBLIC_DIR, urlPath.replace(/^\//, '').replace(/\/$/, ''));
    fs.mkdirSync(outputDir, { recursive: true });
    fs.writeFileSync(path.join(outputDir, 'index.html'), policyHtml(policy, urlPath), 'utf8');
  }
}

module.exports = { POLICY_PATHS, generatePolicyPages };

if (require.main === module) {
  generatePolicyPages();
  console.log('Generated static return and shipping policy pages.');
}
