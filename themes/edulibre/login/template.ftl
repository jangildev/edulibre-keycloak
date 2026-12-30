<#import "field.ftl" as field>

<#macro username>
  <#assign label>
    <#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if>
  </#assign>
  <@field.group name="username" label=label>
    <input
      class="v-field__input"
      id="kc-attempted-username"
      value="${auth.attemptedUsername}"
      readonly
    />
    <button
      id="reset-login"
      class="v-field__icon-btn kc-login-tooltip"
      type="button"
      aria-label="${msg('restartLoginTooltip')}"
      onclick="location.href='${url.loginRestartFlowUrl}'"
    >
      <i class="fa-sync-alt fas" aria-hidden="true"></i>
      <span class="kc-tooltip-text">${msg("restartLoginTooltip")}</span>
    </button>
  </@field.group>
</#macro>

<#macro registrationLayout bodyClass="" displayInfo=false displayMessage=true displayRequiredFields=false>
<!DOCTYPE html>
<html class="${properties.kcHtmlClass!}" lang="${lang!'en'}"<#if realm.internationalizationEnabled> dir="${(locale.rtl)?then('rtl','ltr')}"</#if>>

<head>
    <meta charset="utf-8">
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
    <meta name="color-scheme" content="light">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <#if properties.meta?has_content>
        <#list properties.meta?split(' ') as meta>
            <meta name="${meta?split('==')[0]}" content="${meta?split('==')[1]}"/>
        </#list>
    </#if>
    <title><#if title??>${title}<#else>${msg("loginTitle",(realm.displayName!''))}</#if></title>
    <link rel="icon" href="${url.resourcesPath}/img/favicon.svg" />
    <#if properties.stylesCommon?has_content>
        <#list properties.stylesCommon?split(' ') as style>
            <link href="${url.resourcesCommonPath}/${style}" rel="stylesheet" />
        </#list>
    </#if>
    <#if properties.styles?has_content>
        <#list properties.styles?split(' ') as style>
            <link href="${url.resourcesPath}/${style}" rel="stylesheet" />
        </#list>
    </#if>
    <script type="importmap">
        {
            "imports": {
                "rfc4648": "${url.resourcesCommonPath}/vendor/rfc4648/rfc4648.js"
            }
        }
    </script>
    <#if properties.scripts?has_content>
        <#list properties.scripts?split(' ') as script>
            <script src="${url.resourcesPath}/${script}" type="text/javascript"></script>
        </#list>
    </#if>
    <#if scripts??>
        <#list scripts as script>
            <script src="${script}" type="text/javascript"></script>
        </#list>
    </#if>
    <script type="module" src="${url.resourcesPath}/js/passwordVisibility.js"></script>
    <script type="module">
        <#outputformat "JavaScript">
        import { startSessionPolling } from ${(url.resourcesPath + "/js/authChecker.js")?c};

        startSessionPolling(
            ${url.ssoLoginInOtherTabsUrl?c}
        );
        </#outputformat>
    </script>
    <#if authenticationSession??>
        <script type="module">
             <#outputformat "JavaScript">
            import { checkAuthSession } from ${(url.resourcesPath + "/js/authChecker.js")?c};

            checkAuthSession(
                ${authenticationSession.authSessionIdHash?c}
            );
            </#outputformat>
        </script>
    </#if>
    <script type="module">
        document.addEventListener("click", (event) => {
            const link = event.target.closest("a[data-once-link]");

            if (!link) {
                return;
            }

            if (link.getAttribute("aria-disabled") === "true") {
                event.preventDefault();
                return;
            }

            const { disabledClass } = link.dataset;

            if (disabledClass) {
                link.classList.add(...disabledClass.trim().split(/\s+/));
            }

            link.setAttribute("role", "link");
            link.setAttribute("aria-disabled", "true");
        });
    </script>
</head>

