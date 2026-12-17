# OAuth 2.0 and OpenID Connect

## OAuth 2.0

OAuth 2.0 is an authorization framework specified by the IETF in RFC 6749 and RFC 6750 (published in 2012). It provides a variety of standardized message flows based on JSON and HTTP that allow an application to obtain limited access (an access token) to a protected resource on behalf of a user.

Current best practice (OAuth 2.0 Security BCP / the upcoming OAuth 2.1):

* Use the **Authorization Code flow with PKCE** for all clients (web, SPA, mobile).
* Don't use the Implicit flow or the Resource Owner Password Credentials flow.
* Use the **Client Credentials flow** for machine-to-machine communication.
* Validate redirect URIs with exact string matching.

## What is OpenID Connect

OpenID Connect (OIDC) is an interoperable authentication protocol built on top of the OAuth 2.0 framework. It simplifies the way to verify the identity of users based on the authentication performed by an Authorization Server and to obtain user profile information in an interoperable and REST-like manner.

OpenID Connect enables application and website developers to launch sign-in flows and receive verifiable assertions about users across web-based, mobile, and JavaScript clients. The specification suite is extensible to support optional features such as encryption of identity data, discovery of OpenID Providers, and session logout.

**Terms:**

* **OpenID Provider (OP):** An entity that implements the OpenID Connect and OAuth 2.0 protocols. Sometimes referred to by the role it plays: security token service, identity provider (IdP) or authorization server.
* **Relying Party (RP):** An application or website that outsources its user authentication function to an IdP (the client).

### How OpenID Connect Works

1. The end user navigates to a website or web application (RP) via a browser.
2. The end user clicks sign-in and is redirected to the OpenID Provider (OP).
3. The OP authenticates the user (username/password, MFA, passkey...) and obtains consent.
4. The OP redirects back to the RP with an authorization code.
5. The RP exchanges the code for an **ID Token** (a JWT describing the authenticated user) and usually an **Access Token**.
6. The RP can send a request with the Access Token to the OP's **UserInfo endpoint**.
7. The UserInfo endpoint returns claims about the end user.

### OIDC vs. Other Protocols

OpenID Connect has many architectural similarities to OpenID 2.0, and the protocols solve a very similar set of problems. However, OpenID 2.0 used XML and a custom message signature scheme that in practice was difficult for developers to get right. OAuth 2.0, the substrate for OpenID Connect, outsources the necessary encryption to the Web's built-in TLS (HTTPS) infrastructure, which is universally implemented on both client and server platforms. OpenID Connect uses the JSON Web Token (JWT) and JSON Object Signing and Encryption (JOSE) specifications when signatures are required. This makes OpenID Connect dramatically easier to implement and results in much better interoperability.

The Security Assertion Markup Language (SAML) is an XML-based federation technology used in some enterprise and academic use cases. OpenID Connect can satisfy these same use cases but with a simpler, JSON/REST based protocol. OpenID Connect was designed to also support native apps and mobile applications, whereas SAML was designed only for web-based applications. SAML and OpenID Connect will likely coexist for quite some time.

The FIDO Alliance works on non-password authentication technologies (FIDO2/WebAuthn, passkeys) that can be used by OpenID Providers.

## .NET Libraries

| Library | Notes |
| --- | --- |
| [Duende IdentityServer](https://duendesoftware.com/products/identityserver) | Successor of IdentityServer4. Commercial license (free community edition for small companies). |
| [OpenIddict](https://github.com/openiddict/openiddict-core) | Open source OpenID Connect server/client for ASP.NET Core. |
| [Duende.IdentityModel](https://github.com/DuendeSoftware/foss) | Client libraries for OAuth 2.0 / OIDC endpoints (successor of the archived `IdentityModel` packages). |
| `Microsoft.AspNetCore.Authentication.OpenIdConnect` | Built-in OIDC client middleware for ASP.NET Core. |

> IdentityServer4 is archived and no longer maintained; don't use it in new projects.

## Open Redirect Vulnerability (CVE-2024-39694)

It is possible for an attacker to craft malicious URLs that certain functions in Duende IdentityServer will incorrectly treat as local and trusted. If such a URL is returned as a redirect, some browsers will follow it to a third-party, untrusted site.

By itself, this vulnerability does not allow an attacker to obtain user credentials, authorization codes, access tokens, refresh tokens, or identity tokens. An attacker could however exploit it as part of a phishing attack designed to steal user credentials.

* Update Duende.IdentityServer to a patched version.
* Duende.IdentityServer 5.1 and earlier, and all versions of IdentityServer4, are no longer supported and will not receive updates.
* If upgrading is not possible, use `IUrlHelper.IsLocalUrl` (ASP.NET Core 5.0 or later) to validate return URLs in the user interface code of the IdentityServer host.

## References

* https://openid.net/developers/how-connect-works/
* https://oauth.net/2/
* https://datatracker.ietf.org/doc/html/rfc6749
* https://nvd.nist.gov/vuln/detail/CVE-2024-39694
* https://github.com/openiddict/openiddict-core
* https://github.com/DuendeSoftware/foss
