<#macro group name label error="" required=false>

<div class="v-input ed-field<#if error?has_content> v-input--error</#if>">
  <div class="v-field">
    <#nested>
    <label for="${name}" class="v-label">
      <span>${label}</span>
      <#if required>
        <span class="v-label__required" aria-hidden="true">&#42;</span>
      </#if>
    </label>
  </div>

  <div id="input-error-client-${name}"></div>
  <div id="input-error-container-${name}">
    <#if error?has_content>
      <div class="v-messages v-messages--error" id="input-error-${name}" aria-live="polite">
        <span class="v-messages__message">${error}</span>
      </div>
    </#if>
  </div>
</div>

</#macro>

<#macro errorIcon error="">
  <#if error?has_content>
    <span class="v-field__error-icon" aria-hidden="true">
      <svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor">
        <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/>
      </svg>
    </span>
  </#if>
</#macro>

<#macro input name label value="" required=false autocomplete="off" fieldName=name error=messagesPerField.get(fieldName) autofocus=false>
  <@group name=name label=label error=error required=required>
    <input
      class="v-field__input"
      id="${name}"
      name="${name}"
      value="${value}"
      type="text"
      autocomplete="${autocomplete}"
      <#if autocomplete == "one-time-code">inputmode="numeric"</#if>
      <#if autofocus>autofocus</#if>
      aria-invalid="<#if error?has_content>true<#else>false</#if>"
    />
    <@errorIcon error=error/>
  </@group>
</#macro>

<#macro password name label value="" required=false forgotPassword=false fieldName=name error=messagesPerField.get(fieldName) autocomplete="off" autofocus=false>
<div class="v-input ed-field<#if error?has_content> v-input--error</#if>">
  <div class="v-field">
    <input
      class="v-field__input"
      id="${name}"
      name="${name}"
      value="${value}"
      type="password"
      autocomplete="${autocomplete}"
      <#if autofocus>autofocus</#if>
      aria-invalid="<#if error?has_content>true<#else>false</#if>"
    />
    <@errorIcon error=error/>
    <button
      class="v-field__icon-btn"
      type="button"
      aria-label="${msg('showPassword')}"
      aria-controls="${name}"
      data-password-toggle
      data-icon-show="${properties.kcFormPasswordVisibilityIconShow!'fa-eye fas'}"
      data-icon-hide="${properties.kcFormPasswordVisibilityIconHide!'fa-eye-slash fas'}"
      data-label-show="${msg('showPassword')}"
      data-label-hide="${msg('hidePassword')}"
      id="${name}-show-password"
    >
      <i class="${properties.kcFormPasswordVisibilityIconShow!'fa-eye fas'}" aria-hidden="true"></i>
    </button>
    <label for="${name}" class="v-label">
      <span>${label}</span>
      <#if required>
        <span class="v-label__required" aria-hidden="true">&#42;</span>
      </#if>
    </label>
  </div>

  <div id="input-error-client-${name}"></div>
  <div id="input-error-container-${name}">
    <#if error?has_content>
      <div class="v-messages v-messages--error" id="input-error-${name}" aria-live="polite">
        <span class="v-messages__message">${error}</span>
      </div>
    </#if>
  </div>

  <div class="v-messages ed-field__options" aria-live="polite">
    <#nested>
    <#if forgotPassword>
      <span class="v-messages__message">
        <a href="${url.loginResetCredentialsUrl}">${msg("doForgotPassword")}</a>
      </span>
    </#if>
  </div>
</div>
</#macro>

<#macro clipboard name label ariaLabel=label value="" readonly=true>
<div class="ed-clipboard" id="kc-${name}-clipboard">
  <div class="v-input ed-field">
    <div class="v-field">
      <button
        class="v-field__icon-btn"
        type="button"
        aria-label="${msg("code-clipboard-label")}"
        aria-expanded="false"
        aria-controls="kc-${name}-content"
        data-icon-expanded-class="${properties.kcAngleDownIconClass!'fa-angle-down fas'}"
        data-icon-collapsed-class="${properties.kcAngleRightIconClass!'fa-angle-right fas'}"
        data-expanded-class="${properties.kcExpandedClass!'kc-code-expanded'}"
        data-class-expanded="${properties.kcExpandedClass!'kc-code-expanded'}"
        id="kc-${name}-toggle"
      >
        <i id="kc-${name}-toggle-icon" class="${properties.kcAngleRightIconClass!'fa-angle-right fas'}" aria-hidden="true"></i>
      </button>
      <input
        class="v-field__input"
        id="${name}"
        name="${name}"
        value="${value}"
        type="text"
        <#if readonly>readonly</#if>
        aria-label="${ariaLabel}"
      />
      <button
        class="v-field__icon-btn"
        type="button"
        aria-label="${msg("code-copy-label")}"
        data-icon-success="${properties.kcCheckIconClass!'fa-check fas'}"
        data-icon-failure="${properties.kcInputErrorIconClass!'fa-exclamation-circle fas'}"
        data-success-label="${msg("code-copy-success")}"
        data-failure-label="${msg("code-copy-failure")}"
        id="kc-${name}-copy-button"
      >
        <i id="kc-${name}-copy-icon" class="${properties.kcCopyIconClass!'fa-copy fas'}" aria-hidden="true"></i>
      </button>
      <#if label?has_content>
        <label for="${name}" class="v-label">${label}</label>
      </#if>
    </div>
  </div>
  <div class="ed-clipboard__content" id="kc-${name}-content" hidden>
    <pre><code aria-label="${ariaLabel}">${value}</code></pre>
  </div>
</div>
</#macro>

<#macro checkbox name label value=false required=false>
  <div class="v-checkbox">
    <label for="${name}" class="v-checkbox__control">
      <input
        class="v-checkbox__input"
        type="checkbox"
        id="${name}"
        name="${name}"
        <#if value>checked</#if>
      />
      <span class="v-checkbox__box" aria-hidden="true">
        <svg viewBox="0 0 24 24" width="16" height="16" fill="currentColor">
          <path d="M9 16.17 4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/>
        </svg>
      </span>
      <span class="v-checkbox__label">
        ${label}
        <#if required>
          <span class="v-label__required" aria-hidden="true">&#42;</span>
        </#if>
      </span>
    </label>
  </div>
</#macro>
