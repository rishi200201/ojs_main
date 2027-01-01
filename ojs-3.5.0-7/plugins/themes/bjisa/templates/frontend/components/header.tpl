{**
 * plugins/themes/bjisa/templates/frontend/components/header.tpl
 * Clean 2-row Flexbox header with official BJISA logo & aligned user/primary nav.
 *}
<!DOCTYPE html>
<html lang="{$currentLocale|replace:"_":"-"}" xml:lang="{$currentLocale|replace:"_":"-"}">
{if !$pageTitleTranslated}{capture assign="pageTitleTranslated"}{translate key=$pageTitle}{/capture}{/if}
{include file="frontend/components/headerHead.tpl"}
<body class="pkp_page_{$requestedPage|escape|default:"index"} pkp_op_{$requestedOp|escape|default:"index"} bjisa_branded" dir="{$currentLocaleLangDir|escape|default:"ltr"}">

	<div class="pkp_structure_page">

		<header class="bjisa_header" id="headerNavigationContainer" role="banner">
			{include file="frontend/components/skipLinks.tpl"}

			{* Top Row: Brand Logo + User Account Actions *}
			<div class="bjisa_header_top">
				<div class="bjisa_container bjisa_header_top_inner">
					{capture assign="homeUrl"}
						{url page="index" router=PKP\core\PKPApplication::ROUTE_PAGE}
					{/capture}
					<a href="{$homeUrl}" class="bjisa_logo_link" aria-label="Balthy Journal of Intelligent Systems and Applications">
						<img src="{$baseUrl}/plugins/themes/bjisa/images/bjisa-official-logo.png?v=3.1.0" alt="BJISA Official Emblem" class="bjisa_logo_mark" width="58" height="58" decoding="async" fetchpriority="high" />
						<span class="bjisa_brand_text">
							<span class="bjisa_brand_title">Balthy Journal of Intelligent Systems and Applications</span>
							<span class="bjisa_brand_sub">BJISA &middot; Varasiddhi Academic Press &middot; Gold Open Access</span>
						</span>
					</a>

					<div class="bjisa_header_actions">
						{load_menu name="user" id="navigationUser" ulClass="bjisa_user_nav"}
						<button class="pkp_site_nav_toggle bjisa_mobile_toggle" type="button" aria-label="Toggle navigation menu" aria-expanded="false" aria-controls="bjisaPrimaryBar">
							<span>Menu</span>
						</button>
					</div>
				</div>
			</div>

			{* Bottom Row: Primary Navigation + Search *}
			<nav class="bjisa_nav_bar" id="bjisaPrimaryBar" aria-label="{translate|escape key="common.navigation.site"}">
				<div class="bjisa_container bjisa_nav_bar_inner">
					{load_menu name="primary" id="navigationPrimary" ulClass="bjisa_primary_nav"}

					{if $currentContext && $requestedPage !== 'search'}
						<a href="{url page="search"}" class="bjisa_search_link">
							<span class="fa fa-search" aria-hidden="true"></span>
							<span>{translate key="common.search"}</span>
						</a>
					{/if}
				</div>
			</nav>
		</header>

		{if $isFullWidth}
			{assign var=hasSidebar value=0}
		{/if}
		<div class="pkp_structure_content bjisa_main_shell{if $hasSidebar} has_sidebar{/if}">
			<div class="pkp_structure_main bjisa_main_card" role="main">
				<a id="pkp_content_main"></a>
