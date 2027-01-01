{**
 * plugins/themes/bjisa/templates/frontend/components/headerHead.tpl
 * Custom BJISA <head> with official favicon, theme color, SEO, and Open Graph metadata.
 *}
{assign var="bjisaFullTitle" value=$pageTitleTranslated|strip_tags|trim}
{if $requestedPage|escape|default:"index" != 'index' && $currentContext && $currentContext->getLocalizedName()}
	{assign var="bjisaFullTitle" value="$bjisaFullTitle | BJISA — Varasiddhi Vinayaka Academic Press"}
{/if}
{assign var="bjisaDesc" value="Balthy Journal of Intelligent Systems and Applications (BJISA) — peer-reviewed, Gold Open Access journal published by Varasiddhi Vinayaka Academic Press advancing AI, intelligent systems, and real-world applications."}
{assign var="bjisaOgImage" value="$baseUrl/plugins/themes/bjisa/images/bjisa-official-logo.png"}
<head>
	<meta charset="{$defaultCharset|escape}">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="theme-color" content="#ffffff">
	<meta name="description" content="{$bjisaDesc|escape}">
	<link rel="icon" type="image/png" href="{$bjisaOgImage|escape}?v=3.1.0">
	<link rel="apple-touch-icon" href="{$bjisaOgImage|escape}?v=3.1.0">

	{* Open Graph & Social Sharing Cards *}
	<meta property="og:type" content="website">
	<meta property="og:site_name" content="Balthy Journal of Intelligent Systems and Applications (BJISA)">
	<meta property="og:title" content="{$bjisaFullTitle|escape}">
	<meta property="og:description" content="{$bjisaDesc|escape}">
	<meta property="og:image" content="{$bjisaOgImage|escape}?v=3.1.0">
	<meta name="twitter:card" content="summary">
	<meta name="twitter:title" content="{$bjisaFullTitle|escape}">
	<meta name="twitter:description" content="{$bjisaDesc|escape}">
	<meta name="twitter:image" content="{$bjisaOgImage|escape}?v=3.1.0">

	<title>{$bjisaFullTitle|escape}</title>

	{load_header context="frontend"}
	{load_stylesheet context="frontend"}
</head>
