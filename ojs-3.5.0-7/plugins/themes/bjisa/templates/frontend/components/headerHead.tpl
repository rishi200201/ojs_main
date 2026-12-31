{**
 * plugins/themes/bjisa/templates/frontend/components/headerHead.tpl
 * Custom BJISA <head> using the official logo from the BJISA document.
 *}
<head>
	<meta charset="{$defaultCharset|escape}">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="theme-color" content="#ffffff">
	<link rel="icon" type="image/png" href="{$baseUrl}/plugins/themes/bjisa/images/bjisa-official-logo.png?v=2.2.0">
	<link rel="apple-touch-icon" href="{$baseUrl}/plugins/themes/bjisa/images/bjisa-official-logo.png?v=2.2.0">
	<title>
		{$pageTitleTranslated|strip_tags}
		{if $requestedPage|escape|default:"index" != 'index' && $currentContext && $currentContext->getLocalizedName()}
			| BJISA &mdash; Varasiddhi Academic Press
		{/if}
	</title>

	{load_header context="frontend"}
	{load_stylesheet context="frontend"}
</head>