<body id="keycloak-bg" class="v-application edulibre-body ${properties.kcBodyClass!} ${bodyClass!}" data-page-id="login-${pageId!''}">
<div class="edulibre-app">
    <main class="edulibre-main">
        <div class="edulibre-main__inner">
            <div id="kc-header" class="edulibre-brand-header">
                <a id="kc-header-wrapper" class="edulibre-brand" href="${url.loginUrl}">
                    <img
                        class="edulibre-brand__logo"
                        src="${url.resourcesPath}/img/logo.svg"
                        alt="${realm.displayName!'Edulibre'}"
                    />
                </a>
            </div>

            <section class="v-card edulibre-card" aria-labelledby="kc-page-title">
                <div class="edulibre-card__header">
                    <h1 class="edulibre-card__title" id="kc-page-title"><#nested "header"></h1>
                    <#if realm.internationalizationEnabled && locale.supported?size gt 1>
                        <div class="edulibre-locale">
                            <select
                                aria-label="${msg("languages")}"
                                id="login-select-toggle"
                                onchange="if (this.value) window.location.href=this.value"
                            >
                                <#list locale.supported?sort_by("label") as l>
                                    <option
                                        value="${l.url}"
                                        ${(l.languageTag == locale.currentLanguageTag)?then('selected','')}
                                    >
                                        ${l.label}
                                    </option>
                                </#list>
                            </select>
                        </div>
                    </#if>
                </div>

                <div class="edulibre-card__body">
                    <#if !(auth?has_content && auth.showUsername() && !auth.showResetCredentials())>
                        <#if displayRequiredFields>
                            <div class="edulibre-required-fields">
                                <span class="v-label__required">*</span> ${msg("requiredFields")}
                            </div>
                        </#if>
                    <#else>
                        <#if displayRequiredFields>
                            <div class="edulibre-required-fields">
                                <span class="v-label__required">*</span> ${msg("requiredFields")}
                            </div>
                        </#if>
                        <div class="edulibre-username-block">
                            <#nested "show-username">
                            <@username />
                        </div>
                    </#if>

                    <#if displayMessage && message?has_content && (message.type != 'warning' || !isAppInitiatedAction??)>
                        <#assign alertType = (message.type = 'error')?then('error', message.type)>
                        <div class="v-alert v-alert--${alertType}" role="alert">
                            <span class="v-alert__icon" aria-hidden="true">
                                <#if alertType = 'success'>
                                    <svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor">
                                        <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/>
                                    </svg>
                                <#else>
                                    <svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor">
                                        <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/>
                                    </svg>
                                </#if>
                            </span>
                            <span class="v-alert__content">${message.summary}</span>
                        </div>
                    </#if>

                    <#nested "form">

                    <#if auth?has_content && auth.showTryAnotherWayLink()>
                        <form id="kc-select-try-another-way-form" action="${url.loginAction}" method="post" novalidate="novalidate">
                            <input type="hidden" name="tryAnotherWay" value="on"/>
                            <a
                                id="try-another-way"
                                href="javascript:document.forms['kc-select-try-another-way-form'].requestSubmit()"
                                class="v-btn v-btn--secondary v-btn--block"
                            >
                                ${msg("doTryAnotherWay")}
                            </a>
                        </form>
                    </#if>

                    <#if switchOrganizationEnabled?? && switchOrganizationEnabled>
                        <form id="kc-switch-organization-form" action="${url.loginAction}" method="post" novalidate="novalidate">
                            <input type="hidden" name="switchOrganization" value="true"/>
                            <a
                                id="switch-organization"
                                href="javascript:document.forms['kc-switch-organization-form'].requestSubmit()"
                                class="v-btn v-btn--secondary v-btn--block"
                            >
                                ${msg("doSwitchOrganization")}
                            </a>
                        </form>
                    </#if>

                    <#if displayInfo>
                        <div id="kc-info" class="edulibre-info">
                            <div id="kc-info-wrapper" class="edulibre-info__wrapper">
                                <#nested "info">
                            </div>
                        </div>
                    </#if>
                </div>

                <div class="edulibre-card__social">
                    <#nested "socialProviders">
                </div>
            </section>
        </div>
    </main>
</div>
</body>
</html>
</#macro>
