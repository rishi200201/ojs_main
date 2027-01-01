<?php

/**
 * Automated one-time BJISA setup script for Railway deployments.
 * Runs ONLY when the database has no `versions` table yet (fresh MariaDB).
 * Zero secrets stored in code — reads admin credentials from env vars.
 */

require_once '/var/www/html/tools/bootstrap.php';

use APP\core\Application;
use APP\facades\Repo;
use APP\plugins\generic\staticPages\classes\StaticPagesDAO;
use Illuminate\Support\Facades\DB;
use PKP\db\DAORegistry;
use PKP\navigationMenu\NavigationMenuItem;
use PKP\security\Validation;

class RailwayBootstrapBjisaTool extends \PKP\cliTool\CommandLineTool
{
    public function execute()
    {
        $locale = 'en';
        $contextId = 1;
        $appUrl = rtrim(getenv('APP_URL') ?: 'https://ojsmain-production.up.railway.app', '/');
        $adminEmail = getenv('OJS_ADMIN_EMAIL') ?: 'admin@localhost.test';

        // 1. Ensure BJISA journal exists (id = 1)
        $contextDao = Application::getContextDAO();
        $context = $contextDao->getById($contextId);
        if (!$context) {
            throw new RuntimeException('Expected initial journal context (id=1) to be created before running bootstrap.');
        }

        $aboutHtml = <<<'HTML'
<p>Welcome to the <strong>Balthy Journal of Intelligent Systems and Applications (BJISA)</strong>, a premier peer-reviewed scholarly publication dedicated to advancing the frontiers of artificial intelligence, intelligent systems, and their real-world applications.</p>
<h3>Our Publisher</h3>
<p>BJISA is proudly published and managed by <strong>Varasiddhi Vinayaka Academic Press</strong>, an independent international publisher committed to fostering scholarly excellence, rigorous peer review, and cutting-edge dissemination of knowledge across the global research community.</p>
<h3>Vision</h3>
<blockquote class="bjisa-vision">&ldquo;To create wisdom and make scientific contents accessible to all.&rdquo;</blockquote>
<p>At the heart of BJISA and Varasiddhi Vinayaka Academic Press lies a shared belief: scientific discovery should not be confined behind barriers, but should serve as a catalyst for global progress. Our vision is to cultivate deep scientific wisdom and remove obstacles to knowledge sharing, ensuring that groundbreaking research in intelligent systems is freely, equitably, and openly accessible to researchers, educators, students, and practitioners worldwide.</p>
<h3>Why Publish With Us?</h3>
<ul>
  <li><strong>Open Access Commitment:</strong> Available to the global public without subscription barriers.</li>
  <li><strong>Rigorous Peer Review:</strong> Guided by an international editorial board of distinguished experts.</li>
  <li><strong>Global Visibility:</strong> Broad indexing, digital archiving, and cross-disciplinary reach.</li>
</ul>
<div class="bjisa-callout"><strong>ISSN:</strong> In process &nbsp;|&nbsp; <strong>License:</strong> CC BY 4.0 &nbsp;|&nbsp; <strong>Publishing Model:</strong> Gold Open Access</div>
HTML;

        $aimsScopeHtml = <<<'HTML'
<p>The <strong>Balthy Journal of Intelligent Systems and Applications (BJISA)</strong> is an open-access, peer-reviewed journal dedicated to publishing high-quality research on the theoretical foundations, algorithmic developments, and real-world applications of artificial intelligence and intelligent computing.</p>
<h2>Core Subject Domains &amp; Tracks</h2>
<div class="bjisa-grid">
  <div class="bjisa-card"><span class="bjisa-card-code">Track 01</span><h3>AI &amp; Machine Learning Foundations</h3><ul><li>Deep learning architectures, neural networks, and reinforcement learning.</li><li>Generative AI, Large Language Models (LLMs), and foundation models.</li><li>Optimization algorithms, evolutionary computing, and swarm intelligence.</li><li>Small data learning, transfer learning, and meta-learning strategies.</li></ul></div>
  <div class="bjisa-card"><span class="bjisa-card-code">Track 02</span><h3>Computer Vision &amp; NLP</h3><ul><li>Image processing, video analysis, object detection, and scene understanding.</li><li>Multimodal AI (integrating text, vision, audio, and sensor data).</li><li>Computational linguistics, sentiment analysis, speech recognition, and translation.</li><li>Document intelligence and spatial computing.</li></ul></div>
  <div class="bjisa-card"><span class="bjisa-card-code">Track 03</span><h3>Intelligent Systems, IoT &amp; Edge AI</h3><ul><li>Smart grids, intelligent transportation systems (ITS), and smart cities.</li><li>Edge AI, embedded intelligent systems, and low-power hardware acceleration.</li><li>Multi-agent systems, distributed intelligence, and swarm robotics.</li><li>Context-aware computing, ambient intelligence, and adaptive user interfaces.</li></ul></div>
  <div class="bjisa-card"><span class="bjisa-card-code">Track 04</span><h3>Robotics, Autonomy &amp; Control</h3><ul><li>Autonomous navigation, path planning, and SLAM.</li><li>Human-robot interaction (HRI) and collaborative robotics (cobots).</li><li>Intelligent control systems, digital twins, and predictive maintenance.</li></ul></div>
  <div class="bjisa-card"><span class="bjisa-card-code">Track 05</span><h3>Trustworthy, Responsible &amp; Applied AI</h3><ul><li>Explainable AI (XAI), model interpretability, and algorithmic fairness.</li><li>AI security, adversarial defense, privacy-preserving ML, and federated learning.</li><li>Applied AI in Healthcare, Finance, Cyber-Physical Systems, and Industrial Automation.</li></ul></div>
</div>
<h2>Article Types Accepted</h2>
<ul>
  <li><strong>Original Research Articles (ORA):</strong> Full-length theoretical or empirical contributions.</li>
  <li><strong>Review &amp; Survey Papers (RSP):</strong> Comprehensive state-of-the-art evaluations.</li>
  <li><strong>Short Communications / Technical Letters (SCTL):</strong> Concise preliminary findings, datasets, or benchmarks.</li>
  <li><strong>Case Studies &amp; Applied System Reports (CSASR):</strong> Real-world industry or societal implementations.</li>
</ul>
HTML;

        $authorGuidelinesHtml = <<<'HTML'
<p>The <strong>Balthy Journal of Intelligent Systems and Applications (BJISA)</strong> welcomes high-quality original research articles, reviews, short communications, and case studies in intelligent computing and artificial intelligence.</p>
<h3>1. Submission Checklist</h3>
<ul>
  <li>The manuscript has not been previously published and is not under consideration elsewhere.</li>
  <li>The submission file is in Microsoft Word (<code>.docx</code>) or LaTeX (<code>.tex</code> with PDF) format.</li>
  <li>All figures are high-resolution (minimum 300 DPI).</li>
  <li>References strictly follow the <strong>Vancouver Reference Style</strong>.</li>
  <li>All authors have approved the manuscript and agreed to the APC policy upon acceptance.</li>
</ul>
<h3>2. Formatting &amp; Structure</h3>
<ul>
  <li><strong>Language:</strong> Clear, concise English (US or UK consistency).</li>
  <li><strong>Length:</strong> Original research papers typically 4,000&ndash;8,000 words.</li>
  <li><strong>Title Page:</strong> Title, author names, affiliations, ORCID IDs, and corresponding author email.</li>
  <li><strong>Abstract:</strong> 150&ndash;250 words; <strong>Keywords:</strong> 4 to 6 keywords.</li>
</ul>
<h3>3. Figures &amp; Illustrations</h3>
<table class="bjisa-table">
  <thead><tr><th>Metric</th><th>Specification</th></tr></thead>
  <tbody>
    <tr><td><strong>Minimum Resolution</strong></td><td>300 DPI (photos); 600&ndash;1200 DPI (line art/graphs)</td></tr>
    <tr><td><strong>Accepted Formats</strong></td><td>TIFF, PNG, EPS, or high-quality JPEG</td></tr>
    <tr><td><strong>Sizing</strong></td><td>85 mm (single column) or 175 mm (full page width)</td></tr>
    <tr><td><strong>Captions</strong></td><td>Concise, numbered caption placed below each visual</td></tr>
  </tbody>
</table>
<h3>4. Reference Style (Vancouver)</h3>
<p>Cite numerically in square brackets: <code>[1]</code>, <code>[2, 3]</code>, or <code>[4-7]</code>.</p>
<ol>
  <li>Vaswani A, Shazeer N, Parmar N, Uszkoreit J, Jones L, Gomez AN, et al. Attention is all you need. Adv Neural Inf Process Syst. 2017;30:5998&ndash;6008.</li>
  <li>He K, Zhang X, Ren S, Sun J. Deep residual learning for image recognition. In: Proc IEEE CVPR. 2016. p. 770&ndash;778.</li>
  <li>Goodfellow I, Bengio Y, Courville A. Deep Learning. Cambridge (MA): MIT Press; 2016.</li>
  <li>Open Journal Systems [Internet]. Public Knowledge Project; 2024 [cited 2026 Oct 28]. Available from: https://pkp.sfu.ca/ojs/</li>
</ol>
<h3>5. Article Processing Charge (APC)</h3>
<ul>
  <li><strong>Submission Fee:</strong> $0 USD</li>
  <li><strong>APC:</strong> $500 USD per accepted article (charged only upon formal acceptance)</li>
  <li><strong>Waivers:</strong> Considered for corresponding authors from low-income countries.</li>
</ul>
HTML;

        $openAccessHtml = <<<'HTML'
<p>All articles published in the <strong>Balthy Journal of Intelligent Systems and Applications (BJISA)</strong> are published under a Gold Open Access model and licensed under <a href="https://creativecommons.org/licenses/by/4.0/" target="_blank" rel="noopener">Creative Commons Attribution 4.0 International (CC BY 4.0)</a>.</p>
<ul>
  <li><strong>Immediate &amp; Free Access:</strong> No paywalls, subscription fees, or registration required to read.</li>
  <li><strong>Share &amp; Adapt:</strong> Anyone may redistribute, remix, and build upon published work with proper attribution.</li>
  <li><strong>Copyright Retention:</strong> Authors retain full copyright and may self-archive all versions (Preprint, AAM, Published PDF).</li>
</ul>
HTML;

        $ethicsHtml = <<<'HTML'
<p>The <strong>Balthy Journal of Intelligent Systems and Applications (BJISA)</strong> upholds strict standards of scholarly integrity, transparency, and fairness.</p>
<h3>1. Plagiarism &amp; Originality</h3>
<ul>
  <li>Total similarity index must be <strong>less than 15%</strong>; single source must <strong>not exceed 3%</strong>.</li>
  <li>Manuscripts exceeding 15% similarity are rejected or returned for revision prior to peer review.</li>
</ul>
<h3>2. AI &amp; Large Language Models (LLMs) Policy</h3>
<ul>
  <li>AI tools and LLMs do not qualify for authorship.</li>
  <li>Any AI assistance in writing, analysis, or figure generation must be disclosed under an <strong>&ldquo;AI Declaration&rdquo;</strong> section before References.</li>
  <li>Authors remain fully accountable for accuracy, integrity, and originality.</li>
</ul>
<h3>3. Authorship &amp; Changes</h3>
<p>Author names and order cannot be changed, added, or removed after submission except via signed written request from all co-authors approved by the Editor-in-Chief.</p>
<h3>4. Peer Review &amp; Editorial Responsibilities</h3>
<ul>
  <li><strong>Double-Blind Peer Review</strong> for unbiased confidential evaluation.</li>
  <li>Mandatory conflict-of-interest disclosure; corrections and retractions follow COPE guidelines.</li>
</ul>
HTML;

        $apcHtml = <<<'HTML'
<p><strong>BJISA</strong> operates as a fully Open Access journal published by <strong>Varasiddhi Vinayaka Academic Press</strong> under CC BY 4.0.</p>
<table class="bjisa-table">
  <thead><tr><th>Fee Type</th><th>Amount</th><th>Details</th></tr></thead>
  <tbody>
    <tr><td><strong>Submission Fee</strong></td><td>$0 USD</td><td>No fees to submit for peer review.</td></tr>
    <tr><td><strong>Article Processing Charge (APC)</strong></td><td>$500 USD</td><td>Charged only after formal acceptance.</td></tr>
    <tr><td><strong>Waivers &amp; Discounts</strong></td><td>Upon Request</td><td>Available for low-income countries prior to or during submission.</td></tr>
  </tbody>
</table>
HTML;

        $homeHtml = <<<'HTML'
<section class="bjisa-hero" aria-label="Welcome to BJISA">
  <span class="bjisa-eyebrow">BJISA &bull; Peer-Reviewed &bull; Gold Open Access</span>
  <h1 class="bjisa-hero-title">Balthy Journal of Intelligent Systems and Applications</h1>
  <p class="bjisa-vision">&ldquo;To create wisdom and make scientific contents accessible to all.&rdquo;</p>
  <p class="bjisa-hero-lead">An independent, international, open-access journal published by <strong>Varasiddhi Vinayaka Academic Press</strong>, bridging foundational research in artificial intelligence and intelligent computing with real-world impact across industry, healthcare, science, and society.</p>
  <div class="bjisa-meta-badges">
    <span class="bjisa-badge">CC BY 4.0 License</span>
    <span class="bjisa-badge">Submission Fee: $0</span>
    <span class="bjisa-badge">APC: $500 USD (upon acceptance)</span>
    <span class="bjisa-badge">ISSN: In process</span>
  </div>
  <div class="bjisa-cta-row">
    <a class="bjisa-btn" href="/index.php/bjisa/submission">Submit a Manuscript</a>
    <a class="bjisa-btn bjisa-btn-outline" href="/index.php/bjisa/user/register">Create Free Account</a>
    <a class="bjisa-btn bjisa-btn-outline" href="/index.php/bjisa/about/submissions">Guide for Authors</a>
  </div>
</section>
<h2 class="bjisa-section-heading">How to Publish in 4 Simple Steps</h2>
<p class="bjisa-section-sub">A clear, fast, and author-friendly submission process from account setup to open-access publication.</p>
<div class="bjisa-steps">
  <div class="bjisa-step"><span class="bjisa-step-num">1</span><h3>Register or Sign In</h3><p>Create your free author account in under a minute using the Register button above.</p></div>
  <div class="bjisa-step"><span class="bjisa-step-num">2</span><h3>Prepare Manuscript</h3><p>Format in Word (.docx) or LaTeX (.tex + PDF) with 300+ DPI figures and Vancouver references.</p></div>
  <div class="bjisa-step"><span class="bjisa-step-num">3</span><h3>Submit Online ($0)</h3><p>Select your article track, upload files, add co-authors and keywords, and submit with no upfront fee.</p></div>
  <div class="bjisa-step"><span class="bjisa-step-num">4</span><h3>Review &amp; Publish</h3><p>Evaluated via peer review and published openly worldwide under CC BY 4.0.</p></div>
</div>
<h2 class="bjisa-section-heading">Core Subject Domains &amp; Tracks</h2>
<p class="bjisa-section-sub">We welcome theoretical, algorithmic, and applied contributions across five focused research domains.</p>
<div class="bjisa-grid">
  <div class="bjisa-card"><span class="bjisa-card-code">Track 01</span><h3>AI &amp; Machine Learning Foundations</h3><p>Deep learning, reinforcement learning, Generative AI, LLMs, foundation models, optimization, evolutionary computing, and meta-learning.</p></div>
  <div class="bjisa-card"><span class="bjisa-card-code">Track 02</span><h3>Computer Vision &amp; NLP</h3><p>Image and video analysis, object detection, multimodal AI, computational linguistics, speech recognition, document intelligence, and spatial computing.</p></div>
  <div class="bjisa-card"><span class="bjisa-card-code">Track 03</span><h3>Intelligent Systems, IoT &amp; Edge AI</h3><p>Smart grids, intelligent transportation systems, smart cities, Edge AI, embedded acceleration, multi-agent systems, and ambient intelligence.</p></div>
  <div class="bjisa-card"><span class="bjisa-card-code">Track 04</span><h3>Robotics, Autonomy &amp; Control</h3><p>Autonomous navigation, SLAM, human-robot interaction, collaborative robotics, intelligent control, digital twins, and predictive maintenance.</p></div>
  <div class="bjisa-card"><span class="bjisa-card-code">Track 05</span><h3>Trustworthy &amp; Applied AI</h3><p>Explainable AI, fairness, adversarial defense, federated learning, and applied AI in healthcare, finance, cyber-physical systems, and automation.</p></div>
</div>
<p><a class="bjisa-card-link" href="/index.php/bjisa/aims-and-scope">Explore full Aims &amp; Scope &rarr;</a></p>
<h2 class="bjisa-section-heading">Article Types Accepted</h2>
<p class="bjisa-section-sub">Choose the section that best matches your contribution when submitting.</p>
<div class="bjisa-grid-4">
  <div class="bjisa-card"><span class="bjisa-card-code">ORA</span><h3>Original Research Articles</h3><p>Full-length theoretical or empirical contributions (4,000&ndash;8,000 words).</p></div>
  <div class="bjisa-card"><span class="bjisa-card-code">RSP</span><h3>Review &amp; Survey Papers</h3><p>Comprehensive evaluations of state-of-the-art developments and open challenges.</p></div>
  <div class="bjisa-card"><span class="bjisa-card-code">SCTL</span><h3>Short Communications / Technical Letters</h3><p>Concise reports sharing preliminary findings, novel datasets, or benchmarks.</p></div>
  <div class="bjisa-card"><span class="bjisa-card-code">CSASR</span><h3>Case Studies &amp; Applied System Reports</h3><p>In-depth implementations solving real-world industry or societal problems.</p></div>
</div>
<h2 class="bjisa-section-heading">Transparent Policies at a Glance</h2>
<div class="bjisa-grid-3">
  <div class="bjisa-card"><h3>Open Access &amp; Copyright</h3><p>Immediate Gold Open Access under CC BY 4.0. Authors retain full copyright.</p><a class="bjisa-card-link" href="/index.php/bjisa/open-access-policy">Read Open Access Policy &rarr;</a></div>
  <div class="bjisa-card"><h3>Ethics &amp; AI Disclosure</h3><p>Similarity under 15% (&le;3% single source). AI tools require an AI Declaration section.</p><a class="bjisa-card-link" href="/index.php/bjisa/ethics-policy">Read Ethics Policy &rarr;</a></div>
  <div class="bjisa-card"><h3>APC &amp; Fee Waivers</h3><p>$0 submission fee. $500 USD APC upon acceptance. Waivers available.</p><a class="bjisa-card-link" href="/index.php/bjisa/apc-policy">Read APC Policy &rarr;</a></div>
</div>
HTML;

        $footerHtml = <<<'HTML'
<div class="bjisa-footer-grid">
  <div class="bjisa-footer-brand">
    <img src="/plugins/themes/bjisa/images/varasiddhi-press-logo.png?v=3.1.0" alt="Varasiddhi Vinayaka Academic Press Seal" class="bjisa-footer-seal" width="78" height="78" loading="lazy" decoding="async" />
    <div>
      <h4>Balthy Journal of Intelligent Systems and Applications (BJISA)</h4>
      <p>Published by <strong>Varasiddhi Vinayaka Academic Press</strong><br>
      32-256, 1st floor, Tirupathi Main Road, Murukambattu, Chittoor,<br>
      Andhra Pradesh &ndash; 517127, India<br>
      ISSN: In process &bull; License: <a href="https://creativecommons.org/licenses/by/4.0/" target="_blank" rel="noopener">CC BY 4.0</a></p>
    </div>
  </div>
  <div>
    <h4>For Authors</h4>
    <ul>
      <li><a href="/index.php/bjisa/submission">Submit a Manuscript</a></li>
      <li><a href="/index.php/bjisa/about/submissions">Guide for Authors</a></li>
      <li><a href="/index.php/bjisa/aims-and-scope">Aims &amp; Scope</a></li>
      <li><a href="/index.php/bjisa/apc-policy">APC &amp; Fee Waivers</a></li>
      <li><a href="/index.php/bjisa/user/register">Register Account</a></li>
    </ul>
  </div>
  <div>
    <h4>Policies &amp; Info</h4>
    <ul>
      <li><a href="/index.php/bjisa/open-access-policy">Open Access &amp; Licensing</a></li>
      <li><a href="/index.php/bjisa/ethics-policy">Publication Ethics</a></li>
      <li><a href="/index.php/bjisa/about/editorialMasthead">Editorial Masthead</a></li>
      <li><a href="/index.php/bjisa/about/privacy">Privacy Statement</a></li>
      <li><a href="/index.php/bjisa/about/contact">Contact Us</a></li>
    </ul>
  </div>
</div>
<div class="bjisa-footer-bottom">
  <span>&copy; 2026 Varasiddhi Vinayaka Academic Press &mdash; BJISA</span>
  <span><em>&ldquo;To create wisdom and make scientific contents accessible to all.&rdquo;</em></span>
</div>
HTML;

        $checklistHtml = <<<'HTML'
<p>Before submitting your manuscript to BJISA, please ensure that:</p>
<ul>
  <li>The manuscript has not been previously published and is not under consideration elsewhere.</li>
  <li>The submission file is in Microsoft Word (.docx) or LaTeX (.tex with PDF) format.</li>
  <li>All figures are high-resolution (minimum 300 DPI).</li>
  <li>References strictly follow the Vancouver Reference Style.</li>
  <li>All authors approve the final manuscript and agree to the APC policy upon acceptance ($0 submission; $500 USD upon acceptance).</li>
</ul>
HTML;

        // Apply journal settings
        $context->setData('urlPath', 'bjisa');
        $context->setData('enabled', true);
        $context->setData('name', 'Balthy Journal of Intelligent Systems and Applications', $locale);
        $context->setData('acronym', 'BJISA', $locale);
        $context->setData('abbreviation', 'Balthy J. Intell. Syst. Appl.', $locale);
        $context->setData('description', '<p>A peer-reviewed, Gold Open Access journal published by Varasiddhi Vinayaka Academic Press. ISSN: In process</p>', $locale);
        $context->setData('about', $aboutHtml, $locale);
        $context->setData('additionalHomeContent', $homeHtml, $locale);
        $context->setData('authorGuidelines', $authorGuidelinesHtml, $locale);
        $context->setData('openAccessPolicy', $openAccessHtml, $locale);
        $context->setData('submissionChecklist', $checklistHtml, $locale);
        $context->setData('pageFooter', $footerHtml, $locale);
        $context->setData('publisherInstitution', 'Varasiddhi Vinayaka Academic Press');
        $context->setData('contactName', 'Varasiddhi Vinayaka Academic Press');
        $context->setData('contactAffiliation', 'Varasiddhi Vinayaka Academic Press, Chittoor, Andhra Pradesh, India', $locale);
        $context->setData('contactEmail', $adminEmail);
        $context->setData('mailingAddress', "Varasiddhi Vinayaka Academic Press\n32-256, 1st floor, Tirupathi Main Road,\nMurukambattu, Chittoor\nAndhra Pradesh - 517127, India");
        $context->setData('country', 'IN');
        $context->setData('licenseUrl', 'https://creativecommons.org/licenses/by/4.0/');
        $context->setData('copyrightHolderType', 'author');
        $context->setData('publicationFee', 500);
        $context->setData('currency', 'USD');
        $context->setData('keywords', 'request');
        $context->setData('citations', 0);
        $context->setData('defaultReviewMode', 2);
        $context->setData('enableAnnouncements', true);
        $context->setData('disableUserReg', false);
        $context->setData('displayJournalDescription', false);
        $context->setData('themePluginPath', 'bjisa');
        $context->setData('beginSubmissionHelp', '<p>Thank you for submitting to the Balthy Journal of Intelligent Systems and Applications (BJISA). Upload your files, identify co-authors, and provide title and abstract details.</p>', $locale);
        $context->setData('emailSignature', '<br><br>&mdash;<br><p>This is an automated message from <a href="/index.php/bjisa">Balthy Journal of Intelligent Systems and Applications</a>.</p>', $locale);
        $contextDao->updateObject($context);

        // Site settings (direct upsert to avoid SiteDAO decimal locale bug)
        foreach ([
            ['title', 'en', 'Balthy Journal of Intelligent Systems and Applications'],
            ['contactName', 'en', 'Varasiddhi Vinayaka Academic Press'],
            ['contactEmail', 'en', $adminEmail],
            ['about', 'en', '<p><strong>Balthy Journal of Intelligent Systems and Applications (BJISA)</strong> &mdash; published by Varasiddhi Vinayaka Academic Press.</p>'],
            ['pageFooter', 'en', $footerHtml],
            ['minPasswordLength', '', '6'],
        ] as [$k, $loc, $val]) {
            DB::table('site_settings')->updateOrInsert(
                ['setting_name' => $k, 'locale' => $loc],
                ['setting_value' => $val]
            );
        }

        // Register and enable BJISA child theme + staticPages plugin
        DB::table('versions')->updateOrInsert(
            ['product_type' => 'plugins.themes', 'product' => 'bjisa'],
            ['major' => 3, 'minor' => 0, 'revision' => 0, 'build' => 0, 'date_installed' => date('Y-m-d H:i:s'), 'current' => 1, 'product_class_name' => 'BjisaThemePlugin', 'lazy_load' => 1, 'sitewide' => 0]
        );
        DB::table('plugin_settings')->updateOrInsert(
            ['plugin_name' => 'bjisathemeplugin', 'context_id' => $contextId, 'setting_name' => 'enabled'],
            ['setting_value' => '1', 'setting_type' => 'bool']
        );
        DB::table('plugin_settings')->updateOrInsert(
            ['plugin_name' => 'staticpagesplugin', 'context_id' => $contextId, 'setting_name' => 'enabled'],
            ['setting_value' => '1', 'setting_type' => 'bool']
        );

        // Sections (4 article types)
        $existingSections = Repo::section()->getCollector()->filterByContextIds([$contextId])->getMany();
        if ($first = $existingSections->first()) {
            Repo::section()->edit($first, [
                'title' => [$locale => 'Original Research Articles'],
                'abbrev' => [$locale => 'ORA'],
                'policy' => [$locale => 'Full-length theoretical or empirical contributions (4,000–8,000 words).'],
                'sequence' => 0,
            ]);
        }
        foreach ([
            ['RSP', 'Review & Survey Papers', 'Comprehensive state-of-the-art evaluations.', 1],
            ['SCTL', 'Short Communications / Technical Letters', 'Concise preliminary findings, datasets, or benchmarks.', 2],
            ['CSASR', 'Case Studies & Applied System Reports', 'Real-world industry or societal implementations.', 3],
        ] as [$abbr, $title, $policy, $seq]) {
            $sec = Repo::section()->newDataObject([
                'contextId' => $contextId,
                'title' => [$locale => $title],
                'abbrev' => [$locale => $abbr],
                'policy' => [$locale => $policy],
                'sequence' => $seq,
                'editorRestricted' => false,
                'metaIndexed' => true,
                'metaReviewed' => true,
                'abstractsNotRequired' => false,
                'hideTitle' => false,
                'hideAuthor' => false,
            ]);
            Repo::section()->add($sec);
        }

        // Static policy pages
        $spDao = new StaticPagesDAO();
        DAORegistry::registerDAO('StaticPagesDAO', $spDao);
        foreach ([
            ['aims-and-scope', 'Aims & Scope', $aimsScopeHtml],
            ['open-access-policy', 'Open Access & Licensing Policy', $openAccessHtml],
            ['ethics-policy', 'Publication Ethics & Malpractice Policy', $ethicsHtml],
            ['apc-policy', 'APC & Publishing Model', $apcHtml],
        ] as [$path, $title, $content]) {
            $existing = $spDao->getByPath($contextId, $path);
            if ($existing) {
                $existing->setTitle($title, $locale);
                $existing->setContent($content, $locale);
                $spDao->updateObject($existing);
            } else {
                $sp = $spDao->newDataObject();
                $sp->setContextId($contextId);
                $sp->setPath($path);
                $sp->setTitle($title, $locale);
                $sp->setContent($content, $locale);
                $spDao->insertObject($sp);
            }
        }

        // Clean primary nav bar: Current | Archives | Aims & Scope | Submissions | Announcements | About v
        $menuId = DB::table('navigation_menus')->where('context_id', $contextId)->where('area_name', 'primary')->value('navigation_menu_id');
        if ($menuId) {
            $aboutId = DB::table('navigation_menu_item_assignments AS nmia')
                ->join('navigation_menu_items AS nmi', 'nmi.navigation_menu_item_id', '=', 'nmia.navigation_menu_item_id')
                ->where('nmia.navigation_menu_id', $menuId)
                ->whereNull('nmia.parent_id')
                ->where('nmi.type', NavigationMenuItem::NMI_TYPE_ABOUT)
                ->value('nmi.navigation_menu_item_id');

            $navItemDao = DAORegistry::getDAO('NavigationMenuItemDAO');
            $navAssignDao = DAORegistry::getDAO('NavigationMenuItemAssignmentDAO');

            $addLink = function (string $title, string $url, ?int $parentId, int $seq) use ($contextId, $locale, $menuId, $navItemDao, $navAssignDao) {
                $nmi = $navItemDao->newDataObject();
                $nmi->setContextId($contextId);
                $nmi->setType(NavigationMenuItem::NMI_TYPE_REMOTE_URL);
                $nmi->setTitle($title, $locale);
                $nmi->setRemoteUrl($url, $locale);
                $newId = $navItemDao->insertObject($nmi);

                $a = $navAssignDao->newDataObject();
                $a->setMenuId($menuId);
                $a->setMenuItemId($newId);
                $a->setParentId($parentId);
                $a->setSequence($seq);
                $navAssignDao->insertObject($a);
            };

            // Add Aims & Scope top-level
            $addLink('Aims & Scope', '/index.php/bjisa/aims-and-scope', null, 2);

            // Promote Submissions top-level
            $subId = DB::table('navigation_menu_item_assignments AS nmia')
                ->join('navigation_menu_items AS nmi', 'nmi.navigation_menu_item_id', '=', 'nmia.navigation_menu_item_id')
                ->where('nmia.navigation_menu_id', $menuId)
                ->where('nmi.type', NavigationMenuItem::NMI_TYPE_SUBMISSIONS)
                ->value('nmi.navigation_menu_item_id');
            if ($subId) {
                DB::table('navigation_menu_item_assignments')
                    ->where('navigation_menu_id', $menuId)
                    ->where('navigation_menu_item_id', $subId)
                    ->update(['parent_id' => null, 'seq' => 3]);
            }

            if ($aboutId) {
                $addLink('Open Access & Licensing', '/index.php/bjisa/open-access-policy', (int) $aboutId, 1);
                $addLink('Publication Ethics', '/index.php/bjisa/ethics-policy', (int) $aboutId, 2);
                $addLink('APC & Publishing Model', '/index.php/bjisa/apc-policy', (int) $aboutId, 3);
            }
        }

        echo "BJISA_RAILWAY_BOOTSTRAP_COMPLETE\n";
    }
}

$tool = new RailwayBootstrapBjisaTool($argv ?? []);
$tool->execute();
