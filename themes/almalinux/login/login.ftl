<#--
    Based on keycloak.v2's login.ftl from Keycloak 26.8.3. Compare against the
    upstream file when upgrading Keycloak:
    themes/src/main/resources/theme/keycloak.v2/login/login.ftl

    Adds an OTP field for FreeIPA users with two-factor authentication: on
    submit, `concatenatePassword()` appends the OTP to the password, which is
    the form FreeIPA expects, and the OTP field itself is not sent.

    The OTP field is hidden unless JavaScript is enabled.  Without JavaScript a
    <noscript> notice asks the user to append the OTP to the password.
-->
<#import "template.ftl" as layout>
<#import "field.ftl" as field>
<#import "buttons.ftl" as buttons>
<#import "social-providers.ftl" as identityProviders>
<#import "passkeys.ftl" as passkeys>
<@layout.registrationLayout displayMessage=!messagesPerField.existsError('username','password') displayInfo=realm.password && realm.registrationAllowed && !registrationDisabled??; section>
<!-- template: login.ftl -->

    <#if section = "header">
        ${msg("loginAccountTitle")}
    <#elseif section = "form">
        <div id="kc-form">
          <div id="kc-form-wrapper">
            <#if realm.password>
                <form id="kc-form-login" class="${properties.kcFormClass!}" onsubmit="concatenatePassword(); login.disabled = true; return true;" action="${url.loginAction}" method="post" novalidate="novalidate">
                    <#if !usernameHidden??>
                        <#assign label>
                            <#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if>
                        </#assign>
                        <@field.input name="username" label=label error=messagesPerField.getFirstError('username','password')
                            autofocus=true autocomplete="${(enableWebAuthnConditionalUI?has_content)?then('username webauthn', 'username')}" value=login.username!'' />
                        <@field.password name="password" label=msg("password") error="" forgotPassword=realm.resetPasswordAllowed autofocus=usernameHidden?? autocomplete="current-password">
                            <#if realm.rememberMe && !usernameHidden??>
                                <@field.checkbox name="rememberMe" label=msg("rememberMe") value=login.rememberMe?? />
                            </#if>
                        </@field.password>
                    <#else>
                        <@field.password name="password" label=msg("password") forgotPassword=realm.resetPasswordAllowed autofocus=usernameHidden?? autocomplete="current-password">
                            <#if realm.rememberMe && !usernameHidden??>
                                <@field.checkbox name="rememberMe" label=msg("rememberMe") value=login.rememberMe?? />
                            </#if>
                        </@field.password>
                    </#if>

                    <#-- shown by the script below -->
                    <div id="otp-form-group" style="display: none;">
                        <@field.input name="otp" label=msg("loginAccountOtp") autocomplete="one-time-code" />
                    </div>

                    <#-- only displayed to users with JavaScript disabled -->
                    <noscript>
                        <div class="alert alert-warning" role="alert">
                          <span>JavaScript is disabled. Please append the OTP to your password in the password field.</span>
                        </div>
                    </noscript>

                    <input type="hidden" id="id-hidden-input" name="credentialId" <#if auth.selectedCredential?has_content>value="${auth.selectedCredential}"</#if>/>
                    <@buttons.loginButton />
                </form>
            </#if>
            </div>
        </div>
        <@passkeys.conditionalUIData />

        <script>
            // Only runs with JavaScript enabled: show the OTP field
            document.getElementById('otp-form-group').style.display = 'block';

            function concatenatePassword() {
                var passwordField = document.getElementById('password');
                var otpField = document.getElementById('otp');

                // Proceed only if both fields have values
                if (passwordField && otpField && passwordField.value && otpField.value) {
                    passwordField.value = passwordField.value + otpField.value;

                    // Disable the OTP field right before submission so it isn't sent as a separate parameter
                    otpField.disabled = true;
                }
            }
        </script>
    <#elseif section = "socialProviders" >
        <#if realm.password && social.providers?? && social.providers?has_content>
            <@identityProviders.show social=social/>
        </#if>
    <#elseif section = "info" >
        <#if realm.password && realm.registrationAllowed && !registrationDisabled??>
            <div id="kc-registration-container">
                <div id="kc-registration">
                    <span>${msg("noAccount")} <a href="${url.registrationUrl}">${msg("doRegister")}</a></span>
                </div>
            </div>
        </#if>
    </#if>

</@layout.registrationLayout>
