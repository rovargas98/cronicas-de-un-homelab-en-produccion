# Authelia — Configuración, MFA, ForwardAuth y OIDC (v4.39.28)

> Fuente oficial: authelia/authelia@v4.39.28 (SHA: 8da42b2348b0)


<!-- source: configuration/identity-providers/_index.md -->

# Identity Providers

---

<!-- source: configuration/identity-providers/introduction.md -->

# Identity Providers

## OpenID Connect 1.0

The only identity provider implementation supported at this time is [OpenID Connect 1.0](openid-connect/provider.md).

---

<!-- source: configuration/identity-providers/openid-connect/_index.md -->

# OpenID Connect 1.0

---

<!-- source: configuration/identity-providers/openid-connect/clients.md -->

# OpenID Connect 1.0 Clients

This section covers specifics regarding configuring the providers registered clients for [OpenID Connect 1.0]. For the
provider specific configuration and information not related to clients see the [OpenID Connect 1.0 Provider](provider.md)
documentation.

More information about OpenID Connect 1.0 can be found in the [roadmap](../../../roadmap/active/openid-connect.md) and
in the [integration](../../../integration/openid-connect/introduction.md) documentation.

## Variables

Some of the values within this page can automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

## Configuration

{{< config-alert-example >}}

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    clients:
      - client_id: 'unique-client-identifier'
        client_name: 'My Application'
        client_secret: '$pbkdf2-sha512$310000$c8p78n7pUMln0jzvd4aK4Q$JNRBzwAo0ek5qKn50cFzzvE9RXV88h1wJn5KGiHrD0YKtZaR/nCb2CJPOsKaPK0hjf.9yHxzQGZziziccp6Yng'  # The digest of 'insecure_secret'.
        sector_identifier_uri: 'https://{{< sitevar name="domain" nojs="example.com" >}}/sector.json'
        public: false
        redirect_uris:
          - 'https://oidc.{{< sitevar name="domain" nojs="example.com" >}}:8080/oauth2/callback'
        request_uris:
          - 'https://oidc.{{< sitevar name="domain" nojs="example.com" >}}:8080/oidc/request-object.jwk'
        audience:
          - 'https://app.{{< sitevar name="domain" nojs="example.com" >}}'
        scopes:
          - 'openid'
          - 'groups'
          - 'email'
          - 'profile'
        grant_types:
          - 'refresh_token'
          - 'authorization_code'
        response_types:
          - 'code'
        response_modes:
          - 'form_post'
          - 'query'
          - 'fragment'
        authorization_policy: 'two_factor'
        lifespan: ''
        claims_policy: ''
        requested_audience_mode: 'explicit'
        consent_mode: 'explicit'
        pre_configured_consent_duration: '1 week'
        require_pushed_authorization_requests: false
        require_pkce: false
        pkce_challenge_method: 'S256'
        authorization_signed_response_key_id: ''
        authorization_signed_response_alg: 'RS256'
        authorization_encrypted_response_key_id: ''
        authorization_encrypted_response_alg: 'none'
        authorization_encrypted_response_enc: 'A128CBC-HS256'
        id_token_signed_response_key_id: ''
        id_token_signed_response_alg: 'RS256'
        id_token_encrypted_response_key_id: ''
        id_token_encrypted_response_alg: 'none'
        id_token_encrypted_response_enc: 'A128CBC-HS256'
        access_token_signed_response_key_id: ''
        access_token_signed_response_alg: 'none'
        access_token_encrypted_response_key_id: ''
        access_token_encrypted_response_alg: 'none'
        access_token_encrypted_response_enc: 'A128CBC-HS256'
        userinfo_signed_response_key_id: ''
        userinfo_signed_response_alg: 'none'
        userinfo_encrypted_response_key_id: ''
        userinfo_encrypted_response_alg: 'none'
        userinfo_encrypted_response_enc: 'A128CBC-HS256'
        introspection_signed_response_key_id: ''
        introspection_signed_response_alg: 'none'
        introspection_encrypted_response_key_id: ''
        introspection_encrypted_response_alg: 'none'
        introspection_encrypted_response_enc: 'A128CBC-HS256'
        request_object_signing_alg: 'RS256'
        request_object_encryption_alg: ''
        request_object_encryption_enc: ''
        token_endpoint_auth_method: 'client_secret_basic'
        token_endpoint_auth_signing_alg: 'RS256'
        revocation_endpoint_auth_method: 'client_secret_basic'
        revocation_endpoint_auth_signing_alg: 'RS256'
        introspection_endpoint_auth_method: 'client_secret_basic'
        introspection_endpoint_auth_signing_alg: 'RS256'
        pushed_authorization_request_endpoint_auth_method: 'client_secret_basic'
        pushed_authorization_request_endpoint_auth_signing_alg: 'RS256'
        jwks_uri: ''
        jwks:
          - key_id: 'example'
            algorithm: 'RS256'
            use: 'sig'
            key: |
              -----BEGIN RSA PUBLIC KEY-----
              ...
              -----END RSA PUBLIC KEY-----
            certificate_chain: |
              -----BEGIN CERTIFICATE-----
              ...
              -----END CERTIFICATE-----
              -----BEGIN CERTIFICATE-----
              ...
              -----END CERTIFICATE-----
```

## Options

### client_id

{{< confkey type="string" required="yes" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
We generally recommend using a semi-long random alphanumeric string for this value. See below for
specific limitations.
{{< /callout >}}

The Client ID for this client. It must exactly match the Client ID configured in the application consuming this client.

Valid Client ID's have the following characteristics:

- Less than or equal to 100 characters.
- Only contains [RFC3986 Unreserved Characters](https://datatracker.ietf.org/doc/html/rfc3986#section-2.3).
- Completely unique from other configured clients.

### client_name

{{< confkey type="string" default="*same as id*" required="no" >}}

A friendly name for this client shown in the UI. This defaults to the same as the ID.

### client_secret

{{< confkey type="string" required="situational" >}}

The shared secret between Authelia and the application consuming this client. This secret must match the secret
configured in the application.

This secret must be generated by the administrator and can be done by following the
[How Do I Generate a Client Identifier or Client Secret](../../../integration/openid-connect/frequently-asked-questions.md#how-do-i-generate-a-client-identifier-or-client-secret) FAQ.

This must be provided when the client is a confidential client type provided with the exception if you've configured a
[token_endpoint_auth_method](#token_endpoint_auth_method) that uses a credential type that isn't a secret (i.e. a key), and
must be blank when using the public client type. To set the client type to public see the [public](#public)
configuration option.

### sector_identifier_uri

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Because adjusting this option will inevitably change the `sub` claim of all tokens generated for
the specified client, changing this should cause the relying party to detect all future authorizations as completely new
users.
{{< /callout >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
This **must** either not be configured at all i.e. commented or completely absent from the
configuration, or it must be an absolute HTTPS URL which contains a valid sector identifier JSON document. Configuration
of this option with the `https://` scheme per the requirements will cause Authelia to validate this JSON document.
{{< /callout >}}

A valid `sector_identifier_uri` will:

1. Have the scheme `https://`.
2. Be the absolute URI of a JSON document which:
   1. Is a JSON array of strings (URIs).
   2. Has every URI registered with this clients [redirect_uris](#redirect_uris) when compared using an exact string
      match as defined in [OAuth 2.0 Security Best Current Practice Section 2.1].
   3. May or may not have additional [redirect_uris](#redirect_uris) from other clients.

[OAuth 2.0 Security Best Current Practice Section 2.1]: https://datatracker.ietf.org/doc/html/draft-ietf-oauth-security-topics#section-2.1

Authelia utilizes UUID version 4 subject identifiers. By default the public [Subject Identifier Type] is utilized for
all clients. This means the subject identifiers will be the same for all clients. This configuration option enables
[Pairwise Identifier Algorithm] for this client, and configures the sector identifier utilized for both the storage and
the lookup of the subject identifier.

1. All clients who do not have this configured will generate the same subject identifier for a particular user
   regardless of which client obtains the ID token.
2. All clients which have the same sector identifier will:
   1. Have the same subject identifier for a particular user when compared to clients with the same sector identifier.
   2. Have a completely different subject identifier for a particular user when compared to:
      1. Any client with the public subject identifier type.
      2. Any client with a differing `sector_identifier_uri`.

In specific but limited scenarios this option is beneficial for privacy reasons. In particular this is useful when the
party utilizing the _Authelia_ [OpenID Connect 1.0] Authorization Server is foreign and not controlled by the user. It would
prevent the third party utilizing the subject identifier with another third party in order to track the user.

Keep in mind depending on the other claims they may still be able to perform this tracking and it is not a silver
bullet. There are very few benefits when utilizing this in a homelab or business where no third party is utilizing
the server.

### public

{{< confkey type="boolean" default="false" required="no" >}}

This enables the public client type for this client. This is for clients that are not capable of maintaining
confidentiality of credentials, you can read more about client types in [RFC6749 Section 2.1]. This is particularly
useful for SPA's and CLI tools. This option requires setting the [client secret](#client_secret) to a blank string.

### redirect_uris

{{< confkey type="list(string)" required="yes" >}}

A list of valid callback URIs this client will redirect to. All other callbacks will be considered unsafe. The URIs are
case-sensitive and they differ from application to application - the community has provided
[a list of URL´s for common applications](../../../integration/openid-connect/introduction.md).

Some restrictions that have been placed on clients and
their redirect URIs are as follows:

1. If a client attempts to authorize with Authelia and its redirect URI is not listed in the client configuration the
   attempt to authorize will fail and an error will be generated.
2. The redirect URIs are case-sensitive.
3. The URI must include a scheme and that scheme must be one of `http` or `https`.

### request_uris

{{< confkey type="list(string)" required="no" >}}

A list of URIs which can be used for the OpenID Connect 1.0 Request Object to pass Authorize Request parameters via a
JSON Web Token remote URI using the `request_uri` parameter.

These URIs must have the `https` scheme.

### audience

{{< confkey type="list(string)" required="no" >}}

A whitelist of audiences this client is allowed to request and be granted.

The audience can be requested by the client specifically or can be implicitly granted. This behavior can be tuned using
the [requested_audience_mode](#requested_audience_mode).

This value should not generally affect the minted ID Tokens as the audience specifically applies to Access Tokens, and
ID Tokens are always meant to be minted with the client identifier being the audience. You can tune this behavior using
the [claims policy](#claims_policy).

### scopes

{{< confkey type="list(string)" default="openid,groups,profile,email" required="no" >}}

A list of scopes to allow this client to consume. See
[scope definitions](../../../integration/openid-connect/openid-connect-1.0-claims.md#scope-definitions) for more information. The
documentation for the application you are trying to configure [OpenID Connect 1.0] for will likely have a list of scopes
or claims required which can be matched with the above guide.

The scope values should generally be one of those documented in the
[scope definitions](../../../integration/openid-connect/openid-connect-1.0-claims.md#scope-definitions) with the exception of when a client requires a specific scope we do not define. Users should
expect to see a warning in the logs if they configure a scope not in our definitions with the exception of a client
where the configured [grant_types](#grant_types) includes the `client_credentials` grant in which case arbitrary scopes are
expected,

### grant_types

{{< confkey type="list(string)" default="authorization_code" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
It is recommended that this isn't configured at this time unless you know what you're doing.
{{< /callout >}}

The list of grant types this client is permitted to use in order to obtain access to the token endpoint to obtain the
granted tokens.

See the [Grant Types](../../../integration/openid-connect/introduction.md#grant-types) section of the
[OpenID Connect 1.0 Integration Guide](../../../integration/openid-connect/introduction.md#grant-types) for more information.

### response_types

{{< confkey type="list(string)" default="code" required="no" >}}

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
It is recommended that only the `code` response type (i.e. the default) is used. The other response
types are not as secure as this response type.
{{< /callout >}}

A list of response types this client supports. If a response type not in this list is requested by a client then an
error will be returned to the client. The response type indicates the types of values that are returned to the client.

See the [Response Types](../../../integration/openid-connect/introduction.md#response-types) section of the
[OpenID Connect 1.0 Integration Guide](../../../integration/openid-connect/introduction.md#response-types) for more information.

### response_modes

{{< confkey type="list(string)" default="form_post,query" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
It is recommended that this isn't configured at this time unless you know what you're doing.
{{< /callout >}}

A list of response modes this client supports. If a response mode not in this list is requested by a client then an
error will be returned to the client. The response mode controls how the response type is returned to the client.

See the [Response Modes](../../../integration/openid-connect/introduction.md#response-modes) section of the
[OpenID Connect 1.0 Integration Guide](../../../integration/openid-connect/introduction.md#response-modes) for more
information.

The default values are based on the [response_types](#response_types) values. When the [response_types](#response_types)
values include the `code` type then the `query` response mode will be included. When any other type is included the
`fragment` response mode will be included. It's important to note at this time we do not support the `none` response
type, but when it is supported it will include the `query` response mode.

### authorization_policy

{{< confkey type="string" default="two_factor" required="no" >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This option is aimed at providing authorization customization for this particular client. This option should not be
confused with the [Access Control Rules](../../security/access-control.md#rules) section and this option is distinctly
and intentionally different. The reasons for the differences are clearly explained in the
[OpenID Connect 1.0 FAQ](../../../integration/openid-connect/frequently-asked-questions.md#why-doesnt-the-access-control-configuration-work-with-openid-connect-10)
and [ADR1](../../../reference/architecture-decision-log/1.md). This policy specifically applies solely to Authorization Requests and
should not be used as a crutch for applications which do not implement the most basic
level of access control on their end.
{{< /callout >}}

The authorization policy for this client: either `one_factor`, `two_factor`, or one of the ones configured in the
provider [authorization_policies](./provider.md#authorization_policies) section.

The follow example shows a policy named `policy_name` which will `deny` access to users in the `services` group, with
a default policy of `two_factor` for everyone else. This policy is applied to the client with id
`client_with_policy_name`. You should refer to the [authorization_policies](./provider.md#authorization_policies)
section for more in depth information.

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    authorization_policies:
      policy_name:
        default_policy: 'two_factor'
        rules:
          - policy: 'deny'
            subject: 'group:services'
    clients:
      - client_id: 'client_with_policy_name'
        authorization_policy: 'policy_name'
```

### lifespan

{{< confkey type="string" default="" required="no" >}}

The name of the custom lifespan that this client uses. A custom lifespan is named and configured globally via the
[custom](provider.md#custom) section within [lifespans](provider.md#lifespans).

### claims_policy

{{< confkey type="string" default="" required="no" >}}

The name of the claims policy that this client uses. A claims policy is named and configured globally via the
[claims_policies](provider.md#claims_policies) for the OpenID Connect 1.0 Provider.

### requested_audience_mode

{{< confkey type="string" default="explicit" required="no" >}}

Controls the effective audience the client has requested. The following table describes the possible values and their
behavior. This value does not affect the issued ID Tokens as they are always issued with the client identifier being
the audience.

|  Value   |                                                           Description                                                           |
| :------: | :-----------------------------------------------------------------------------------------------------------------------------: |
| explicit |            Requires the client explicitly requests an audiences for an audience to be included in the issued tokens             |
| implicit | Assumes if the client is requesting all audiences it is permitted to request if the audience and resource parameters are absent |

### consent_mode

{{< confkey type="string" default="auto" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
The `implicit` consent mode is not technically part of the specification. It theoretically could be
misused in certain conditions specifically with the public client type or when the client credentials (i.e. client
secret) has been exposed to an attacker. For these reasons this mode is discouraged.
{{< /callout >}}

Configures the fallback consent mode. If explicit consent or a condition that requires explicit consent is present this
setting has no effect. The following table describes the different modes:

|     Value      |                                                                  Description                                                                   |
| :------------: | :--------------------------------------------------------------------------------------------------------------------------------------------: |
|      auto      | Automatically determined (default). Uses `explicit` unless [pre_configured_consent_duration] is specified in which case uses `pre-configured`. |
|    explicit    |                                   Requires the user provide unique explicit consent for every authorization.                                   |
|    implicit    |    Automatically assumes consent for every authorization, never asking the user if they wish to give consent. See the specific notes below.    |
| pre-configured |                            Allows the end-user to remember their consent for the [pre_configured_consent_duration].                            |

[pre_configured_consent_duration]: #pre_configured_consent_duration

See the [Frequently Asked Questions](../../../integration/openid-connect/frequently-asked-questions.md#why-does-authelia-ask-for-consent-when-ive-asked-for-my-consent-to-be-remembered-or-used-the-implicit-consent-policy)
for more information on specific behavior around why consent may be required despite this configuration option.

### pre_configured_consent_duration

{{< confkey type="string,integer" syntax="duration" default="1 week" required="no" >}}

Specifying this in the configuration without a consent [consent_mode] enables the `pre-configured` mode. If this is
specified as well as the [consent_mode] then it only has an effect if the [consent_mode] is `pre-configured` or `auto`.

The period of time dictates how long a users choice to remember the pre-configured consent lasts.

Pre-configured consents are only valid if the subject, client id are exactly the same and the requested scopes/audience
match exactly with the granted scopes/audience.

[consent_mode]: #consent_mode

### require_pushed_authorization_requests

{{< confkey type="boolean" default="false" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option as it requires a special but highly secure
authorization flow.
{{< /callout >}}

This configuration option enforces the use of a [Pushed Authorization Requests] flow for this registered client.
To enforce it for all clients see the global [pushed_authorizations enforce](provider.md#enforce) provider configuration
option.

### require_pkce

{{< confkey type="boolean" default="false" required="no" >}}

This configuration option enforces the use of [PKCE] for this registered client. To enforce it for all clients see the
global [enforce_pkce](provider.md#enforce_pkce) provider configuration option.

### pkce_challenge_method

{{< confkey type="string" default="" required="no" >}}

This setting enforces the use of the specified [PKCE] challenge method for this individual client. This setting also
effectively enables the [require_pkce](#require_pkce) option for this client.

Valid values are an empty string, `plain`, or `S256`. It should be noted that `S256` is strongly recommended if the
relying party supports it.

### authorization_signed_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as it implements the
[JARM](https://openid.net/specs/oauth-v2-jarm.html) specification where the whole authorization response becomes a
signed JWT and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value automatically configures the [authorization_signed_response_alg](#authorization_signed_response_alg)
value with the algorithm of the specified key.
{{< /callout >}}

The key id of the [JSON Web Key] used to sign
[Authorization Responses](https://openid.net/specs/oauth-v2-jarm.html#name-response-encoding) for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `kid` to this value.

### authorization_signed_response_alg

{{< confkey type="string" default="RS256" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as it implements the
[JARM](https://openid.net/specs/oauth-v2-jarm.html) specification where the whole authorization response becomes a
signed JWT and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[authorization_signed_response_key_id](#authorization_signed_response_key_id) is defined.
{{< /callout >}}

The algorithm of the [JSON Web Key] used to sign
[Authorization Responses](https://openid.net/specs/oauth-v2-jarm.html#name-response-encoding) for this client.
To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `alg` to this value.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `sig`.

The deprecated `EdDSA` identifier is accepted as an alternative to `Ed25519` for compatibility with clients
implementing [RFC8037], and a [JSON Web Key] configured with either identifier satisfies a request for the other,
however `Ed25519` is recommended.

### authorization_encrypted_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as it implements the
[JARM](https://openid.net/specs/oauth-v2-jarm.html) specification where the whole authorization response becomes a
signed JWT and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[authorization_encrypted_response_alg](#authorization_encrypted_response_alg) is defined.
{{< /callout >}}

The key id of the [JSON Web Key] used to encrypt
[Authorization Responses](https://openid.net/specs/oauth-v2-jarm.html#name-response-encoding) for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `kid` to this value.

### authorization_encrypted_response_alg

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as it implements the
[JARM](https://openid.net/specs/oauth-v2-jarm.html) specification where the whole authorization response becomes a
signed JWT and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[authorization_encrypted_response_key_id](#authorization_encrypted_response_key_id) is defined.
{{< /callout >}}

The key algorithm of the [JSON Web Key] used to encrypt
[Authorization Responses](https://openid.net/specs/oauth-v2-jarm.html#name-response-encoding) for this client.

To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `alg` to this value.
2. The [authorization_signed_response_alg](#authorization_signed_response_alg) or
   [authorization_response_key_id](#authorization_signed_response_key_id) option must be configured.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `enc`.

### authorization_encrypted_response_enc

{{< confkey type="string" default="A128CBC-HS256" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as it implements the
[JARM](https://openid.net/specs/oauth-v2-jarm.html) specification where the whole authorization response becomes a
signed JWT and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

The content encryption algorithm used to encrypt the authorization responses.

See the encryption algorithms section of the
[integration guide](../../../integration/openid-connect/introduction.md#encryption-algorithms) for more information
including the algorithm column for supported values.

### id_token_signed_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value automatically configures the [id_token_signed_response_alg](#id_token_signed_response_alg)
value with the algorithm of the specified key.
{{< /callout >}}

The key id of the [JSON Web Key] used to sign ID Tokens for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `kid` to this value.

### id_token_signed_response_alg

{{< confkey type="string" default="RS256" required="no" >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[id_token_signed_response_key_id](#id_token_signed_response_key_id) is defined.
{{< /callout >}}

The algorithm of the [JSON Web Key] used to sign ID Tokens for this client.
To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `alg` to this value.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `sig`.

The deprecated `EdDSA` identifier is accepted as an alternative to `Ed25519` for compatibility with clients
implementing [RFC8037], and a [JSON Web Key] configured with either identifier satisfies a request for the other,
however `Ed25519` is recommended.

### id_token_encrypted_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option as the ID Token will be a nested within an
encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[id_token_encrypted_response_alg](#id_token_encrypted_response_alg) is defined.
{{< /callout >}}

The key id of the [JSON Web Key] used to encrypt ID Tokens for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `kid` to this value.

### id_token_encrypted_response_alg

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option as the ID Token will be a nested within an
encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[id_token_encrypted_response_key_id](#id_token_encrypted_response_key_id) is defined.
{{< /callout >}}

The key algorithm of the [JSON Web Key] used to encrypt ID Tokens for this client.

To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `alg` to this value.
2. The [id_token_signed_response_alg](#id_token_signed_response_alg) or
   [id_token_response_key_id](#id_token_signed_response_key_id) option must be configured.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `enc`.

### id_token_encrypted_response_enc

{{< confkey type="string" default="A128CBC-HS256" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option as the ID Token will be a nested within an
encrypted JWT.
{{< /callout >}}

The content encryption algorithm used to encrypt the authorization responses.

See the encryption algorithms section of the
[integration guide](../../../integration/openid-connect/introduction.md#encryption-algorithms) for more information
including the algorithm column for supported values.

### access_token_signed_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Using any value other than `none` for this option enables encoding Access Tokens as JWT's per
[RFC9068](https://datatracker.ietf.org/doc/html/rfc9068). It is critical to note that these Access Tokens should not be
treated as an ID Token and the semantics of validating these token types differ. The JWT Profile Access Token is
intended for resource servers to perform stateless validation of the Access Tokens and they should not be used to prove
identity. We therefore only recommend implementing these tokens in heavier use cases where the cost of validating the
Access Tokens against a database is too costly.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value automatically configures the [access_token_signed_response_alg](#access_token_signed_response_alg)
value with the algorithm of the specified key.
{{< /callout >}}

The key id of the [JSON Web Key] used to sign Access Tokens for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `kid` to this value.

### access_token_signed_response_alg

{{< confkey type="string" default="none" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Using any value other than `none` for this option enables encoding Access Tokens as JWT's per
[RFC9068](https://datatracker.ietf.org/doc/html/rfc9068). It is critical to note that these Access Tokens should not be
treated as an ID Token and the semantics of validating these token types differ. The JWT Profile Access Token is
intended for resource servers to perform stateless validation of the Access Tokens and they should not be used to prove
identity. We therefore only recommend implementing these tokens in heavier use cases where the cost of validating the
Access Tokens against a database is too costly.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[access_token_signed_response_key_id](#access_token_signed_response_key_id) is defined.
{{< /callout >}}

The algorithm of the [JSON Web Key] used to sign Access Tokens for this client.
To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `alg` to this value.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `sig`.

The deprecated `EdDSA` identifier is accepted as an alternative to `Ed25519` for compatibility with clients
implementing [RFC8037], and a [JSON Web Key] configured with either identifier satisfies a request for the other,
however `Ed25519` is recommended.

### access_token_encrypted_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Using any value other than `none` for this option enables encoding Access Tokens as JWT's per
[RFC9068](https://datatracker.ietf.org/doc/html/rfc9068). It is critical to note that these Access Tokens should not be
treated as an ID Token and the semantics of validating these token types differ. The JWT Profile Access Token is
intended for resource servers to perform stateless validation of the Access Tokens and they should not be used to prove
identity. We therefore only recommend implementing these tokens in heavier use cases where the cost of validating the
Access Tokens against a database is too costly.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[access_token_encrypted_response_alg](#access_token_encrypted_response_alg) is defined.
{{< /callout >}}

The key id of the [JSON Web Key] used to encrypt Access Tokens for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `kid` to this value.

### access_token_encrypted_response_alg

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Using any value other than `none` for this option enables encoding Access Tokens as JWT's per
[RFC9068](https://datatracker.ietf.org/doc/html/rfc9068). It is critical to note that these Access Tokens should not be
treated as an ID Token and the semantics of validating these token types differ. The JWT Profile Access Token is
intended for resource servers to perform stateless validation of the Access Tokens and they should not be used to prove
identity. We therefore only recommend implementing these tokens in heavier use cases where the cost of validating the
Access Tokens against a database is too costly.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[access_token_encrypted_response_key_id](#access_token_encrypted_response_key_id) is defined.
{{< /callout >}}

The key algorithm of the [JSON Web Key] used to encrypt Access Tokens for this client.

To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `alg` to this value.
2. The [access_token_signed_response_alg](#access_token_signed_response_alg) or
   [access_token_response_key_id](#access_token_signed_response_key_id) option must be configured.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `enc`.

### access_token_encrypted_response_enc

{{< confkey type="string" default="A128CBC-HS256" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Using any value other than `none` for this option enables encoding Access Tokens as JWT's per
[RFC9068](https://datatracker.ietf.org/doc/html/rfc9068). It is critical to note that these Access Tokens should not be
treated as an ID Token and the semantics of validating these token types differ. The JWT Profile Access Token is
intended for resource servers to perform stateless validation of the Access Tokens and they should not be used to prove
identity. We therefore only recommend implementing these tokens in heavier use cases where the cost of validating the
Access Tokens against a database is too costly.
{{< /callout >}}

The content encryption algorithm used to encrypt the authorization responses.

See the encryption algorithms section of the
[integration guide](../../../integration/openid-connect/introduction.md#encryption-algorithms) for more information
including the algorithm column for supported values.

### userinfo_signed_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as the whole User Information
response rather than being a JSON document becomes a signed JWT and the signed JWT is optionally nested within an
encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value automatically configures the [userinfo_signed_response_alg](#userinfo_signed_response_alg)
value with the algorithm of the specified key.
{{< /callout >}}

The key id of the [JSON Web Key] used to sign User Information responses for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `kid` to this value.

### userinfo_signed_response_alg

{{< confkey type="string" default="none" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as the whole User Information
response rather than being a JSON document becomes a signed JWT and the signed JWT is optionally nested within an
encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[userinfo_signed_response_key_id](#userinfo_signed_response_key_id) is defined.
{{< /callout >}}

The algorithm of the [JSON Web Key] used to sign User Information responses for this client.
To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `alg` to this value.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `sig`.

The deprecated `EdDSA` identifier is accepted as an alternative to `Ed25519` for compatibility with clients
implementing [RFC8037], and a [JSON Web Key] configured with either identifier satisfies a request for the other,
however `Ed25519` is recommended.

### userinfo_encrypted_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as the whole User Information
response rather than being a JSON document becomes a signed JWT and the signed JWT is optionally nested within an
encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[userinfo_encrypted_response_alg](#userinfo_encrypted_response_alg) is defined.
{{< /callout >}}

The key id of the [JSON Web Key] used to encrypt User Information responses for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `kid` to this value.

### userinfo_encrypted_response_alg

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as the whole User Information
response rather than being a JSON document becomes a signed JWT and the signed JWT is optionally nested within an
encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[userinfo_encrypted_response_key_id](#userinfo_encrypted_response_key_id) is defined.
{{< /callout >}}

The key algorithm of the [JSON Web Key] used to encrypt User Information responses for this client.

To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `alg` to this value.
2. The [userinfo_signed_response_alg](#userinfo_signed_response_alg) or
   [userinfo_response_key_id](#userinfo_signed_response_key_id) option must be configured.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `enc`.

### userinfo_encrypted_response_enc

{{< confkey type="string" default="A128CBC-HS256" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as the whole User Information
response rather than being a JSON document becomes a signed JWT and the signed JWT is optionally nested within an
encrypted JWT.
{{< /callout >}}

The content encryption algorithm used to encrypt the authorization responses.

See the encryption algorithms section of the
[integration guide](../../../integration/openid-connect/introduction.md#encryption-algorithms) for more information
including the algorithm column for supported values.

### introspection_signed_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as this enables encoding the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) as a JWT as per
[JWT Response for OAuth Token Introspection](https://www.ietf.org/archive/id/draft-ietf-oauth-jwt-introspection-response-12.html)
i.e. rather than being a JSON document the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) becomes a signed JWT in the
`application/token-introspection+jwt` format and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value automatically configures the [introspection_signed_response_alg](#introspection_signed_response_alg)
value with the algorithm of the specified key.
{{< /callout >}}

The key id of the [JSON Web Key] used to sign Introspection responses for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `kid` to this value.

### introspection_signed_response_alg

{{< confkey type="string" default="none" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as this enables encoding the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) as a JWT as per
[JWT Response for OAuth Token Introspection](https://www.ietf.org/archive/id/draft-ietf-oauth-jwt-introspection-response-12.html)
i.e. rather than being a JSON document the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) becomes a signed JWT in the
`application/token-introspection+jwt` format and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[introspection_signed_response_key_id](#introspection_signed_response_key_id) is defined.
{{< /callout >}}

The algorithm of the [JSON Web Key] used to sign Introspection responses for this client.
To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `sig` and a
   matching `alg` to this value.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `sig`.

The deprecated `EdDSA` identifier is accepted as an alternative to `Ed25519` for compatibility with clients
implementing [RFC8037], and a [JSON Web Key] configured with either identifier satisfies a request for the other,
however `Ed25519` is recommended.

### introspection_encrypted_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as this enables encoding the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) as a JWT as per
[JWT Response for OAuth Token Introspection](https://www.ietf.org/archive/id/draft-ietf-oauth-jwt-introspection-response-12.html)
i.e. rather than being a JSON document the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) becomes a signed JWT in the
`application/token-introspection+jwt` format and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[introspection_encrypted_response_alg](#introspection_encrypted_response_alg) is defined.
{{< /callout >}}

The key id of the [JSON Web Key] used to encrypt Introspection responses for this client.

To be considered valid:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `kid` to this value.

### introspection_encrypted_response_alg

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as this enables encoding the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) as a JWT as per
[JWT Response for OAuth Token Introspection](https://www.ietf.org/archive/id/draft-ietf-oauth-jwt-introspection-response-12.html)
i.e. rather than being a JSON document the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) becomes a signed JWT in the
`application/token-introspection+jwt` format and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[introspection_encrypted_response_key_id](#introspection_encrypted_response_key_id) is defined.
{{< /callout >}}

The key algorithm of the [JSON Web Key] used to encrypt Introspection responses for this client.

To be considered valid with exclusion of the value `none`:

1. The chosen value must have a [JSON Web Key] configured in the [jwks] section with the use value `enc` and a
   matching `alg` to this value.
2. The [introspection_signed_response_alg](#introspection_signed_response_alg) or
   [introspection_response_key_id](#introspection_signed_response_key_id) option must be configured.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information. The
supported values come from the algorithm column with a use of `enc`.

### introspection_encrypted_response_enc

{{< confkey type="string" default="A128CBC-HS256" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
A majority of clients will not support this option with any value other than `none` as this enables encoding the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) as a JWT as per
[JWT Response for OAuth Token Introspection](https://www.ietf.org/archive/id/draft-ietf-oauth-jwt-introspection-response-12.html)
i.e. rather than being a JSON document the
[Introspection Response](https://datatracker.ietf.org/doc/html/rfc7662#section-2.2) becomes a signed JWT in the
`application/token-introspection+jwt` format and the signed JWT is optionally nested within an encrypted JWT.
{{< /callout >}}

The content encryption algorithm used to encrypt the authorization responses.

See the encryption algorithms section of the
[integration guide](../../../integration/openid-connect/introduction.md#encryption-algorithms) for more information
including the algorithm column for supported values.

### request_object_signing_alg

{{< confkey type="string" default="RS256" required="no" >}}

The JWT signing algorithm accepted for request objects.

See the request object section of the
[integration guide](../../../integration/openid-connect/introduction.md#request-object) for more information including
the algorithm column for supported values.

### request_object_encryption_alg

{{< confkey type="string" required="no" >}}

The JWT content encryption algorithm accepted for request objects.

See the request object section of the
[integration guide](../../../integration/openid-connect/introduction.md#request-object) for more information including
the algorithm column for supported values.

### request_object_encryption_enc

{{< confkey type="string" required="no" >}}

The JWT encryption algorithm accepted for request objects.

See the request object section of the
[integration guide](../../../integration/openid-connect/introduction.md#request-object) for more information including
the algorithm column for supported values.

### token_endpoint_auth_method

{{< confkey type="string" default="client_secret_basic" required="no" >}}

The registered client authentication mechanism used by this client for the [Token Endpoint]. If no method is defined
the confidential client type will default to `client_secret_basic` as this is required by the specification. The public
client type defaults to `none` as this is required by the specification. Supported values are `client_secret_basic`,
`client_secret_post`, `client_secret_jwt`, `private_key_jwt`, and `none`.

See the [integration guide](../../../integration/openid-connect/introduction.md#client-authentication-method) for
more information.

### token_endpoint_auth_signing_alg

{{< confkey type="string" default="RS256" required="no" >}}

The JWT signing algorithm accepted when the [token_endpoint_auth_method](#token_endpoint_auth_method) is configured as
`client_secret_jwt` or `private_key_jwt`.

See the request object section of the [integration guide](../../../integration/openid-connect/introduction.md#request-object)
for more information including the algorithm column for supported values.

It's recommended that you specifically configure this when the following options are configured to specific values
otherwise we assume the default value:

|                   Configuration Option                    |        Value        | Default |
| :-------------------------------------------------------: | :-----------------: | :-----: |
| [token_endpoint_auth_method](#token_endpoint_auth_method) |  `private_key_jwt`  | `RS256` |
| [token_endpoint_auth_method](#token_endpoint_auth_method) | `client_secret_jwt` | `HS256` |

### revocation_endpoint_auth_method

{{< confkey type="string" default="client_secret_basic" required="no" >}}

The registered client authentication mechanism used by this client for the [Revocation Endpoint]. If no method is defined
the confidential client type will default to `client_secret_basic` as this is required by the specification. The public
client type defaults to `none` as this is required by the specification. Supported values are `client_secret_basic`,
`client_secret_post`, `client_secret_jwt`, `private_key_jwt`, and `none`.

See the [integration guide](../../../integration/openid-connect/introduction.md#client-authentication-method) for
more information.

### revocation_endpoint_auth_signing_alg

{{< confkey type="string" default="RS256" required="no" >}}

The JWT signing algorithm accepted when the [revocation_endpoint_auth_method](#revocation_endpoint_auth_method) is
configured as `client_secret_jwt` or `private_key_jwt`.

See the request object section of the [integration guide](../../../integration/openid-connect/introduction.md#request-object)
for more information including the algorithm column for supported values.

It's recommended that you specifically configure this when the following options are configured to specific values
otherwise we assume the default value:

|                        Configuration Option                         |        Value        | Default |
| :-----------------------------------------------------------------: | :-----------------: | :-----: |
| [revocation_endpoint_auth_method](#revocation_endpoint_auth_method) |  `private_key_jwt`  | `RS256` |
| [revocation_endpoint_auth_method](#revocation_endpoint_auth_method) | `client_secret_jwt` | `HS256` |

### introspection_endpoint_auth_method

{{< confkey type="string" default="client_secret_basic" required="no" >}}

The registered client authentication mechanism used by this client for the [Introspection Endpoint]. If no method is
defined the confidential client type will default to `client_secret_basic` as this is required by the specification. The
public client type defaults to `none` as this is required by the specification. Supported values are
`client_secret_basic`, `client_secret_post`, `client_secret_jwt`, `private_key_jwt`, and `none`.

See the [integration guide](../../../integration/openid-connect/introduction.md#client-authentication-method) for
more information.

### introspection_endpoint_auth_signing_alg

{{< confkey type="string" default="RS256" required="no" >}}

The JWT signing algorithm accepted when the [introspection_endpoint_auth_method](#introspection_endpoint_auth_method) is
configured as `client_secret_jwt` or `private_key_jwt`.

See the request object section of the [integration guide](../../../integration/openid-connect/introduction.md#request-object)
for more information including the algorithm column for supported values.

It's recommended that you specifically configure this when the following options are configured to specific values
otherwise we assume the default value:

|                           Configuration Option                            |        Value        | Default |
| :-----------------------------------------------------------------------: | :-----------------: | :-----: |
| [introspection_endpoint_auth_method](#introspection_endpoint_auth_method) |  `private_key_jwt`  | `RS256` |
| [introspection_endpoint_auth_method](#introspection_endpoint_auth_method) | `client_secret_jwt` | `HS256` |

### pushed_authorization_request_endpoint_auth_method

{{< confkey type="string" default="client_secret_basic" required="no" >}}

The registered client authentication mechanism used by this client for the [Pushed Authorization Request Endpoint]. If
no method is defined the confidential client type will default to `client_secret_basic` as this is required by the
specification. The public client type defaults to `none` as this is required by the specification. Supported values are
`client_secret_basic`, `client_secret_post`, `client_secret_jwt`, `private_key_jwt`, and `none`.

See the [integration guide](../../../integration/openid-connect/introduction.md#client-authentication-method) for
more information.

### pushed_authorization_request_endpoint_auth_signing_alg

{{< confkey type="string" default="RS256" required="no" >}}

The JWT signing algorithm accepted when the
[pushed_authorization_request_endpoint_auth_method](#pushed_authorization_request_endpoint_auth_method) is configured as
`client_secret_jwt` or `private_key_jwt`.

See the request object section of the [integration guide](../../../integration/openid-connect/introduction.md#request-object)
for more information including the algorithm column for supported values.

It's recommended that you specifically configure this when the following options are configured to specific values
otherwise we assume the default value:

|                                          Configuration Option                                           |        Value        | Default |
| :-----------------------------------------------------------------------------------------------------: | :-----------------: | :-----: |
| [pushed_authorization_request_endpoint_auth_method](#pushed_authorization_request_endpoint_auth_method) |  `private_key_jwt`  | `RS256` |
| [pushed_authorization_request_endpoint_auth_method](#pushed_authorization_request_endpoint_auth_method) | `client_secret_jwt` | `HS256` |

### allow_multiple_auth_methods

{{< confkey type="boolean" default="false" required="no" >}}

[RFC6749: Section 2.3](https://datatracker.ietf.org/doc/html/rfc6749#section-2.3) clearly indicates that clients have no
option but to use a single authentication method in any single request. Authelia by default enforces this behavior, this
is an escape hatch to turn this policy off for a particular client.

Per the text:

{{< callout context="danger" title="RFC6749: Section 2.3" icon="outline/alert-octagon" >}}
The client MUST NOT use more than one authentication method in each request.
{{< /callout >}}

### jwks_uri

{{< confkey type="string" required="situational" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
The URL given in this value MUST be resolvable by Authelia and MUST present a certificate signed by
a certificate trusted by your environment. It is beyond our intentions to support anything other than this.
{{< /callout >}}

The fully qualified, `https` scheme, and appropriately signed URI for the JWKs endpoint that implements
[RFC7517 Section 5](https://datatracker.ietf.org/doc/html/rfc7517#section-5).This is mutually exclusive with [jwks](#jwks), meaning they must not be configured at the same
time. It's recommended that you configure this option to account for key rotation instead of [jwks](#jwks).

This option or the [jwks](#jwks) option configures the trusted JSON Web Keys or JWKs for this registered client.
This section is situationally required. These are used to validate the [JWT] assertions from clients.

Required when the following options are configured:

- [request_object_signing_alg](#request_object_signing_alg)
- [token_endpoint_auth_signing_alg](#token_endpoint_auth_signing_alg)

Required when the following options are configured to specific values:

- [token_endpoint_auth_method](#token_endpoint_auth_method): `private_key_jwt`

The following is a contextual example (see below for information regarding each option):

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    clients:
      - client_id: 'example'
        jwks_uri: 'https://oidc.{{< sitevar name="domain" nojs="example.com" >}}:8080/oauth2/jwks.json'
        jwks:
          - key_id: 'example'
            algorithm: 'RS256'
            use: 'sig'
            key: |
              -----BEGIN RSA PUBLIC KEY-----
              ...
              -----END RSA PUBLIC KEY-----
            certificate_chain: |
              -----BEGIN CERTIFICATE-----
              ...
              -----END CERTIFICATE-----
              -----BEGIN CERTIFICATE-----
              ...
              -----END CERTIFICATE-----
```

### jwks

{{< confkey type="list(object)" required="situational" >}}

A list of manually configured JSON Web Keys. This is mutually exclusive with [jwks_uri](#jwks_uri), meaning they must
not be configured at the same time. It's recommended that you configure the [jwks_uri](#jwks_uri) option to account for
key rotation instead of this option.

This option or the [jwks_uri](#jwks_uri) option configures the trusted JSON Web Keys or JWKs for this registered client.
This section is situationally required. These are used to validate the [JWT] assertions from clients.

Required when the following options are configured:

- [request_object_signing_alg](#request_object_signing_alg)
- [token_endpoint_auth_signing_alg](#token_endpoint_auth_signing_alg)

Required when the following options are configured to specific values:

- [token_endpoint_auth_method](#token_endpoint_auth_method): `private_key_jwt`

#### key_id

{{< confkey type="string" required="yes" >}}

The Key ID used to match the request object's JWT header `kid` value against.

#### use

{{< confkey type="string" default="sig" required="no" >}}

The key usage. Defaults to `sig` which is the only available option at this time.

#### algorithm

{{< confkey type="string" default="RS256" required="situational" >}}

The algorithm for this key. This value typically optional as it can be automatically detected based on the type of key
in some situations. It is however strongly recommended this is set.

See the request object table in the [integration guide](../../../integration/openid-connect/introduction.md#request-object)
for more information. The `Algorithm` column lists supported values, the `Key` column references the required
[key](#key) type constraints that exist for the algorithm, and the `JWK Default Conditions` column briefly explains the
conditions under which it's the default algorithm.

#### key

{{< confkey type="string" required="yes" >}}

The public key portion of the JSON Web Key.

The public key the clients use to sign/encrypt the [OpenID Connect 1.0] asserted [JWT]'s. The key is generated by the
client application or the administrator of the client application.

The key _**MUST**_:

- Be a PEM block encoded in the DER base64 format ([RFC4648]).
- Be either:
  - An RSA public key:
    - Encoded in conformance to the [PKCS#8] or [PKCS#1] specifications.
    - Have a key size of at least 2048 bits.
  - An ECDSA public key:
    - Encoded in conformance to the [PKCS#8] or [SECG1] specifications.
    - Use one of the following elliptical curves:
      - P-256.
      - P-384.
      - P-512.

[PKCS#8]: https://datatracker.ietf.org/doc/html/rfc5208
[PKCS#1]: https://datatracker.ietf.org/doc/html/rfc8017
[SECG1]: https://datatracker.ietf.org/doc/html/rfc5915

If the [certificate_chain](#certificate_chain) is provided the private key must include matching public
key data for the first certificate in the chain.

#### certificate_chain

{{< confkey type="string" required="no" >}}

The certificate chain/bundle to be used with the [key](#key) DER base64 ([RFC4648])
encoded PEM format used to sign/encrypt the [OpenID Connect 1.0] [JWT]'s.

## Integration

To integrate Authelia's [OpenID Connect 1.0] implementation with a relying party please see the
[integration docs](../../../integration/openid-connect/introduction.md).

[token lifespan]: https://docs.apigee.com/api-platform/antipatterns/oauth-long-expiration
[OpenID Connect 1.0]: https://openid.net/connect/
[Token Endpoint]: https://openid.net/specs/openid-connect-core-1_0.html#TokenEndpoint
[JWT]: https://datatracker.ietf.org/doc/html/rfc7519
[RFC6234]: https://datatracker.ietf.org/doc/html/rfc6234
[RFC4648]: https://datatracker.ietf.org/doc/html/rfc4648
[RFC7468]: https://datatracker.ietf.org/doc/html/rfc7468
[RFC8037]: https://datatracker.ietf.org/doc/html/rfc8037
[RFC6749 Section 2.1]: https://datatracker.ietf.org/doc/html/rfc6749#section-2.1
[PKCE]: https://datatracker.ietf.org/doc/html/rfc7636
[Authorization Code Flow]: https://openid.net/specs/openid-connect-core-1_0.html#CodeFlowAuth
[Subject Identifier Type]: https://openid.net/specs/openid-connect-core-1_0.html#SubjectIDTypes
[Pairwise Identifier Algorithm]: https://openid.net/specs/openid-connect-core-1_0.html#PairwiseAlg
[Pushed Authorization Requests]: https://datatracker.ietf.org/doc/html/rfc9126
[jwks]: provider.md#jwks
[JSON Web Key]: provider.md#jwks

---

<!-- source: configuration/identity-providers/openid-connect/provider.md -->

# OpenID Connect 1.0 Provider

**Authelia** currently supports the [OpenID Connect 1.0] Provider role as an open
[**beta**](../../../roadmap/active/openid-connect-1.0-provider.md) feature. We currently do not support the [OpenID Connect 1.0] Relying
Party role. This means other applications that implement the [OpenID Connect 1.0] Relying Party role can use Authelia as
an [OpenID Connect 1.0] Provider similar to how you may use social media or development platforms for login.

The [OpenID Connect 1.0] Relying Party role is the role which allows an application to use GitHub, Google, or other
[OpenID Connect 1.0] Providers for authentication and authorization. We do not intend to support this functionality at
this moment in time.

This section covers the [OpenID Connect 1.0] Provider configuration. For information on configuring individual
registered clients see the [OpenID Connect 1.0 Clients](clients.md) documentation.

More information about the beta can be found in the [roadmap](../../../roadmap/active/openid-connect.md) and in the
[integration](../../../integration/openid-connect/introduction.md) documentation.

## OpenID Certified™

Authelia is [OpenID Certified™] to conform to the [OpenID Connect™ protocol].

{{< figure src="/images/oid-certification.jpg" class="center" sizes="40dvh" >}}

For more information please see the
[OpenID Connect 1.0 Integration Documentation](../../../integration/openid-connect/introduction.md#openid-certified).

## Variables

Some of the values within this page can automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

## Configuration

{{< config-alert-example >}}

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    hmac_secret: 'this_is_a_secret_abc123abc123abc'
    jwks:
      - key_id: 'example'
        algorithm: 'RS256'
        use: 'sig'
        key: |
          -----BEGIN PRIVATE KEY-----
          ...
          -----END PRIVATE KEY-----
        certificate_chain: |
          -----BEGIN CERTIFICATE-----
          ...
          -----END CERTIFICATE-----
          -----BEGIN CERTIFICATE-----
          ...
          -----END CERTIFICATE-----
    enable_client_debug_messages: false
    minimum_parameter_entropy: 8
    enforce_pkce: 'public_clients_only'
    enable_pkce_plain_challenge: false
    enable_jwt_access_token_stateless_introspection: false
    discovery_signed_response_alg: 'none'
    discovery_signed_response_key_id: ''
    require_pushed_authorization_requests: false
    authorization_policies:
      policy_name:
        default_policy: 'two_factor'
        rules:
          - policy: 'deny'
            subject: 'group:services'
            networks:
              - '192.168.1.0/24'
              - '192.168.2.51'
    lifespans:
      access_token: '1h'
      authorize_code: '1m'
      id_token: '1h'
      refresh_token: '90m'
    claims_policies:
      policy_name:
        id_token: []
        access_token: []
        id_token_audience_mode: 'specification'
        custom_claims:
          claim_name:
            name: 'claim_name'
            attribute: 'attribute_name'
    scopes:
      scope_name:
        claims: []
    cors:
      endpoints:
        - 'authorization'
        - 'token'
        - 'revocation'
        - 'introspection'
      allowed_origins:
        - 'https://{{< sitevar name="domain" nojs="example.com" >}}'
      allowed_origins_from_client_redirect_uris: false
```

## Options

### hmac_secret

{{< confkey type="string" required="yes" secret="yes" >}}

The HMAC secret used to sign the [JWT]'s. The provided string is hashed to a SHA256 ([RFC6234]) byte string for the
purpose of meeting the required format.

It's **strongly recommended** this is a
[Random Alphanumeric String](../../../reference/guides/generating-secure-values.md#generating-a-random-alphanumeric-string)
with 64 or more characters.

### jwks

{{< confkey type="list(object)" required="yes" >}}

The list of issuer JSON Web Keys. At least one of these must be an RSA Private key and be configured with the RS256
algorithm. Can also be used to configure many types of JSON Web Keys for the issuer such as the other RSA based JSON Web
Key formats and ECDSA JSON Web Key formats.

The default key for each algorithm is decided based on the order of this list. The first key for each algorithm is
considered the default if a client is not configured to use a specific key id. For example if a client has
[id_token_signed_response_alg](clients.md#id_token_signed_response_alg) `ES256` and
[id_token_signed_response_key_id](clients.md#id_token_signed_response_key_id) is not specified then the first `ES256`
key in this list is used.

The following is a contextual example (see below for information regarding each option):

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    jwks:
      - key_id: 'example'
        algorithm: 'RS256'
        use: 'sig'
        key: |
          -----BEGIN PRIVATE KEY-----
          ...
          -----END PRIVATE KEY-----
        certificate_chain: |
          -----BEGIN CERTIFICATE-----
          ...
          -----END CERTIFICATE-----
          -----BEGIN CERTIFICATE-----
          ...
          -----END CERTIFICATE-----
```

#### key_id

{{< confkey type="string" default="<thumbprint of public key>" required="no" >}}

Completely optional, and generally discouraged unless there is a collision between the automatically generated key id's.
If provided must be a unique string with 100 or fewer characters, with a recommendation to use a length less
than 15. In addition, it must meet the following rules:

- Match the regular expression `^[a-zA-Z0-9](([a-zA-Z0-9._~-]*)([a-zA-Z0-9]))?$` which should enforce the following rules:
  - Start with an alphanumeric character.
  - End with an alphanumeric character.
  - Only contain the [RFC3986 Unreserved Characters](https://datatracker.ietf.org/doc/html/rfc3986#section-2.3).

The default if this value is omitted is the first 7 characters of the public key SHA256 thumbprint encoded into
hexadecimal, followed by a hyphen, then followed by the lowercase algorithm value.

#### use

{{< confkey type="string" default="sig" required="no" >}}

The key usage. Defaults to `sig`. Available options are `sig` and `enc`.

#### algorithm

{{< confkey type="string" default="RS256" required="situational" >}}

The algorithm for this key. This value typically optional as it can be automatically detected based on the type of key
in some situations.

See the response object table in the [integration guide](../../../integration/openid-connect/introduction.md#response-object)
for more information. The `Algorithm` column lists supported values, the `Key` column references the required
[key](#key) type constraints that exist for the algorithm, and the `JWK Default Conditions` column briefly explains the
conditions under which it's the default algorithm.

The deprecated `EdDSA` identifier is accepted as an alternative to `Ed25519` for compatibility with clients
implementing [RFC8037], and a key configured with either identifier satisfies a request for the other, however
`Ed25519` is recommended.

At least one `RSA256` key must be provided.

#### key

{{< confkey type="string" required="yes" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
The methods described to generate this value often output both a Private Key and Public Key. This option only accepts
a Private Key. See the [certificate_chain](#certificate_chain) for Public Key configuration options; though this isn't
necessary in most situations.
{{< /callout >}}

The private key used to sign or encrypt the [OpenID Connect 1.0] issued [JWT]'s when using this JWK. The key must be
generated by the administrator and can be done by following the
[Generating an RSA Keypair](../../../reference/guides/generating-secure-values.md#generating-an-rsa-keypair) guide.

The key _**MUST**_:

- Be a PEM block encoded in the DER base64 format ([RFC4648]).
- Be either:
  - An RSA private key:
    - Encoded in conformance to the [PKCS#8] or [PKCS#1] specifications.
    - Have a key size of at least 2048 bits.
  - An ECDSA private key:
    - Encoded in conformance to the [PKCS#8] or [SECG1] specifications.
    - Use one of the following elliptical curves:
      - P-256.
      - P-384.
      - P-512.
- Include matching public key data if the [certificate_chain](#certificate_chain) is provided for the first certificate in the chain.

[PKCS#8]: https://datatracker.ietf.org/doc/html/rfc5208
[PKCS#1]: https://datatracker.ietf.org/doc/html/rfc8017
[SECG1]: https://datatracker.ietf.org/doc/html/rfc5915

It is recommended that you use a file to specify this particular option. In particular we recommend enabling the
`template` [file filter](../../methods/files.md#file-filters) and using the following example to assuming the path to
the file is `/config/secrets/oidc/jwks/rsa.2048.key`:

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    jwks:
      - key: {{ secret "/config/secrets/oidc/jwks/rsa.2048.key" | mindent 10 "|" | msquote }}
```

#### certificate_chain

{{< confkey type="string" required="no" >}}

{{< callout context="tip" title="Not Required" icon="outline/alert-triangle" >}}
This option is rarely required as most clients do not support validating these values in the JSON Web Key Set document.
{{< /callout >}}

The certificate chain/bundle to be used with the [key](#key) DER base64 ([RFC4648])
encoded PEM format used to sign/encrypt the [OpenID Connect 1.0] [JWT]'s. When configured it enables the [x5c] and [x5t]
JSON Web Key's in the JSON Web Key Set
[Discoverable Endpoint](../../../integration/openid-connect/introduction.md#discoverable-endpoints) as per [RFC7517].

[RFC7517]: https://datatracker.ietf.org/doc/html/rfc7517
[x5c]: https://datatracker.ietf.org/doc/html/rfc7517#section-4.7
[x5t]: https://datatracker.ietf.org/doc/html/rfc7517#section-4.8

The certificate chain _**MUST**_:

- Include matching public key data for the [key](#key).
- Include only certificates valid for the current date.
- Contain only generally valid certificates.
- Include only sequentially signed certificates i.e. the first certificate must be signed by the second certificate
  (if provided) and the second certificate must be signed by the third (if provided), and so on.

### enable_client_debug_messages

{{< confkey type="boolean" default="false" required="no" >}}

Allows additional debug messages to be sent to the clients.

### minimum_parameter_entropy

{{< confkey type="integer" default="8" required="no" >}}

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
Changing this value is generally discouraged, reducing it from the default can theoretically
make certain scenarios less secure. It is highly encouraged that if your OpenID Connect 1.0 Relying Party does not send
these parameters or sends parameters with a lower length than the default that they implement a change rather than
changing this value.
{{< /callout >}}

This controls the minimum length of the `nonce` and `state` parameters. Setting this value to `-1` completely disables
this validation.

### enforce_pkce

{{< confkey type="string" default="public_clients_only" required="no" >}}

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
Changing this value to `never` is generally discouraged, reducing it from the default can
theoretically make certain client-side applications (mobile applications, SPA) vulnerable to CSRF and authorization code
interception attacks.
{{< /callout >}}

[Proof Key for Code Exchange](https://datatracker.ietf.org/doc/html/rfc7636) enforcement policy: if specified, must be
either `never`, `public_clients_only` or `always`.

If set to `public_clients_only` (default), [PKCE] will be required for public clients using the
[Authorization Code Flow].

When set to `always`, [PKCE] will be required for all clients using the Authorization Code flow.

### enable_pkce_plain_challenge

{{< confkey type="boolean" default="false" required="no" >}}

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
Changing this value is generally discouraged. Applications should use the `S256`
[PKCE](https://datatracker.ietf.org/doc/html/rfc7636) challenge method instead.
{{< /callout >}}

Allows [PKCE] `plain` challenges when set to `true`.

### enable_jwt_access_token_stateless_introspection

{{< confkey type="boolean" default="false" required="no" >}}

Allows [JWT Access Tokens](https://oauth.net/2/jwt-access-tokens/) to be introspected using a stateless model where
the JWT claims have all of the required introspection information, and assumes that they have not been revoked. This is
strongly discouraged unless you have a very specific use case.

A client with an [access_token_signed_response_alg](clients.md#access_token_signed_response_alg) or
[access_token_signed_response_key_id](clients.md#access_token_signed_response_key_id) must be configured for this option to
be enabled.

### discovery_signed_response_alg

{{< confkey type="string" default="none" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Many clients do not support this option and it has a performance cost. It's therefore recommended
unless you have a specific need that you do not enable this option.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value is completely ignored if the
[discovery_signed_response_key_id](#discovery_signed_response_key_id) is defined.
{{< /callout >}}

The algorithm used to sign the [OAuth 2.0 Authorization Server Metadata] and [OpenID Connect Discovery 1.0] responses.
Per the specifications this Signed JSON Web Token is stored in the `signed_metadata` value using the compact encoding.

See the response object section of the
[integration guide](../../../integration/openid-connect/introduction.md#response-object) for more information including
the algorithm column for supported values.

With the exclusion of `none` which excludes the `signed_metadata` value, the algorithm chosen must have a key
configured in the [jwks](#jwks) section to be considered valid.

See the response object section of the [integration guide](../../../integration/openid-connect/introduction.md#response-object)
for more information including the algorithm column for supported values.

### discovery_signed_response_key_id

{{< confkey type="string" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Many clients do not support this option and it has a performance cost. It's therefore recommended
unless you have a specific need that you do not enable this option.
{{< /callout >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This value automatically configures the [discovery_signed_response_alg](#discovery_signed_response_alg)
value with the algorithm of the specified key.
{{< /callout >}}

The algorithm used to sign the [OAuth 2.0 Authorization Server Metadata] and [OpenID Connect Discovery 1.0] responses.
The value of this must one of those provided or calculated in the [jwks](#jwks). Per the specifications this Signed JSON
Web Token is stored in the `signed_metadata` value using the compact encoding.

### require_pushed_authorization_requests

{{< confkey type="boolean" default="false" required="no" >}}

When enabled all authorization requests must use the [Pushed Authorization Requests] flow.

### authorization_policies

{{< confkey type="dictionary(object)" required="no" >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This section is aimed at providing authorization customization for various
[OpenID Connect 1.0 Registered Clients](clients.md#authorization_policy). This section should not be confused with the
[Access Control Rules](../../security/access-control.md#rules) section, the way these policies are used and the options
available are distinctly and intentionally different to those of the
[Access Control Rules](../../security/access-control.md#rules) unless explicitly specified in this section. The reasons
for the differences are clearly explained in the
[OpenID Connect 1.0 FAQ](../../../integration/openid-connect/frequently-asked-questions.md#why-doesnt-the-access-control-configuration-work-with-openid-connect-10)
and [ADR1](../../../reference/architecture-decision-log/1.md). These policies specifically apply solely to Authorization Requests and
should not be used as a crutch for applications which do not implement the most basic
level of access control on their end.
{{< /callout >}}

The authorization policies section allows creating custom authorization policies which can be applied to clients. This
is useful if you wish to only allow specific users to access specific clients i.e. RBAC. It's generally recommended
however that users rely on the [OpenID Connect 1.0] relying party to provide RBAC controls based on the available
claims.

Each policy applies one of the effective policies which can be either `one_factor` or `two_factor` as per the standard
policies, or also the `deny` policy which is exclusively available via these configuration options.

Each rule within a policy is matched in order where the first fully matching rule is the applied policy. If the `deny`
rule is matched the user is not asked for consent and it is considered a rejected consent and returns an
[OpenID Connect 1.0] `access_denied` error.

The key for the policy itself is the name of the policy, which is used when configuring the client
[authorization_policy](clients.md#authorization_policy) option. In the example we name the policy `policy_name`.

The follow example shows a policy named `policy_name` which will `deny` access to users in the `services` group, with
a default policy of `two_factor` for everyone else. This policy is applied to the client with id
`client_with_policy_name`. You should refer to the below headings which describe each configuration key in more detail.

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    authorization_policies:
      policy_name:
        default_policy: 'two_factor'
        rules:
          - policy: 'deny'
            subject: 'group:services'
            networks:
              - '192.168.1.0/24'
              - '192.168.2.51'
    clients:
      - client_id: 'client_with_policy_name'
        authorization_policy: 'policy_name'
```

#### default_policy

{{< confkey type="string" default="two_factor" required="no" >}}

The default effective policy if none of the rules are able to determine the effective policy.

#### rules

{{< confkey type="list(object)" required="yes" >}}

The list of rules which this policy should consider when choosing the effective policy. This must be included for the
policy to be considered valid.

##### policy

{{< confkey type="string" default="two_factor" required="no" >}}

The policy which is applied if this rule matches. Valid values are `one_factor`, `two_factor`, and `deny`.

##### subject

{{< confkey type="list(list(string))" required="situational" >}}

_**Situational Note:** Either this option or the [networks](#networks) must be configured or this rule is considered
invalid._

The subjects criteria as per the [Access Control Configuration](../../security/access-control.md#subject).

##### networks

{{< confkey type="list(string)" syntax="network" required="situational" >}}
{{< callout context="danger" title="Security Note" icon="outline/rocket" >}}
The rules can only apply to the Authorization Code Flow when the resource owner is optionally providing
consent to the Authorization Request. While this is not a major issue for the [subject](#subject) criteria, the users
IP address may change and there is no technical way to enforce this check after consent has been granted and the tokens
have been issued. See [ADR1](../../../reference/architecture-decision-log/1.md) for more information.
{{< /callout >}}

_**Situational Note:** Either this option or the [subject](#subject) must be configured or this rule is considered
invalid._

The list of networks this rule applies to. Items in this list can also be named
[Network Definitions](../../definitions/network.md).

### lifespans

Token lifespans configuration. It's generally recommended keeping these values similar to the default values and to
utilize refresh tokens. For more information read this documentation about the [token lifespan].

#### access_token

{{< confkey type="string,integer" syntax="duration" default="1 hour" required="no" >}}

The default maximum lifetime of an access token.

#### refresh_token

{{< confkey type="string,integer" syntax="duration" default="1 hour 30 minutes" required="no" >}}

The default maximum lifetime of a refresh token. The refresh token can be used to obtain new refresh tokens as well as
access tokens or id tokens with an up-to-date expiration.

A good starting point is 50% more or 30 minutes more (which ever is less) time than the highest lifespan out of the
[access token](#access_token) lifespan and the [id token](#id_token) lifespan. For instance the default for all of these
is 60 minutes, so the default refresh token lifespan is 90 minutes.

#### id_token

{{< confkey type="string,integer" syntax="duration" default="1 hour" required="no" >}}

The default maximum lifetime of an ID token.

#### authorize_code

{{< confkey type="string,integer" syntax="duration" default="1 minute" required="no" >}}

The default maximum lifetime of an authorize code.

#### device_code

{{< confkey type="string,integer" syntax="duration" default="10 minutes" required="no" >}}

The default maximum lifetime of an device code.

#### custom

{{< confkey type="dictionary(object)" required="no" >}}

The custom lifespan configuration allows customizing the lifespans per-client. The custom lifespans must be utilized
with the client [lifespan](clients.md#lifespan) option which applies those settings to that client. Custom lifespans
can be configured in a very granular way, either solely by the token type, or by the token type for each grant type.
If a value is omitted it automatically uses the next value in the precedence tree. The tree is as follows:

1. Custom by token type and by grant.
2. Custom by token type.
3. Global default value.

The key for the custom lifespan itself is the name of the lifespan, which is used when configuring the client
[lifespan](clients.md#lifespan) option. In the example we name the lifespan `lifespan_name`.

##### Example

The following is an exhaustive example of all of the options available. Each of these options must follow all of the
same rules as the [access_token](#access_token), [authorize_code](#authorize_code), [id_token](#id_token), and
[refresh_token](#refresh_token) global default options. The global lifespan options are included for reference purposes.

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    lifespans:
      access_token: '1h'
      refresh_token: '90m'
      id_token: '1h'
      authorize_code: '1m'
      device_code: '10m'
      custom:
        lifespan_name:
          access_token: '1h'
          refresh_token: '90m'
          id_token: '1h'
          authorize_code: '1m'
          device_code: '10m'
          grants:
            authorize_code:
              access_token: '1h'
              refresh_token: '90m'
              id_token: '1h'
            device_code:
              access_token: '1h'
              refresh_token: '90m'
              id_token: '1h'
            implicit:
              access_token: '1h'
              refresh_token: '90m'
              id_token: '1h'
            client_credentials:
              access_token: '1h'
              refresh_token: '90m'
              id_token: '1h'
            refresh_token:
              access_token: '1h'
              refresh_token: '90m'
              id_token: '1h'
            jwt_bearer:
              access_token: '1h'
              refresh_token: '90m'
              id_token: '1h'
```

### claims_policies

{{< confkey type="string" syntax="dictionary" common="dictionary-reference" required="no" >}}

The claims policies are policies which allow customizing the behavior of claims and the available claims for a
particular client.

The keys under `claims_policies` is an arbitrary value that can be used in the
[OpenID Connect 1.0 Client](clients.md#claims_policy) as the [claims_policy](clients.md#claims_policy) value.

#### id_token

{{< confkey type="list(string)" required="no" >}}

{{< callout context="danger" title="Security Notice" icon="outline/alert-octagon" >}}
This option is a escape hatch which should not normally be used. It allows confidential personally identifiable
information to be hydrated into the ID Token which is not normally encrypted. In addition this behavior is only
necessary for clients which do not actually support OpenID Connect 1.0 and indicates a significant bug with the client.

This also is a common indicator that the client uses claims other than `iss` and `sub` to link users with the provider,
which is a fairly significant security issue.

For these reasons this option is highly discouraged and it's recommended the client in question fixes this significant
bug instead. This option is provided only on a best effort basis
{{< /callout >}}

The list of claims automatically copied to the ID Token in addition to the standard ID Token claims provided the
relevant scope was granted.

#### id_token_audience_mode

{{< confkey type="string" default="specification" required="no" >}}

The ID Token audience derivation mode for clients using this claims policy. It's recommended this is not configured
as the default mode is the correct mode in almost all situations, and if are considering changing this first read
the section on audiences in the [Integration Guide](../../../integration/openid-connect/introduction.md#audiences),
as there may be unintended security issues caused for relying parties that trust Authelia as a provider if you're not
cautious.

The following table describes all of the modes. Please note that any mode value prefixed with `experimental-` may be
removed or renamed without notice, and it's suggested if you're using these modes that you start a
[Discussion](https://github.com/authelia/authelia/discussions/new?category=show-and-tell) showcasing how you're using
a specific mode so we can adequately gauge its overall value.

|         Value         |                                                   Description                                                   |
| :-------------------: | :-------------------------------------------------------------------------------------------------------------: |
|    `specification`    |           This is the specification compliant mode where only the client id is recorded in the claim.           |
| `experimental-merged` | This mode includes the same value as `specification` but also merges the granted audience from the Access Token |

#### access_token

{{< confkey type="list(string)" required="no" >}}

The list of claims automatically copied to the Access Token in addition to the standard JWT Profile claims provided the
relevant scope was granted.

#### custom_claims

{{< confkey type="string" syntax="dictionary" common="dictionary-reference" required="no" >}}

The list of claims available in this policy in addition to the standard claims. These claims are anchored to attributes
which can either be concrete attributes from the [first factor](../../first-factor/introduction.md) backend or can be
those defined via [definitions](../../definitions/user-attributes.md).

The keys under `custom_claims` are arbitrary values, and by default are the claim name and attribute values.

##### name

{{< confkey type="string" required="no" >}}

The claim name for this claim. By default it's the same as the dictionary key.

##### attribute

{{< confkey type="string" required="no" >}}

The attribute name that this claim returns. By default it's the same as the dictionary key.

### scopes

{{< confkey type="string" syntax="dictionary" common="dictionary-reference" required="no" >}}

A list of scope definitions available in addition to the standard ones.

The keys under `scopes` are arbitrary values which are the names of the scopes.

#### claims

{{< confkey type="list(string)" required="no" >}}

The claims to be available to this scope.

If the scope is configured in a [OpenID Connect 1.0 Client](clients.md#scopes) in the [scopes](clients.md#scopes) then
every claim available in this list must either be a Standard Claim or must be fulfilled by the
[claims_policy](clients.md#claims_policy).

### cors

Some [OpenID Connect 1.0] Endpoints need to allow cross-origin resource sharing; however, some are optional. This section allows
you to configure the optional parts. We reply with CORS headers when the request includes the Origin header.

#### endpoints

{{< confkey type="list(string)" required="no" >}}

A list of endpoints to configure with cross-origin resource sharing headers. It is recommended that the `userinfo`
option is at least in this list. The potential endpoints which this can be enabled on are as follows:

- authorization
- pushed-authorization-request
- token
- revocation
- introspection
- userinfo

#### allowed_origins

{{< confkey type="list(string)" required="no" >}}

A list of permitted origins.

Any origin with https is permitted unless this option is configured or the
[allowed_origins_from_client_redirect_uris](#allowed_origins_from_client_redirect_uris) option is enabled. This means
you must configure this option manually if you want http endpoints to be permitted to make cross-origin requests to the
[OpenID Connect 1.0] endpoints, however this is not recommended.

Origins must only have the scheme, hostname and port, they may not have a trailing slash or path.

In addition to an Origin URI, you may specify the wildcard origin in the allowed_origins. It MUST be specified by itself
and the [allowed_origins_from_client_redirect_uris](#allowed_origins_from_client_redirect_uris) MUST NOT be enabled. The
wildcard origin is denoted as `*`. Examples:

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    cors:
      allowed_origins: "*"
```

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    cors:
      allowed_origins:
        - "*"
```

#### allowed_origins_from_client_redirect_uris

{{< confkey type="boolean" default="false" required="no" >}}

Automatically adds the origin portion of all redirect URI's on all clients to the list of
[allowed_origins](#allowed_origins), provided they have the scheme http or https and do not have the hostname of
localhost.

### clients

{{< confkey type="list(object)" required="yes" >}}

See the [OpenID Connect 1.0 Registered Clients](clients.md) documentation for configuring clients.

## Integration

To integrate Authelia's [OpenID Connect 1.0] implementation with a relying party please see the
[integration docs](../../../integration/openid-connect/introduction.md).

[token lifespan]: https://docs.apigee.com/api-platform/antipatterns/oauth-long-expiration
[OpenID Connect 1.0]: https://openid.net/connect/
[OAuth 2.0 Authorization Server Metadata]: https://oauth.net/2/authorization-server-metadata/
[OpenID Connect Discovery 1.0]: https://openid.net/specs/openid-connect-discovery-1_0.html
[Token Endpoint]: https://openid.net/specs/openid-connect-core-1_0.html#TokenEndpoint
[JWT]: https://datatracker.ietf.org/doc/html/rfc7519
[RFC8037]: https://datatracker.ietf.org/doc/html/rfc8037
[RFC6234]: https://datatracker.ietf.org/doc/html/rfc6234
[RFC4648]: https://datatracker.ietf.org/doc/html/rfc4648
[RFC7468]: https://datatracker.ietf.org/doc/html/rfc7468
[RFC6749 Section 2.1]: https://datatracker.ietf.org/doc/html/rfc6749#section-2.1
[PKCE]: https://datatracker.ietf.org/doc/html/rfc7636
[Authorization Code Flow]: https://openid.net/specs/openid-connect-core-1_0.html#CodeFlowAuth
[Subject Identifier Type]: https://openid.net/specs/openid-connect-core-1_0.html#SubjectIDTypes
[Pairwise Identifier Algorithm]: https://openid.net/specs/openid-connect-core-1_0.html#PairwiseAlg
[Pushed Authorization Requests]: https://datatracker.ietf.org/doc/html/rfc9126
[OpenID Certified™]: https://openid.net/certification/
[OpenID Connect™ protocol]: https://openid.net/developers/how-connect-works/

---

<!-- source: configuration/methods/_index.md -->

# Methods

---

<!-- source: configuration/methods/environment.md -->

# Environment

Environment variables are applied after the configuration file meaning anything specified as part of the environment
overrides the configuration files.

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
It is not possible to configure several sections using environment variables or secrets. The sections affected are all
lists of objects. These include but may not be limited to the rules section in access control, the clients section in
the OpenID Connect 1.0 Provider, the cookies section of in session, and the authz section in the server endpoints. See
[ADR2](../../reference/architecture-decision-log/2.md) for more information.
{{< /callout >}}

## Prefix

The environment variables must be prefixed with `AUTHELIA_`. All environment variables that start with this prefix must
be for configuration. Any supplied environment variables that have this prefix and are not meant for configuration will
likely result in an error or even worse misconfiguration.

### Kubernetes

Please see the
[Kubernetes Integration: Enable Service Links](../../integration/kubernetes/introduction.md#enable-service-links)
documentation for specific requirements for using _Authelia_ with Kubernetes.

## Mapping

Configuration options are mapped by their name. Levels of indentation / subkeys are replaced by underscores.

For example this YAML configuration:

```yaml {title="configuration.yml"}
log:
  level: 'info'
server:
  buffers:
    read: 4096
```

Can be replaced by this environment variable configuration:

```bash
AUTHELIA_LOG_LEVEL=info
AUTHELIA_SERVER_BUFFERS_READ=4096
```

## Environment Variables

{{% table-config-keys secrets="false" %}}

---

<!-- source: configuration/methods/files.md -->

# Files

## Loading behavior and Discovery

There are several options which affect the loading of files:

|           Name           |            Argument             |    Environment Variable     |                                    Description                                     |
| :----------------------: | :-----------------------------: | :-------------------------: | :--------------------------------------------------------------------------------: |
|   Configuration Paths    |        `--config`, `-c`         |     `X_AUTHELIA_CONFIG`     | A list of file or directory (non-recursive) paths to load configuration files from |
| [Filters](#file-filters) | `--config.experimental.filters` | `X_AUTHELIA_CONFIG_FILTERS` |   A list of filters applied to every file from the Files or Directories options    |

### Configuration Paths

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
When specifying directories and files, the individual files specified **_must not_** be within any of the directories
specified.
{{< /callout >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
If any directory is specified all files in that directory (non-recursive) should be considered part of the effective
Authelia configuration regardless if they handled by a specific configuration parser or not. Storing files not loaded
by Authelia in this directory **_is not supported_** and should it cause an error in the future this
**_is expected behavior_**. This allows us to add additional file parsers in the future as well as configuration logic.
{{< /callout >}}

Configuration options can be discovered via either the Argument or Environment Variable, but not both at the same time.
If both are specified the Argument takes precedence and the Environment Variable is ignored. It is generally recommended
that if you're using a container that you use the Environment Variable as this will allow you to execute other commands
from the context of the container more easily.

## Formats

The only supported configuration file format is [YAML](#yaml).

It's important that you sufficiently validate your configuration file. While we produce console errors for users in many
misconfiguration scenarios it's not perfect. Each file type has recommended methods for validation.

### YAML

_Authelia_ loads `configuration.yml` as the configuration if you just run it. You can override this behavior with the
following syntax:

{{< envTabs "Validate Configuration" >}}
{{< envTab "Docker" >}}

```bash
docker run authelia/authelia:latest authelia --config config.custom.yml
```

{{< /envTab >}}
{{< envTab "Bare-Metal" >}}

```bash
authelia --config config.custom.yml
```

{{< /envTab >}}
{{< /envTabs >}}

#### YAML Validation

We recommend utilizing [VSCodium](https://vscodium.com/) or [VSCode](https://code.visualstudio.com/), both with the
[YAML Extension](https://open-vsx.org/extension/redhat/vscode-yaml) by RedHat to validate this file type.

This extension allows validation of the format and schema of a YAML file. To facilitate schema validation we publish
a set of JSON schemas which you can include as a special comment in order to validate the YAML file further. See the
[JSON Schema reference guide](../../reference/guides/schemas.md#json-schema) for more information including instructions
on how to utilize the schemas.

## Multiple Configuration Files

You can have multiple configuration files which will be merged in the order specified. If duplicate keys are specified
the last one to be specified is the one that takes precedence. Example:

{{< envTabs "Run With Multiple Configurations" >}}
{{< envTab "Docker" >}}

```bash
docker run -d authelia/authelia:latest authelia --config configuration.yml --config config-acl.yml --config config-other.yml
```

```bash
docker run -d authelia/authelia:latest authelia --config configuration.yml,config-acl.yml,config-other.yml
```

{{< /envTab >}}
{{< envTab "Bare-Metal" >}}

```bash
authelia --config configuration.yml --config config-acl.yml --config config-other.yml
```

```bash
authelia --config configuration.yml,config-acl.yml,config-other.yml
```

{{< /envTab >}}
{{< /envTabs >}}

Authelia's configuration files use the YAML format. A template with all possible options can be found at the root of the
repository {{< github-link name="here" path="config.template.yml" >}}.

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
You should not have configuration sections such as Access Control Rules or OpenID Connect 1.0
clients configured in multiple files. If you wish to split these into their own files that is fine, but if you have two
files that specify these sections and expect them to merge properly you are asking for trouble.
{{< /callout >}}

### Container

By default, the container looks for a configuration file at `/config/configuration.yml`.

### Docker

This is an example of how to override the configuration files loaded in docker:

```bash
docker run -d --volume /path/to/config:/config authelia:authelia:latest authelia --config=/config/configuration.yml --config=/config/configuration.acl.yml
```

See the [Docker Documentation](https://docs.docker.com/engine/reference/commandline/run/) for more information on the
`docker run` command.

### Docker Compose

An excerpt from a docker compose that allows you to specify multiple configuration files is as follows:

```yaml {title="compose.yml"}
services:
  authelia:
    container_name: '{{< sitevar name="host" nojs="authelia" >}}'
    image: 'authelia/authelia:latest'
    command:
      - 'authelia'
      - '--config=/config/configuration.yml'
      - '--config=/config/configuration.acl.yml'

```

See the [compose file reference](https://docs.docker.com/compose/compose-file/compose-file-v3/#command) for more
information.

### Kubernetes

An excerpt from a Kubernetes container that allows you to specify multiple configuration files is as follows:

```yaml {title="deployment.yml"}
kind: Deployment
apiVersion: apps/v1
metadata:
  name: authelia
  namespace: authelia
  labels:
    app.kubernetes.io/instance: authelia
    app.kubernetes.io/name: authelia
spec:
  replicas: 1
  selector:
    matchLabels:
      app.kubernetes.io/instance: authelia
      app.kubernetes.io/name: authelia
  template:
    metadata:
      labels:
        app.kubernetes.io/instance: authelia
        app.kubernetes.io/name: authelia
    spec:
      enableServiceLinks: false
      containers:
        - name: authelia
          image: docker.io/authelia/authelia:latest
          command:
            - authelia
          args:
            - '--config=/configuration.yml'
            - '--config=/configuration.acl.yml'
```

See the Kubernetes [workloads documentation](https://kubernetes.io/docs/concepts/workloads/pods/#pod-templates) or the
[Container API docs](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.23/#container-v1-core) for more
information.

## File Filters

File filters exist which allow modification of all configuration files after reading them from the
filesystem but before parsing their content. Unless explicitly specified these filters are _**NOT**_ covered by our
[Standard Versioning Policy](../../policies/versioning.md) and

There **_WILL_** be a point where:

- The name of the CLI argument will change (we suggest using the environment variable which will not)
- The `expand-env` filter will be removed as it's deprecated

The filters are configured as a list of filter names by the `--config.experimental.filters` CLI argument and
`X_AUTHELIA_CONFIG_FILTERS` environment variable. We recommend using the environment variable as it ensures
commands executed from the container use the same filters and it's likely to be a permanent value whereas the argument
will likely change. If both the CLI argument and environment variable are used the environment variable is completely
ignored.

Filters can either be used on their own, in combination, or not at all. The filters are processed in order as they are
defined. You can preview the output of the YAML files when processed via the filters using the
[authelia config template](../../reference/cli/authelia/authelia_config_template.md) command.

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
The filters are applied in order and thus if the output of one filter outputs a string that
contains syntax for a subsequent filter it will be filtered. It is therefore suggested the template filter is the only
filter and if it isn't that it's last.
{{< /callout >}}

Examples:

{{< envTabs "Filters By Argument" >}}
{{< envTab "Docker" >}}

```bash
docker run -d authelia/authelia:latest authelia --config /config/configuration.yml --config.experimental.filters template
```

{{< /envTab >}}
{{< envTab "Bare-Metal" >}}

```bash
authelia --config /config/configuration.yml --config.experimental.filters template
```

{{< /envTab >}}
{{< /envTabs >}}

{{< envTabs "Filters By Environment" >}}
{{< envTab "Docker" >}}

```bash
docker run -d -e X_AUTHELIA_CONFIG_FILTERS=template -e X_AUTHELIA_CONFIG=/config/configuration.yml authelia/authelia:latest authelia
```

{{< /envTab >}}
{{< envTab "Bare-Metal" >}}

```bash
X_AUTHELIA_CONFIG_FILTERS=template X_AUTHELIA_CONFIG=/config/configuration.yml authelia
```

{{< /envTab >}}
{{< /envTabs >}}

### Go Template Filter

The name used to enable this filter is `template`. This filter is considered stable.

This filter uses the [Go template engine](https://pkg.go.dev/text/template) to render the configuration files. It uses
similar syntax to Jinja2 templates with different function names.

Comprehensive examples are beyond what we support and people wishing to use this should consult the official
[Go template engine](https://pkg.go.dev/text/template) documentation for syntax instructions. We also log the generated
output at each filter stage as a base64 string when trace logging is enabled.

#### Functions

In addition to the standard builtin functions we support several other functions which should operate similar.

See the [Templating Reference Guide](../../reference/guides/templating.md) for more information.

### Expand Environment Variable Filter

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
The Expand Environment Variable filter (i.e. `expand-env`) is officially deprecated. It will be removed in v4.40.0 and
will result in a startup error. This removal is done based on the experimental introduction of this feature and our
[Versioning Policy](../../policies/versioning.md). The removal decision was made due to the fact the
[Go Template Filter](#go-template-filter) can effectively do everything this filter can do without the
[Known Limitations](#known-limitations) which should be read carefully before usage of this filter.
{{< /callout >}}

The name used to enable this filter is `expand-env`.

This filter is the most common filter type used by many other applications. It is similar to using `envsubst` where it
replaces a string like `$EXAMPLE` or `${EXAMPLE}` with the value of the `EXAMPLE` environment variable.

This filter utilizes [os.ExpandEnv](https://pkg.go.dev/os#ExpandEnv) but does not include any environment variables that
look like they're an Authelia secret. This filter is very limited in what we can achieve, and there are known
limitations with this filter which may not be possible for us to work around. We discourage it's usage as the `template`
is much more robust and we have a lot more freedom to make adjustments to this filter compared to the `expand-env`
filter.

#### Known Limitations

The following known limitations exist with the Expand Environment Variable Filter.

- Has no inbuilt way to handle escaping a `$` so treats all `$` values as an expansion value. This can be escaped using
  `$$` as an indication that it should be a `$` literal. However this functionality likely will not work under all
  circumstances and is not guaranteed.

---

<!-- source: configuration/methods/introduction.md -->

# Methods

## Layers

Authelia has several methods of configuration available to it. The order of precedence is as follows:

1. [Secrets](secrets.md)
2. [Environment Variables](environment.md)
3. [Files](files.md) (in order of them being specified)

This order of precedence puts higher weight on things higher in the list. This means anything specified in the
[files](files.md) is overridden by [environment variables](environment.md) if specified, and anything specified by
[environment variables](environment.md) is overridden by [secrets](secrets.md) if specified.

[YAML]: https://yaml.org/

---

<!-- source: configuration/methods/secrets.md -->

# Secrets

Configuration of _Authelia_ requires several secrets and passwords. Even if they can be set in the configuration file or
standard environment variables, the recommended way to set secrets is to use this configuration method as described below.

See the [security](#security) section for more information.

## Filters

In addition to the documented methods below, the configuration files can be passed through templating filters. These
filters can be used to inject or modify content within the file. Specifically the `fileContent` function can be used to
retrieve content of a file, and `nindent` can be used to add a new line and indent the content of that file.

Take the following example:

```yaml {title="configuration.yml"}
authentication_backend:
  ldap:
    address: 'ldap://{{ env "SERVICES_SERVER" }}'
    tls:
      private_key: |
        {{- fileContent "./test_resources/example_filter_rsa_private_key" | nindent 8 }}
```

When considering the `address` the value from the environment variable `SERVICES_SERVER` are used in place of the content
starting at the `{{` and `}}`, which indicate the start and end of the template content.

When considering the `private_key` the start of a templated section also has a `-` which removes the whitespace before
the template section which starts the template content just after the `|` above it. The `fileContent` function reads the
content of the `./test_resources/example_filter_rsa_private_key` file (relative to the Authelia working directory), and
the `nindent` function adds a new line and indents every line in the file by `8` characters. Note the `|` between
`nindent` and `fileContent` passes the output of `fileContent` function to the `nindent` function.

For more information on [File Filters](files.md#file-filters) including how to enable them, see the
[File Filters](files.md#file-filters) guide.

## Layers

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
While this method is the third layer of the layered configuration model as described by the
[introduction](introduction.md#layers), this layer is special in as much as _Authelia_ will not start if you define
a secret as well as any other configuration method.
{{< /callout >}}

For example if you define `jwt_secret` in the [files method](files.md) and/or `AUTHELIA_JWT_SECRET` in the
[environment method](environment.md), as well as the `AUTHELIA_JWT_SECRET_FILE`, this will cause the aforementioned error.

## Security

This method is a slight improvement over the security of the other methods as it allows you to easily separate your
configuration in a logically secure way.

## Environment variables

A secret value can be loaded by _Authelia_ when the configuration key ends with one of the following words: `key`,
`secret`, `password`, `token` or `certificate_chain`.

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
It is not possible to configure several sections using environment variables or secrets. The sections affected are all
lists of objects. These include but may not be limited to the rules section in access control, the clients section in
the OpenID Connect 1.0 Provider, the cookies section of in session, and the authz section in the server endpoints. See
[ADR2](../../reference/architecture-decision-log/2.md) for more information.
{{< /callout >}}

If you take the expected environment variable for the configuration option with the `_FILE` suffix at the end. The value
of these environment variables must be the path of a file that is readable by the Authelia process, if they are not,
_Authelia_ will fail to load. Authelia will automatically remove the newlines from the end of the files contents.

For instance the LDAP password can be defined in the configuration
at the path **authentication_backend.ldap.password**, so this password
could alternatively be set using the environment variable called
**AUTHELIA_AUTHENTICATION_BACKEND_LDAP_PASSWORD_FILE**.

Here is the list of the environment variables which are considered secrets and can be defined. Please note that only
secrets can be loaded into the configuration if they end with one of the suffixes above, you can set the value of any
other configuration using the environment but instead of loading a file the value of the environment variable is used.

{{% table-config-keys secrets="true" %}}

[server.tls.key]: ../miscellaneous/server.md#key
[duo_api.integration_key]: ../second-factor/duo.md#integration_key
[duo_api.secret_key]: ../second-factor/duo.md#secret_key
[session.secret]: ../session/introduction.md#secret
[session.redis.password]: ../session/redis.md#password
[session.redis.tls.certificate_chain]: ../session/redis.md#tls
[session.redis.tls.private_key]: ../session/redis.md#tls
[session.redis.high_availability.sentinel_password]: ../session/redis.md#sentinel_password
[storage.encryption_key]: ../storage/introduction.md#encryption_key
[storage.mysql.password]: ../storage/mysql.md#password
[storage.mysql.tls.certificate_chain]: ../storage/mysql.md#tls
[storage.mysql.tls.private_key]: ../storage/mysql.md#tls
[storage.postgres.password]: ../storage/postgres.md#password
[storage.postgres.tls.certificate_chain]: ../storage/postgres.md#tls
[storage.postgres.tls.private_key]: ../storage/postgres.md#tls
[storage.postgres.ssl.key]: ../storage/postgres.md
[notifier.smtp.password]: ../notifications/smtp.md#password
[notifier.smtp.tls.certificate_chain]: ../notifications/smtp.md#tls
[notifier.smtp.tls.private_key]: ../notifications/smtp.md#tls
[authentication_backend.ldap.password]: ../first-factor/ldap.md#password
[authentication_backend.ldap.tls.certificate_chain]: ../first-factor/ldap.md#tls
[authentication_backend.ldap.tls.private_key]: ../first-factor/ldap.md#tls
[identity_providers.oidc.hmac_secret]: ../identity-providers/openid-connect/provider.md#hmac_secret
[identity_validation.reset_password.jwt_secret]: ../identity-validation/reset-password.md#jwt_secret

## Secrets in configuration file

If for some reason you decide on keeping the secrets in the configuration file, it is strongly recommended that you
ensure the permissions of the configuration file are appropriately set so that other users or processes cannot access
this file. Generally the UNIX permissions that are appropriate are 0600.

## Secrets exposed in an environment variable

In all versions 4.30.0+ you can technically set secrets using the environment variables without the `_FILE` suffix by
setting the value to the value you wish to set in configuration, however we strongly urge people not to use this option
and instead use the file-based secrets above.

Prior to implementing file secrets the only way you were able to define secret values was either via configuration or
via environment variables in plain text.

See [this article](https://blog.diogomonica.com/2017/03/27/why-you-shouldnt-use-env-variables-for-secret-data/) for reasons
why setting them via the file counterparts is highly encouraged.

## Examples

See the [Docker Integration](../../integration/deployment/docker.md) and
[Kubernetes Integration](../../integration/kubernetes/secrets.md) guides for examples of secrets.

---

<!-- source: configuration/prologue/_index.md -->

# Prologue

---

<!-- source: configuration/prologue/common.md -->

# Common

## Syntax

The following represent common syntax used within the configuration which have specific format requirements that are
used in multiple areas. This is intended on assisting in understanding these specific values, and not as a specific
guide on configuring any particular instance.

### Dictionary Reference

The dictionary reference syntax is a syntax where often the key can arbitrarily be set by an administrator and the key
can be used elsewhere to reference this configuration.

For instance, when considering the below example if the key named `policies` was noted as a dictionary within the
documentation then the `arbitrary_name` could be used elsewhere to communicate the policy to be applied, like in the
`usage_example` section where it's used as the `policy`.

```yaml
policies:
  arbitrary_name:
    enable: true

usage_example:
  - name: 'example'
    policy: 'arbitrary_name'
```

### Duration

The base type for this syntax is a string, and it also handles integers however this is discouraged.

If you supply an integer, it is considered a representation of seconds. If you supply a string, it parses the string in
blocks of quantities and units (number followed by a unit letter). For example `5h` indicates a quantity of 5 units
of `h`.

The following is ignored or stripped from the input:

- all spaces
- leading zeros
- the word `and`

While you can use multiple of these blocks in combination, we suggest keeping it simple and use a single value. In
addition it's important to note that the format while somewhat human readable still requires you closely follow the
expected formats.

#### Unit Legend

The following is a legend for the unit formats available in this syntax. The long form units are only available from
v4.38.0 or newer.

|     Unit     | Short Unit |   Human Readable Long Unit    |
| :----------: | :--------: | :---------------------------: |
|    Years     |    `y`     |        `year`, `years`        |
|    Months    |    `M`     |       `month`, `months`       |
|    Weeks     |    `w`     |        `week`, `weeks`        |
|     Days     |    `d`     |         `day`, `days`         |
|    Hours     |    `h`     |        `hour`, `hours`        |
|   Minutes    |    `m`     |      `minute`, `minutes`      |
|   Seconds    |    `s`     |      `second`, `seconds`      |
| Milliseconds |    `ms`    | `millisecond`, `milliseconds` |

#### Examples

|     Desired Value     |    Configuration Examples (Short)     | Configuration Examples (Long) |
| :-------------------: | :-----------------------------------: | :---------------------------: |
| 1 hour and 30 minutes | `90m` or `1h30m` or `5400` or `5400s` |    `1 hour and 30 minutes`    |
|         1 day         | `1d` or `24h` or `86400` or `86400s`  |            `1 day`            |
|       10 hours        | `10h` or `600m` or `9h60m` or `36000` |          `10 hours`           |

### Address

The base type for this syntax is a string.

The address type is a string that indicates how to configure a listener (i.e. listening for connections) or connector
(i.e. opening remote connections), which are the two primary categories of addresses.

#### Query Parameters

Some schemes support parameters, this table describes them.

| Parameter | Listeners | Connectors |                                                                                                           Purpose                                                                                                            |
| :-------: | :-------: | :--------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------: |
|  `umask`  |    Yes    |     No     |                                             Sets the umask prior to creating the socket and restores it after creating it. The value must be an octal number with 3 or 4 digits.                                             |
|  `path`   |    Yes    |     No     | Sets the path variable to configure the subpath, specifically for a unix socket but technically works for TCP as well. Note that this should just be the alphanumeric portion it should not be prefixed with a forward slash |

#### Format

This section outlines the format for these strings. The formats use a conventional POSIX format to indicate optional and
required elements. The square brackets `[]` surround optional portions, and the angled brackets `<>` surround required
portions. Required portions may exist within optional portions, in which case they are often accompanied with other
format specific text which indicates if the accompanying text exists then it is actually required, otherwise it's
entirely optional.

The square brackets indicate optional sections, and the angled brackets indicate required sections. The following
sections elaborate on this. Sections may only be optional for the purposes of parsing, there may be a configuration
requirement that one of these is provided.

##### Hostname

The following format represents the hostname format. It's valid for both a listener and connector in most instances.
Refer to the individual documentation for an option for clarity. In this format as per the notation the scheme and port
are optional. The default for these when not provided varies.

```text
[<scheme>://]<hostname>[:<port>][/<path>]
```

##### Port

The following format represents the port format. It's valid only for a listener in most instances.
Refer to the individual documentation for an option for clarity. In this format as per the notation the scheme and
hostname are optional. The default for the scheme when not provided varies, and the default for the hostname is all
available addresses when not provided.

```text
[<scheme>://][hostname]:<port>[/<path>]
```

##### File Descriptors

The following format represents the file descriptor format. It's valid only for a listener. Refer to the individual
documentation for an option for clarity. In this format as per the notation there are no optional portions.

The File Descriptor format also accepts a query string. The [Query Parameters](#query-parameters) described above
control certain behavior of this address type.

```text
fd://<file descriptor number>
```

```text
fd://<file descriptor number>?umask=0022
```

```text
fd://<file descriptor number>?path=auth
```

```text
fd://<file descriptor number>?umask=0022&path=auth
```

##### Unix Domain Socket

The following format represents the unix domain socket format. It's valid for both a listener and connector in most
instances. Refer to the individual documentation for an option for clarity. In this format as per the notation there
are no optional portions.

The Unix Domain Socket format also accepts a query string. The [Query Parameters](#query-parameters) described above
control certain behavior of this address type.

```text
unix://<path>
```

```text
unix://<path>?umask=0022
```

```text
unix://<path>?path=auth
```

```text
unix://<path>?umask=0022&path=auth
```

##### Examples

Various examples for these formats.

```text
0.0.0.0
tcp://0.0.0.0
tcp://0.0.0.0/subpath
tcp://0.0.0.0:{{< sitevar name="port" nojs="9091" >}}
tcp://0.0.0.0:{{< sitevar name="port" nojs="9091" >}}/subpath
tcp://:{{< sitevar name="port" nojs="9091" >}}
tcp://:{{< sitevar name="port" nojs="9091" >}}/subpath
0.0.0.0:{{< sitevar name="port" nojs="9091" >}}

udp://0.0.0.0:123
udp://:123

unix:///var/lib/authelia.sock
```

#### scheme

The entire scheme is optional, but if the scheme host delimiter `://` is in the string, the scheme must be present. The
scheme must be one of the following (the listeners and connectors columns indicate support for the scheme on the
respective address type):

|    Scheme     | Listeners | Connectors | Default Port |                                     Notes                                      |
| :-----------: | :-------: | :--------: | :----------: | :----------------------------------------------------------------------------: |
|     `tcp`     |    Yes    |    Yes     |     N/A      |          Standard TCP Socket which allows IPv4 and/or IPv6 addresses           |
|    `tcp4`     |    Yes    |    Yes     |     N/A      |              Standard TCP Socket which allows only IPv4 addresses              |
|    `tcp6`     |    Yes    |    Yes     |     N/A      |              Standard TCP Socket which allows only IPv6 addresses              |
|     `udp`     |    Yes    |    Yes     |     N/A      |          Standard UDP Socket which allows IPv4 and/or IPv6 addresses           |
|    `udp4`     |    Yes    |    Yes     |     N/A      |              Standard UDP Socket which allows only IPv4 addresses              |
|    `udp6`     |    Yes    |    Yes     |     N/A      |              Standard UDP Socket which allows only IPv6 addresses              |
|    `unix`     |    Yes    |    Yes     |     N/A      |          Standard Unix Domain Socket which allows only absolute paths          |
|    `ldap`     |    No     |    Yes     |     389      |      Remote LDAP connection via a TCP socket using StartTLS if available       |
|    `ldaps`    |    No     |    Yes     |     636      |                    Remote LDAP connection via a TLS socket                     |
|    `ldapi`    |    No     |    Yes     |     N/A      |                     LDAP connection via Unix Domain Socket                     |
|    `smtp`     |    No     |    Yes     |      25      |      Remote SMTP connection via a TCP socket using StartTLS if available       |
| `submission`  |    No     |    Yes     |     587      | Remote SMTP Submission connection via a TCP socket using StartTLS if available |
| `submissions` |    No     |    Yes     |     465      |               Remote SMTP Submission connection via a TLS socket               |

If the scheme is absent, the default scheme is assumed. If the address has a `/` prefix it's assumed to be `unix`,
otherwise it's assumed to be`tcp`. If the scheme is `unix` it must be suffixed with an absolute path i.e.
`/var/local/authelia.sock` would be represented as `unix:///var/run/authelia.sock`.

#### hostname

The hostname is required if the scheme is one of the `tcp` or `udp` schemes and there is no [port](#port) specified. It
can be any IP that is locally addressable or a hostname which resolves to a locally addressable IP.

If specifying an IPv6 it should be wrapped in square brackets. For example for the IPv6 address `::1` with the `tcp`
scheme and port `80` the correct address would be `tcp://[::1]:80`.

#### port

The hostname is required if the scheme is one of the `tcp` or `udp` schemes and there is no [hostname](#hostname)
specified.

### Regular Expressions

We have several sections of configuration that utilize regular expressions. We use the Google RE2 regular expression
engine which is the full Go regular expression syntax engine, the syntax of which is described
[here](https://github.com/google/re2/wiki/Syntax) by the authors. It's very similar to regular expression engines like
PCRE, Perl, and Python; with the major exceptions being that it doesn't have backtracking.

It's recommended to validate your regular expressions manually either via tools like [Regex 101](https://regex101.com/)
(ensure you pick the `Golang` option) or some other means.

It's important when attempting to utilize a backslash that it's utilized correctly. The YAML parser is likely to parse
this as you trying to use YAML escape syntax instead of regex escape syntax. To avoid this use single quotes instead of
no quotes or double quotes.

Good Example:

```yaml {title="configuration.yml"}
domain_regex: '^(admin|secure)\.example\.com$'
```

Bad Example:

```yaml {title="configuration.yml"}
domain_regex: "^(admin|secure)\.example\.com$"
```

### Network

We support a network syntax which unmarshalls strings into a network range. The string format uses the standard CIDR
notation and assumes a single host (adapted as /32 for IPv4 and /128 for IPv6) if the CIDR suffix is absent.

|                  Example                  |                    CIDR                    |                                       Range                                       |
| :---------------------------------------: | :----------------------------------------: | :-------------------------------------------------------------------------------: |
|                192.168.0.1                |               192.168.0.1/32               |                                    192.168.0.1                                    |
|              192.168.1.0/24               |               192.168.1.0/24               |                            192.168.1.0 - 192.168.1.255                            |
|              192.168.2.1/24               |               192.168.2.0/24               |                            192.168.2.0 - 192.168.2.255                            |
|  2001:db8:3333:4444:5555:6666:7777:8888   | 2001:db8:3333:4444:5555:6666:7777:8888/128 |                      2001:db8:3333:4444:5555:6666:7777:8888                       |
|          2001:db8:3333:4400::/56          |          2001:db8:3333:4400::/56           | 2001:0db8:3333:4400:0000:0000:0000:0000 - 2001:0db8:3333:44ff:ffff:ffff:ffff:ffff |
| 2001:db8:3333:4444:5555:6666:7777:8888/56 |          2001:db8:3333:4400::/56           | 2001:0db8:3333:4400:0000:0000:0000:0000 - 2001:0db8:3333:44ff:ffff:ffff:ffff:ffff |

## Structures

The following represent common data structures used within the configuration which have specific requirements that are
used in multiple areas. This is intended on assisting in understanding these specific structures, and not as a specific
guide on configuring any particular instance.

### TLS

Various sections of the configuration use a uniform configuration section called `tls` which configure TLS socket and
TLS verification parameters. This section documents the common parts of this structure. By default Authelia uses the
system certificate trust for TLS certificate verification but you can augment this with the global
[certificates_directory](../miscellaneous/introduction.md#certificates_directory) option, and can disable TLS
certificate verification entirely with the [skip_verify](#skip_verify) option.

```yaml {title="configuration.yml"}
tls:
  server_name: '{{< sitevar name="domain" nojs="example.com" >}}'
  skip_verify: false
  minimum_version: 'TLS1.2'
  maximum_version: 'TLS1.3'
  certificate_chain: |
    -----BEGIN CERTIFICATE-----
    ...
    -----END CERTIFICATE-----
    -----BEGIN CERTIFICATE-----
    ...
    -----END CERTIFICATE-----
  private_key: |
    -----BEGIN PRIVATE KEY-----
    ...
    -----END PRIVATE KEY-----
```

#### server_name

{{< confkey type="string" required="no" >}}

The key `server_name` overrides the name checked against the certificate in the verification process. Useful if you
require an IP address for the host of the backend service but want to verify a specific certificate server name.

#### skip_verify

{{< confkey type="boolean" default="false" required="no" >}}

The key `skip_verify` completely negates validating the certificate of the backend service. This is not recommended,
instead you should tweak the `server_name` option, and the global option
[certificates directory](../miscellaneous/introduction.md#certificates_directory).

#### minimum_version

{{< confkey type="string" default="TLS1.2" required="no" >}}

Controls the minimum TLS version Authelia will use when performing TLS handshakes.
The possible values are `TLS1.3`, `TLS1.2`, `TLS1.1`, `TLS1.0`, `SSL3.0`. Anything other than `TLS1.3` or `TLS1.2`
are very old and deprecated. You should avoid using these and upgrade your backend service instead of decreasing
this value. At the time of this writing `SSL3.0` will always produce errors.

#### maximum_version

{{< confkey type="string" default="TLS1.3" required="no" >}}

Controls the maximum TLS version Authelia will use when performing TLS handshakes.
The possible values are `TLS1.3`, `TLS1.2`, `TLS1.1`, `TLS1.0`, `SSL3.0`. Anything other than `TLS1.3` or `TLS1.2`
are very old and deprecated. You should avoid using these and upgrade your backend service instead of decreasing
this value. At the time of this writing `SSL3.0` will always produce errors.

#### certificate_chain

{{< confkey type="string" required="no" >}}

The certificate chain/bundle to be used with the [private_key](#private_key) to perform mutual TLS authentication with
the server.

The value must be one or more certificates encoded in the DER base64 ([RFC4648]) encoded PEM format. If more than one
certificate is provided, in top down order, each certificate must be signed by the next certificate if provided.

#### private_key

{{< confkey type="string" required="no" secret="yes" >}}

The private key to be used with the [certificate_chain](#certificate_chain) for mutual TLS authentication. The public key
material of the private key must match the private key of the first certificate in the
[certificate_chain](#certificate_chain).

The value must be one private key encoded in the DER base64 ([RFC4648]) encoded PEM format and must be encoded per the
[PKCS#8], [PKCS#1], or [SECG1] specifications.

[PKCS#8]: https://datatracker.ietf.org/doc/html/rfc5208
[PKCS#1]: https://datatracker.ietf.org/doc/html/rfc8017
[SECG1]: https://datatracker.ietf.org/doc/html/rfc5915
[RFC4648]: https://datatracker.ietf.org/doc/html/rfc4648

### Server Buffers

Various sections of the configuration use a uniform configuration section called `buffers` which configure HTTP server
buffers. Notably the [server](../miscellaneous/server.md#buffers) and
[metrics telemetry](../telemetry/metrics.md#buffers) sections. This section documents the common parts of this
structure.

```yaml {title="configuration.yml"}
buffers:
  read: 4096
  write: 4096
```

#### read

{{< confkey type="integer" default="4096" required="no" >}}

Configures the maximum request size. The default of 4096 is generally sufficient for most use cases.

#### write

{{< confkey type="integer" default="4096" required="no" >}}

Configures the maximum response size. The default of 4096 is generally sufficient for most use cases.

### Server Timeouts

Various sections of the configuration use a uniform configuration section called `timeouts` which configure HTTP server
timeouts. Notably the [server](../miscellaneous/server.md#timeouts) and
[metrics telemetry](../telemetry/metrics.md#timeouts) sections. This section documents the common parts of this
structure.

```yaml {title="configuration.yml"}
timeouts:
  read: '6s'
  write: '6s'
  idle: '30s'
```

#### read

{{< confkey type="string,integer" syntax="duration" default="6 seconds" required="no" >}}

Configures the server read timeout.

#### write

{{< confkey type="string,integer" syntax="duration" default="6 seconds" required="no" >}}

Configures the server write timeout.

#### idle

{{< confkey type="string,integer" syntax="duration" default="30 seconds" required="no" >}}

Configures the server idle timeout.

## Historical References

This contains links to historical anchors.

##### Duration Notation Format

See [duration common syntax](#duration).

---

<!-- source: configuration/prologue/introduction.md -->

# Prologue

## Documentation

We document the configuration in two ways:

1. The [YAML] configuration template {{< github-link path="config.template.yml" >}} has comments with very limited
   documentation on the effective use of a particular option. All documentation lines start with `##`. Lines
   starting with a single `#` are [YAML] configuration options which are commented to disable them or as examples.
2. This documentation site. Generally each section of the configuration is in its own section of the documentation
   site. Each configuration option is listed in its relevant section as a heading, under that heading generally are two
   or three colored labels.
   - The `type` label is purple and indicates the [YAML] value type of the variable. It optionally includes some
     additional information in parentheses.
   - The `default` label is blue and indicates the default value if you don't define the option at all. This is not the
     same value as you will see in the examples in all instances, it is the value set when blank or undefined.
   - The `required` label changes color. When required it will be red, when not required it will be green, when the
     required state depends on another configuration value it is yellow.

## Validation

Authelia validates the configuration when it starts. This process checks multiple factors including configuration keys
that don't exist, configuration keys that have changed, the values of the keys are valid, and that a configuration
key isn't supplied at the same time as a secret for the same configuration option.

You may also optionally validate your configuration against this validation process manually by using the
`authelia config validate` command. This command is useful prior to upgrading to prevent configuration changes from
impacting downtime in an upgrade. This process does not validate integrations, it only checks that your configuration
syntax is valid.

{{< envTabs "Validate Configuration" >}}
{{< envTab "Docker" >}}

```bash
docker run authelia/authelia:latest authelia config validate --config /config/configuration.yml
```

{{< /envTab >}}
{{< envTab "Bare-Metal" >}}

```bash
authelia config validate --config configuration.yml
```

{{< /envTab >}}
{{< /envTabs >}}

[YAML]: https://yaml.org/

---

<!-- source: configuration/prologue/migration.md -->

# Migration

This section discusses the change to the configuration over time. Since v4.36.0 the migration process is automatically
performed where possible in memory (the file is unchanged). The automatic process generates warnings and the automatic
migrations are disabled in major version bumps.

If you're running a version prior to v4.36.0 this it may require manual migration by the administrator. Typically this
only occurs when a configuration key is renamed or moved to a more appropriate location.

## Format

The migrations are formatted in a table with the old key and the new key. Periods indicate a different section which can
be represented in [YAML] as a dictionary i.e. it's indented.

In our table `server.host` with a value of `0.0.0.0` is represented in [YAML] like this:

```yaml {title="configuration.yml"}
server:
  host: '0.0.0.0'
```

## Migrations

### 4.38.0

No information currently exists for this version at this time with the exclusion of the
[blog article](../../blog/release-notes-4.38/index.md). We would welcome the contribution.

### 4.36.0

Automatic mapping was introduced in this version.

The following changes occurred in 4.30.0:

|                 Previous Key                  |                    New Key                    |
| :-------------------------------------------: | :-------------------------------------------: |
| authentication_backend.disable_reset_password | authentication_backend.password_reset.disable |

### 4.33.0

The options deprecated in version [4.30.0](#4300) have been fully removed as per our deprecation policy and warnings
logged for users.

### 4.30.0

The following changes occurred in 4.30.0:

| Previous Key  |        New Key         |
| :-----------: | :--------------------: |
|     host      |      server.host       |
|     port      |      server.port       |
|    tls_key    |     server.tls.key     |
|   tls_cert    | server.tls.certificate |
|   log_level   |       log.level        |
| log_file_path |     log.file_path      |
|  log_format   |       log.format       |

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
You can't define secrets for providers that you are not using. For example if you're using the
[filesystem notifier](../notifications/introduction.md) you must ensure that the `AUTHELIA_NOTIFIER_SMTP_PASSWORD_FILE`
environment variable or other environment variables set. This also applies to other providers like
[storage](../storage/introduction.md) and [authentication backend](../first-factor/introduction.md).
{{< /callout >}}

#### Kubernetes 4.30.0

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
If you're using Authelia with Kubernetes and are not using the provided
[helm chart](https://charts.authelia.com) you will be required to
[configure the enableServiceLinks](../../integration/kubernetes/introduction.md#enable-service-links) option.
{{< /callout >}}

### 4.25.0

The following changes occurred in 4.25.0:

|                  Previous Key                   |                     New Key                     |
| :---------------------------------------------: | :---------------------------------------------: |
|   authentication_backend.ldap.tls.skip_verify   |   authentication_backend.ldap.tls.skip_verify   |
| authentication_backend.ldap.minimum_tls_version | authentication_backend.ldap.tls.minimum_version |
|        notifier.smtp.disable_verify_cert        |          notifier.smtp.tls.skip_verify          |
|           notifier.smtp.trusted_cert            |             certificates_directory              |

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
The `certificates_directory` is not a direct replacement for the `notifier.smtp.trusted_cert`, instead
of being the path to a specific file it is a path to a directory containing certificates trusted by Authelia. This
affects other services like LDAP as well.
{{< /callout >}}

### 4.7.0

The following changes occurred in 4.7.0:

| Previous Key |  New Key  |
| :----------: | :-------: |
|  logs_level  | log_level |
|  logs_file   | log_file  |

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
The new keys also changed in [4.30.0](#4300) so you will need to update them to the new values if you
are using [4.30.0](#4300) or newer instead of the new keys listed here.
{{< /callout >}}

[YAML]: https://yaml.org/

---

<!-- source: configuration/prologue/security-sensitive-values.md -->

# Security Sensitive Values

Authelia contains several security sensitive values which are documented as such and are also generally are named
`secret`, `key`, `password`, `token`, or `certificate_chain`; alternatively they may be suffixed with a `_` followed by one
of the previous values.

We generally recommend not leaving these values directly in the configuration itself, as this often leads to accidentally
leaking the values when getting support and is generally slightly less secure.

There are three special ways to achieve this goal:

1. Using the native [Secrets](../methods/secrets.md) system which:
   - Loads the value from a file provided an environment variable with the file's location.
   - Generally easy to set up.
   - Can't be used for keys located within lists.
   - Does not include the value in the environment which is slightly more secure.
2. Using the `template` [file filter](../methods/files.md#file-filters) system which:
   - Loads the value from a file provided a template within the configuration itself making it easy to share.
   - Generally easy to set up but has a small learning curve.
   - Can be used anywhere in the configuration generally for any purpose.
   - Does not include the value in the environment which is slightly more secure.
3. Using the native [Environment](../methods/environment.md) system which:
   - Loads the value from the environment variable itself
   - Generally easy to set up.
   - Can't be used keys located within lists.
   - Does include the value in the environment which is slightly less secure.

## Template Example

This explains option 2 in the context of using it specifically for secret values. For more information on templating
see the [Reference Guide](../../reference/guides/templating.md).

### Single-Line Value

This example shows how to do a single-line value. The single quotes are only relevant if the value is a string and can
be excluded for other value types.

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    hmac_secret: '{{ secret "/config/secrets/absolute/path/to/hmac_secret" }}'
```

Alternatively you can use the special `m` variants of the `indent` and `squote` functions to automatically adjust the
layout depending on if the file has multiple lines, [msquote] will automatically single quote the value if it's not
multiple lines, see [Multi-Line Value](#multi-line-value) for more information on [mindent].

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    hmac_secret: {{ secret "/config/secrets/absolute/path/to/hmac_secret" | mindent 10 "|" | msquote }}
```

### Multi-Line Value

This example shows how to do a multi-line value. QuotiThng is not possible in this scenario as such it's excluded.

It's important to note the use of [mindent]:

1. The value of `10` indicates the value should be indented with 10 spaces:
   - You will need to adjust the indent depending on the context. The indent should be an additional indentation level
     (in this case 2 spaces) than the start of the key name. In this case the `jwks` key name `key` is indented exactly
     8 characters, so the value `10` is correct.
2. The value of `|` indicates what multiline prefix to use.

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    jwks:
      - key: {{ secret "/config/secrets/absolute/path/to/jwks/rsa.2048.pem" | mindent 10 "|" | msquote }}
```

[mindent]: ../../reference/guides/templating.md#mindent
[msquote]: ../../reference/guides/templating.md#msquote

---

<!-- source: configuration/second-factor/_index.md -->

# Second Factor

---

<!-- source: configuration/second-factor/duo.md -->

# Duo / Mobile Push

Authelia supports mobile push notifications relying on [Duo].

Follow the instructions in the dedicated [documentation](../../overview/authentication/push-notification/index.md) for
instructions on how to set up push notifications in Authelia.

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
The configuration options in the following sections are noted as required. They are however only required when
you have this section defined. i.e. if you don't wish to use the [Duo](https://duo.com/) push notifications, you can just not define this
section of the configuration.
{{< /callout >}}

## Configuration

{{< config-alert-example >}}

```yaml {title="configuration.yml"}
duo_api:
  disable: false
  hostname: 'api-123456789.{{< sitevar name="domain" nojs="example.com" >}}'
  integration_key: 'ABCDEF'
  secret_key: '1234567890abcdefghifjkl'
  enable_self_enrollment: false
```

## Options

This section describes the individual configuration options.

### Disable

{{< confkey type="boolean" default="false" required="no" >}}

Disables Duo. If the hostname, integration_key, and secret_key are all empty strings or undefined this is automatically
true.

### hostname

{{< confkey type="string" required="yes" >}}

The [Duo] API hostname. This is provided in the [Duo] dashboard.

### integration_key

{{< confkey type="string" required="yes" >}}

The non-secret [Duo] integration key. Similar to a client identifier. This is provided in the [Duo] dashboard.

### secret_key

{{< confkey type="string" required="yes" secret="yes" >}}

The secret [Duo] key used to verify your application is valid. This is provided in the [Duo] dashboard.

### enable_self_enrollment

{{< confkey type="boolean" default="false" required="no" >}}

Enables [Duo] device self-enrollment from within the Authelia portal.

[Duo]: https://duo.com/

---

<!-- source: configuration/second-factor/introduction.md -->

# Second Factor

## One Time Password

Authelia supports configuring [Time-based One-Time Password](time-based-one-time-password.md)'s.

## Security Key

Authelia supports configuring [WebAuthn](webauthn.md) Security Keys.

## Mobile Push

Authelia supports configuring [Duo](duo.md) to provide a mobile push service.

---

<!-- source: configuration/second-factor/time-based-one-time-password.md -->

# Time-based One-Time Password

The OTP method _Authelia_ uses is the Time-Based One-Time Password Algorithm (TOTP) [RFC6238] which is an extension of
HMAC-Based One-Time Password Algorithm (HOTP) [RFC4226].

You have the option to tune the settings of the TOTP generation, and you can see a full example of TOTP configuration
below, as well as sections describing them.

Keep in mind the default settings are chosen for compatibility. Many applications do not support digits other than 6,
and many only support SHA1.

## Configuration

{{< config-alert-example >}}

```yaml {title="configuration.yml"}
totp:
  disable: false
  issuer: 'authelia.com'
  algorithm: 'sha1'
  digits: 6
  period: 30
  skew: 1
  secret_size: 32
  allowed_algorithms:
    - 'SHA1'
  allowed_digits:
    - 6
  allowed_periods:
    - 30
  disable_reuse_security_policy: false
```

## Options

This section describes the individual configuration options.

### disable

{{< confkey type="boolean" default="false" required="no" >}}

This disables One-Time Password (TOTP) if set to true.

### issuer

{{< confkey type="string" default="Authelia" required="no" >}}

Applications generating Time-based One-Time Passwords usually display an issuer to
differentiate applications registered by the user.

Authelia allows customization of the issuer to differentiate the entry created
by Authelia from others.

### algorithm

{{< confkey type="string" default="sha1" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Many TOTP applications do not support this option. It is strongly advised you find out which
applications your users use and test them before changing this option. It is insufficient to test that the application
can add the key, it must also authenticate with Authelia as some applications silently ignore these options. See the
[Reference Guide](../../reference/integrations/time-based-one-time-password-apps.md) for tested applications.
{{< /callout >}}

[Bitwarden]: https://bitwarden.com/

The algorithm used for the TOTP key.

Possible Values (case-insensitive):

- `sha1`
- `sha256`
- `sha512`

Changing this value only affects newly registered TOTP keys. See the [Registration](#registration) section for more
information.

### digits

{{< confkey type="integer" default="6" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Some TOTP applications do not support this option. It is strongly advised you find out which
applications your users use and test them before changing this option. It is insufficient to test that the application
can add the key, it must also authenticate with Authelia as some applications silently ignore these options. See the
[Reference Guide](../../reference/integrations/time-based-one-time-password-apps.md) for tested applications.
{{< /callout >}}

The number of digits a user needs to input to perform authentication. It's generally not recommended for this to be
altered as many TOTP applications do not support anything other than 6. What's worse is some TOTP applications allow
you to add the key, but do not use the correct number of digits specified by the key.

The valid values are `6` or `8`.

Changing this value only affects newly registered TOTP keys. See the [Registration](#registration) section for more
information.

### period

{{< confkey type="integer" default="30" required="no" >}}

The period of time in seconds between key rotations or the time element of TOTP. Please see the
[input validation](#input-validation) section for how this option and the [skew](#skew) option interact with each other.

It is recommended to keep this value set to 30, the minimum is 15.

Changing this value only affects newly registered TOTP keys. See the [Registration](#registration) section for more
information.

### skew

{{< confkey type="integer" default="1" required="no" >}}

The number of Time-based One-Time Passwords either side of the current valid Time-based One-Time Password that should
also be considered valid. The default of 1 results in 3 Time-based One-Time Passwords valid. A setting of 2 would result
in 5. With the default period of 30 this would result in 90 and 150 seconds of valid Time-based One-Time Passwords
respectively. Please see the [input validation](#input-validation) section for how this option and the [period](#period)
option interact with each other.

Changing this value affects all TOTP validations, not just newly registered ones.

### secret_size

{{< confkey type="integer" default="32" required="no" >}}

The length in bytes of generated shared secrets. The minimum is 20 (or 160 bits), and the default is 32 (or 256 bits).
In most use cases 32 is sufficient. Though some authenticators may have issues with more than the minimum. Our minimum
is the recommended value in [RFC4226], though technically according to the specification 16 bytes (or 128 bits) is the
minimum.

### allowed_algorithms

{{< confkey type="list(integer)" default="SHA1" required="no" >}}

Similar to [algorithm](#algorithm) with the same restrictions except this option allows users to pick from this list.
This list will always contain the value configured in the [algorithm](#algorithm) option.

### allowed_digits

{{< confkey type="list(string)" default="6" required="no" >}}

Similar to [digits](#digits) with the same restrictions except this option allows users to pick from this list. This
list will always contain the value configured in the [digits](#digits) option.

### allowed_periods

{{< confkey type="list(integer)" default="30" required="no" >}}

Similar to [period](#period) with the same restrictions except this option allows users to pick from this list. This
list will always contain the value configured in the [period](#period) option.

### disable_reuse_security_policy

{{< confkey type="boolean" default="false" required="no" >}}

Disables the policy which prevents reuse of a Time-based One-Time Password codes. This is an additional security measure
which prevents codes from being replayed. This should only affect codes which are used within the validity period more
than once.

## Registration

When users register their TOTP device for the first time, the current [issuer](#issuer), [algorithm](#algorithm), and
[period](#period) are used to generate the TOTP link and QR code. These values are saved to the database for future
validations.

This means if the configuration options are changed, users will not need to regenerate their keys. This functionality
takes effect from 4.33.0 onwards, previously the effect was the keys would just fail to validate. If you'd like to force
users to register a new device, you can delete the old device for a particular user by using the
`authelia storage user totp delete <username>` command regardless of if you change the settings or not.

## Input Validation

The period and skew configuration parameters affect each other. The default values are a period of 30 and a skew of 1.
It is highly recommended you do not change these unless you wish to set skew to 0.

These options affect security by changing the length of time a Time-based One-Time Password is valid for. The formula to
calculate the effective validity period is `period + (period * skew * 2)`. For example period 30 and skew 1 would result
in 90 seconds of validity, and period 30 and skew 2 would result in 150 seconds of validity.

## System time accuracy

It's important to note that if the system time is not accurate enough then clients will seemingly not generate valid
passwords for TOTP. Conversely this is the same when the client time is not accurate enough. This is due to the
Time-based One-Time Passwords being time-based.

Authelia by default checks the system time against an [NTP server](../miscellaneous/ntp.md) on startup. This helps to
prevent a time synchronization issue on the server being an issue. There is however no effective and reliable way to
check the clients.

## Encryption

The TOTP secret is [encrypted](../storage/introduction.md#encryption_key) in the database in version 4.33.0 and above.
This is so a user having access to only the database cannot easily compromise your two-factor authentication method.

This may be inconvenient for some users who wish to export TOTP keys from Authelia to other services. As such there is
a command specifically for exporting TOTP configurations from the database. These commands require the configuration or
at least a minimal configuration that has the storage backend connection details and the encryption key.

See the [CLI Documentation](../../reference/cli/authelia/authelia_storage_user_totp_export.md) for methods to perform
exports.

[RFC4226]: https://datatracker.ietf.org/doc/html/rfc4226
[RFC6238]: https://datatracker.ietf.org/doc/html/rfc6238

---

<!-- source: configuration/second-factor/webauthn.md -->

# WebAuthn

## Configuration

{{< config-alert-example >}}

```yaml {title="configuration.yml"}
webauthn:
  disable: false
  enable_passkey_login: false
  display_name: 'Authelia'
  attestation_conveyance_preference: 'indirect'
  timeout: '60 seconds'
  filtering:
    permitted_aaguids: []
    prohibited_aaguids: []
    prohibit_backup_eligibility: false
  selection_criteria:
    attachment: ''
    discoverability: 'preferred'
    user_verification: 'preferred'
  metadata:
    enabled: false
    cache_policy: strict
    validate_trust_anchor: true
    validate_entry: true
    validate_entry_permit_zero_aaguid: false
    validate_status: true
    validate_status_permitted: []
    validate_status_prohibited:
      - 'REVOKED'
      - 'USER_KEY_PHYSICAL_COMPROMISE'
      - 'USER_KEY_REMOTE_COMPROMISE'
      - 'USER_VERIFICATION_BYPASS'
      - 'ATTESTATION_KEY_COMPROMISE'
```

## Options

This section describes the individual configuration options.

### disable

{{< confkey type="boolean" default="false" required="no" >}}

This disables WebAuthn if set to true.

### enable_passkey_login

{{< confkey type="boolean" default="false" required="no" >}}

Enables login via a Passkey instead of a username and password. This login only counts as a single factor. The user will
be prompted for their password by default if the request requires multi-factor authentication.

Please see the note about how this operates in relation to [remember_me](../session/introduction.md#remember_me-1)

### experimental_enable_passkey_uv_two_factors

{{< confkey type="boolean" default="false" required="no" >}}

{{< callout context="danger" title="Stability and Security Notice" icon="outline/alert-octagon" >}}
This option is not considered supported. It is completely experimental and will be replaced by
[custom policies](../../roadmap/active/granular-authorization.md#custom-policy-flows) that can be defined in the access
control section and allow deterministic results for authentication. This is in an effort to properly support
Authentication Method Reference Values for authentication flows. The likely versions this will release in will be
detailed in the [roadmap item](../../roadmap/active/granular-authorization.md#custom-policy-flows) (specifically at the
time we add the flow to replace this) that this option will cause a startup failure.
{{< /callout >}}

This option allows for authenticators that enforce user verification (PIN entry, biometric proof, etc) and reports they
have performed user verification, to satisfy the `two_factor` policy for access control rules.

### experimental_enable_passkey_upgrade

{{< confkey type="boolean" default="false" required="no" >}}

{{< callout context="danger" title="Stability Notice" icon="outline/alert-octagon" >}}
This option is not considered supported. It is completely experimental and will be removed in the future. It will either
become a deliberate flow within the UI, be automatic, or be entirely removed.
{{< /callout >}}

Some authenticators or browsers have issues with reporting if a WebAuthn credential is actually a Passkey or not. The
relevant specifications instruct implementers to assume they are not a Passkey in this instance. However this presents
some user frustration. This option attempts to alleviate some of that frustration.

When true this will attempt to automatically upgrade a WebAuthn credential to a Passkey when the browser or
authenticator does not report a newly registered WebAuthn credential to be a Passkey.

### display_name

{{< confkey type="string" default="Authelia" required="no" >}}

Sets the display name which is sent to the client to be displayed. It's up to individual browsers and potentially
individual operating systems if and how they display this information.

See the [W3C WebAuthn Documentation](https://www.w3.org/TR/webauthn-2/#dom-publickeycredentialentity-name) for more
information.

### attestation_conveyance_preference

{{< confkey type="string" default="indirect" required="no" >}}

Sets the conveyance preference. Conveyancing allows collection of attestation statements about the authenticator such as
the AAGUID. The AAGUID indicates the model of the authenticator.

See the [W3C WebAuthn Documentation](https://www.w3.org/TR/webauthn-2/#enum-attestation-convey) for more information.

Available Options:

|  Value   |                                                                  Description                                                                  |
| :------: | :-------------------------------------------------------------------------------------------------------------------------------------------: |
|   none   |                                           The client will be instructed not to perform conveyancing                                           |
| indirect | The client will be instructed to perform conveyancing but the client can choose how to do this including using a third party anonymization CA |
|  direct  |           The client will be instructed to perform conveyancing with an attestation statement directly signed by the authenticator            |

### timeout

{{< confkey type="string,integer" syntax="duration" default="60 seconds" required="no" >}}

This adjusts the requested timeout for a WebAuthn interaction.

### filtering

This section configures various filtering options during registration.

#### permitted_aaguids

{{< confkey type="list(string)" syntax="uuid" required="no" >}}

A list of Authenticator Attestation GUID's that are the only ones allowed to be registered. Useful if you have a company
policy that requires certain authenticators. Mutually exclusive with [prohibited_aaguids](#prohibited_aaguids).

#### prohibited_aaguids

{{< confkey type="list(string)" syntax="uuid" required="no" >}}

A list of Authenticator Attestation GUID's that users will not be able to register. Useful if company policy prevents
certain authenticators. Mutually exclusive with [permitted_aaguids](#permitted_aaguids).

#### prohibit_backup_eligibility

{{< confkey type="boolean" default="false" required="no" >}}

Setting this value to true will ensure Authenticators which can export credentials will not be able to register. This
will likely prevent synchronized credentials from being registered.

### selection_criteria

The selection criteria options set preferences for selecting a suitable authenticator.

#### attachment

{{< confkey type="string" default="" required="no" >}}

Sets the attachment preference for newly created credentials.

Available Options:

|     Value      |                                           Description                                           |
| :------------: | :---------------------------------------------------------------------------------------------: |
|    _empty_     | The Authenticators that are available will be shown and the user can pick the specific criteria |
| cross-platform |     Authenticators that can move from one system to another such as physical security keys      |
|    platform    |        Authenticators that are part of the platform such as Windows Hello, AppleID, etc         |

#### discoverability

{{< confkey type="string" default="preferred" required="no" >}}

Sets the discoverability preference. May affect the creation of Passkeys.

|    Value    |                             Description                             |
| :---------: | :-----------------------------------------------------------------: |
| discouraged |                     Prefers no discoverability                      |
|  preferred  | Prefers discoverability and will not error if it's not discoverable |
|  required   |   Requires discoverability and may error if it's not discoverable   |

#### user_verification

{{< confkey type="string" default="preferred" required="no" >}}

Sets the user verification preference.

See the [W3C WebAuthn Documentation](https://www.w3.org/TR/webauthn-2/#enum-userVerificationRequirement) for more information.

Available Options:

|    Value    |                                                  Description                                                  |
| :---------: | :-----------------------------------------------------------------------------------------------------------: |
| discouraged |                       The client will be discouraged from asking for user verification                        |
|  preferred  |          The client if compliant will ask the user for verification if the authenticator supports it          |
|  required   | The client will ask the user for verification or will fail if the authenticator does not support verification |

### metadata

Configures the metadata service which is used to check the authenticity of authenticators. Useful if company policy
requires only conformant authenticators.

See the [reference guide](../../reference/guides/webauthn.md#recommended-configurations) for the recommended
configuration.

#### enabled

{{< confkey type="boolean" default="false" required="no" >}}

Enables metadata service validation of authenticators and credentials. This requires the download of the metadata
service blob which will utilize about 5MB of data in your configured [storage](../storage/introduction.md) backend.

By default to prevent breaking changes this value is false. It's recommended however users take the time to configure
it now that it's available.

#### cache_policy

{{< confkey type="string" default="strict" required="no" >}}

Changes the mode by which the metadata service cache operates. The options are `strict` and `relaxed`. The `strict`
policy will try to download a fresh copy at startup and will error if this is not possible. The `relaxed` policy
will still try to download a fresh copy at startup, however provided there is a cached version of the metadata service
data and it's not expired, it will just log an error if the metadata service returns a `429 Too Many Requests` status
code.

#### validate_trust_anchor

{{< confkey type="boolean" default="true" required="no" >}}

Enables validation of the attestation certificate against the Certificate Authority certificate in the validated MDS3
blob. It's recommended this value is always the default value.

#### validate_entry

{{< confkey type="boolean" default="true" required="no" >}}

Enables validation that an entry exists for the authenticator in the MDS3 blob. It's recommended that this option is
the default value, however this may exclude some authenticators which **_DO NOT_** have FIDO compliance certification or
have otherwise not registered with the MDS3. The recommendation is based on the fact that the authenticity of a
particular authenticator cannot be validated without this.

#### validate_entry_permit_zero_aaguid

{{< confkey type="boolean" default="false" required="no" >}}

Allows authenticators which have provided an empty Authenticator Attestation GUID. This may be required for certain
authenticators which **_DO NOT_** have FIDO compliance certification.

#### validate_status

{{< confkey type="boolean" default="true" required="no" >}}

Enables validation of the attestation entry statuses. There is generally never a reason to disable this as the
authenticators excluded by default are likely compromised.

#### validate_status_permitted

{{< confkey type="list(string)" required="no" >}}

A list of exclusively required statuses for an authenticator to pass validation. See the
[reference guide](../../reference/guides/webauthn.md#metadata-status) for information on valid values.

#### validate_status_prohibited

{{< confkey type="list(string)" required="no" >}}

A list of authenticator statuses which for an authenticator that are prohibited from being registered. See the
[reference guide](../../reference/guides/webauthn.md#metadata-status) for information on valid values. It's strongly
recommended not changing the default value.

The default configuration for this option is as per the [Configuration](#configuration) example above.

## Frequently Asked Questions

See the [Security Key FAQ](../../overview/authentication/security-key/index.md#frequently-asked-questions) for the FAQ.

---

<!-- source: configuration/security/_index.md -->

# Security

---

<!-- source: configuration/security/access-control.md -->

# Access Control

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
This section does not apply to OpenID Connect 1.0. See the [Frequently Asked Questions](../../integration/openid-connect/frequently-asked-questions.md#why-doesnt-the-access-control-configuration-work-with-openid-connect-10) for more
information.
{{< /callout >}}

## Variables

Some of the values within this page can automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

## Configuration

{{< config-alert-example >}}

```yaml {title="configuration.yml"}
access_control:
  default_policy: 'deny'
  rules:
    - domain: 'private.{{< sitevar name="domain" nojs="example.com" >}}'
      domain_regex: '^(\d+\-)?priv-img\.{{< sitevar name="domain" format="regex" nojs="example\.com" >}}$'
      policy: 'one_factor'
      networks:
        - 'internal'
        - '1.1.1.1'
      subject:
        - ['user:adam']
        - ['user:fred']
        - ['group:admins']
      methods:
        - 'GET'
        - 'HEAD'
      resources:
        - '/api([/?].*)?$'
      query:
        - - operator: 'present'
            key: 'secure'
          - operator: 'absent'
            key: 'insecure'
        - - operator: 'pattern'
            key: 'token'
            value: '^(abc123|zyx789)$'
          - operator: 'not pattern'
            key: 'random'
            value: '^(1|2)$'
```

## Options

This section describes the individual configuration options.

### default_policy

{{< confkey type="string" default="deny" required="no" >}}

The default [policy](#policies) defines the policy applied if no [rules](#rules) section apply to the information known
about the request. It is recommended that this is configured to [deny] for security reasons. Sites which you do
not wish to secure at all with Authelia should not be configured in your reverse proxy to perform authentication with
Authelia at all for performance reasons.

See the [policies] section for more information.

### rules

{{< confkey type="list" required="no" >}}

The rules have many configuration options. A rule matches when all criteria of the rule match the request excluding the
[policy] which is the [policy](#policies) applied to the request.

A rule defines two primary things:

- the policy applied when all criteria match
- the matching criteria of the request presented to the reverse proxy

The criteria is broken into several parts:

- [domain]: domain or list of domains targeted by the request.
- [domain_regex]: regex form of [domain].
- [resources]: pattern or list of patterns that the path should match.
- [subject]: the user or group of users to define the policy for.
- [networks]: the network addresses, ranges (CIDR notation) or groups from where the request originates.
- [methods]: the http methods used in the request.

A rule is matched when all criteria of the rule match. Rules are evaluated in sequential order as per
[Rule Matching Concept 1]. It's _**strongly recommended**_ that individuals read the [Rule Matching](#rule-matching)
section.

[rules]: #rules

#### domain

{{< confkey type="list(string)" required="yes" >}}

_**Required:** This criteria and/or the [domain_regex] criteria are required._

This criteria matches the domain name and has two methods of configuration, either as a single string or as a list of
strings. When it's a list of strings the rule matches when **any** of the domains in the list match the request domain.
When used in conjunction with [domain_regex] the rule will match when either the [domain] or the [domain_regex] criteria
matches.

Rules may start with a few different wildcards:

- The standard wildcard is `*.`, which when in front of a domain means that any subdomain is effectively a match. For
  example `*.{{< sitevar name="domain" nojs="example.com" >}}` would match `abc.{{< sitevar name="domain" nojs="example.com" >}}` and `secure.{{< sitevar name="domain" nojs="example.com" >}}`.
  When using a wildcard like this the string **must** be quoted like `'*.{{< sitevar name="domain" nojs="example.com" >}}'`.
- There previously were user and group wildcards (`{user}.` and `{group}.`) which are officially deprecated as the
  [domain_regex] criteria completely replaces the functionality in a much more useful way. For backwards compatibility
  these old wildcards remain functional as they're automatically translated into the equivalent [domain_regex]; only
  specific invalid combinations (such as a `bypass` policy used together with one of these wildcards) are rejected during
  validation. It's strongly recommended to migrate to [domain_regex] instead.

  The translated patterns only match characters which are valid in a hostname, i.e. letters, digits, and the hyphen. The
  `{user}.` wildcard matches one or more labels as a username is permitted to contain periods, whereas the `{group}.`
  wildcard matches a single label. Users and groups containing any other character, such as an underscore, are not
  matched by these wildcards; use the [domain_regex] criteria with a `User` or `Group` named group if you need to match
  them.

Domains in this section must be the domain configured in the [session](../session/introduction.md#domain) configuration
or subdomains of that domain. This is because a website can only write cookies for a domain it is part of. It is
theoretically possible for us to do this with multiple domains however we would have to be security conscious in our
implementation, and it is not currently a priority.

[domain]: #domain

##### Examples

_Single domain of `*.{{< sitevar name="domain" nojs="example.com" >}}` matched. All rules in this list are effectively the same rule just expressed in
different ways._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: '*.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'bypass'
    - domain:
        - '*.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'bypass'
```

_Multiple domains matched. These rules will match either `apple.{{< sitevar name="domain" nojs="example.com" >}}` or `banana.{{< sitevar name="domain" nojs="example.com" >}}`. All rules in this
list are effectively the same rule just expressed in different ways._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: ['apple.{{< sitevar name="domain" nojs="example.com" >}}', 'banana.{{< sitevar name="domain" nojs="example.com" >}}']
      policy: 'bypass'
    - domain:
        - 'apple.{{< sitevar name="domain" nojs="example.com" >}}'
        - 'banana.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'bypass'
```

_Multiple domains matched either via a static domain or via a [domain_regex]. This rule will match
either `apple.{{< sitevar name="domain" nojs="example.com" >}}`, `pub-data.{{< sitevar name="domain" nojs="example.com" >}}`, or `img-data.{{< sitevar name="domain" nojs="example.com" >}}`._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: 'apple.{{< sitevar name="domain" nojs="example.com" >}}'
      domain_regex: '^(pub|img)-data\.{{< sitevar name="domain" format="regex" nojs="example\.com" >}}$'
      policy: 'bypass'
```

#### domain_regex

{{< confkey type="list(string)" required="yes" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
If you intend to use this criteria with a bypass rule please read [Rule Matching Concept 2](#rule-matching-concept-2-subject-criteria-requires-authentication).
{{< /callout >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
To utilize regex you must escape it properly. See
[regular expressions](../prologue/common.md#regular-expressions) for more information.
{{< /callout >}}

_**Required:** This criteria and/or the [domain] criteria are required._

This criteria matches the domain name and has two methods of configuration, either as a single string or as a list of
strings. When it's a list of strings the rule matches when **any** of the domains in the list match the request domain.
When used in conjunction with [domain] the rule will match when either the [domain] or the [domain_regex] criteria matches.

In addition to standard regex patterns this criteria can match some [Named Regex Groups].

[domain_regex]: #domain_regex

##### Examples

_An advanced multiple domain regex example with user/group matching. This will match the user `john` in the groups
`example` and `example1`, when the request is made to `user-john.{{< sitevar name="domain" nojs="example.com" >}}`,
`group-example.{{< sitevar name="domain" nojs="example.com" >}}`, or `group-example1.{{< sitevar name="domain" nojs="example.com" >}}`, it would not match when the
request is made to `user-fred.{{< sitevar name="domain" nojs="example.com" >}}` or `group-admin.{{< sitevar name="domain" nojs="example.com" >}}`._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain_regex:
        - '^user-(?P<User>\w+)\.{{< sitevar name="domain" format="regex" nojs="example\.com" >}}$'
        - '^group-(?P<Group>\w+)\.{{< sitevar name="domain" format="regex" nojs="example\.com" >}}$'
      policy: 'one_factor'
```

_Multiple domains example, one with a static domain and one with a regex domain. This will match requests to
`protected.{{< sitevar name="domain" nojs="example.com" >}}`, `img-private.{{< sitevar name="domain" nojs="example.com" >}}`, or `data-private.{{< sitevar name="domain" nojs="example.com" >}}`._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: 'protected.{{< sitevar name="domain" nojs="example.com" >}}'
      domain_regex: '^(img|data)-private\.{{< sitevar name="domain" format="regex" nojs="example\.com" >}}'
      policy: 'one_factor'
```

#### policy

{{< confkey type="string" required="yes" >}}

The specific [policy](#policies) to apply to the selected rule. This is not criteria for a match, this is the action to
take when a match is made.

[policy]: #policy

#### subject

{{< confkey type="list(list(string))" required="no" >}}

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This rule criteria **may not** be used for the [bypass](#bypass) policy the minimum required authentication level to
identify the subject is [one_factor](#one_factor). See [Rule Matching Concept 2](#rule-matching-concept-2-subject-criteria-requires-authentication) for more information.
{{< /callout >}}

This criteria matches identifying characteristics about the subject. Currently this is either user or groups the user
belongs to. This allows you to effectively control exactly what each user is authorized to access or to specifically
require two-factor authentication to specific users. Subjects must be prefixed with the following prefixes to
specifically match a specific part of a subject.

|   Subject Type   |      Prefix      |                                                                  Description                                                                   |
| :--------------: | :--------------: | :--------------------------------------------------------------------------------------------------------------------------------------------: |
|       User       |     `user:`      |                                                        Matches the username of a user.                                                         |
|      Group       |     `group:`     |                                                Matches if the user has a group with this name.                                                 |
| OAuth 2.0 Client | `oauth2:client:` | Matches if the request has been authorized via a token issued by a client with the specified id utilizing the `client_credentials` grant type. |

The format of this rule is unique in as much as it is a list of lists. The logic behind this format is to allow for both
`OR` and `AND` logic. The first level of the list defines the `OR` logic, and the second level defines the `AND` logic.
Additionally each level of these lists does not have to be explicitly defined.

[subject]: #subject

##### Examples

_Matches when the user has the username `john`, **or** the user is in the groups `admin` **and** `app-name`, **or** the
user is in the group `super-admin`. All rules in this list are effectively the same rule just expressed in different
ways._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: '{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'two_factor'
      subject:
        - 'user:john'
        - ['group:admin', 'group:app-name']
        - 'group:super-admin'
    - domain: '{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'two_factor'
      subject:
        - ['user:john']
        - ['group:admin', 'group:app-name']
        - ['group:super-admin']
```

_Matches when the user is in the `super-admin` group. All rules in this list are effectively the same rule just
expressed in different ways._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: '{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'one_factor'
      subject: 'group:super-admin'
    - domain: '{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'one_factor'
      subject:
        - 'group:super-admin'
    - domain: '{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'one_factor'
      subject:
        - ['group:super-admin']
```

#### methods

{{< confkey type="list(string)" required="no" >}}

This criteria matches the HTTP request method. This is primarily useful when trying to bypass authentication for specific
request types when those requests would prevent essential or public operation of the website. An example is when you
need to do CORS preflight requests you could apply the `bypass` policy to `OPTIONS` requests.

It's important to note that Authelia cannot preserve request data when redirecting the user. For example if the user had
permission to do GET requests, their authentication level was `one_factor`, and POST requests required them to do
`two_factor` authentication, they would lose the form data. Additionally it is sometimes not possible to redirect users
who have done requests other than HEAD or GET which means the user experience may suffer. These are the reasons it's
only recommended to use this to increase security where essential and for CORS preflight.

The accepted and valid methods for this configuration option are those specified in well known RFCs. The RFCs and the
relevant methods are listed in this table:

|    RFC    |                        Methods                        |                     Additional Documentation                     |
| :-------: | :---------------------------------------------------: | :--------------------------------------------------------------: |
| [RFC7231] | GET, HEAD, POST, PUT, DELETE, CONNECT, OPTIONS, TRACE | [MDN](https://developer.mozilla.org/en-US/docs/Web/HTTP/Methods) |
| [RFC5789] |                         PATCH                         | [MDN](https://developer.mozilla.org/en-US/docs/Web/HTTP/Methods) |
| [RFC4918] | PROPFIND, PROPPATCH, MKCOL, COPY, MOVE, LOCK, UNLOCK  |                                                                  |

[methods]: #methods

##### Examples

_Bypass `OPTIONS` requests to the `{{< sitevar name="domain" nojs="example.com" >}}` domain._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: '{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'bypass'
      methods:
        - 'OPTIONS'
```

#### networks

{{< confkey type="list(string)" syntax="network" required="no" >}}

These criteria consist of a list of values which can be an IP Address, network address range in CIDR notation, or a named
[Network Definition](../definitions/network.md). It matches against the first address in the `X-Forwarded-For` header,
or if there are none it will fall back to the IP address of the packet TCP source IP address. For this reason, it's
important for you to configure the proxy server correctly to accurately match requests with these criteria.
_**Note:** you may combine CIDR networks with the alias rules as you please._

The main use case for this criteria is adjust the security requirements of a resource based on the location of a user.
You can theoretically consider a specific network to be one of the factors involved in authentication, you can deny
specific networks, etc.

For example if you have an application exposed on both the local networks and the external networks, you are able to
distinguish between those requests and apply differing policies to each. Either denying access when the user is on the
external networks and allowing specific external clients to access it as well as internal clients, or by requiring less
privileges when a user is on the local networks.

There are a large number of scenarios regarding networks and the order of the rules. This provides a lot of flexibility
for administrators to tune the security to their specific needs if desired.

[networks]: #networks

##### Examples

_Require [two_factor](#two_factor) for all clients other than internal clients and `112.134.145.167`. The first two
rules in this list are effectively the same rule just expressed in different ways._

```yaml {title="configuration.yml"}
definitions:
  network:
    internal:
      - '10.0.0.0/8'
      - '172.16.0.0/12'
      - '192.168.0.0/18'
access_control:
  default_policy: 'two_factor'
  rules:
    - domain: 'secure.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'one_factor'
      networks:
        - '10.0.0.0/8'
        - '172.16.0.0/12'
        - '192.168.0.0/18'
        - '112.134.145.167/32'
    - domain: 'secure.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'one_factor'
      networks:
        - 'internal'
        - '112.134.145.167/32'
    - domain: 'secure.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'two_factor'
```

#### resources

{{< confkey type="list(string)" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
To utilize regex you must escape it properly. See
[regular expressions](../prologue/common.md#regular-expressions) for more information.
{{< /callout >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
This rule treats the path as case-sensitive as per the HTTP specification. It is important that you validate that the
proxy and the application handle the path case-sensitively too. See the [Case Sensitivity](#case-sensitivity) section
for more information.
{{< /callout >}}

This criteria matches the path and query of the request using regular expressions. The rule is expressed as a list of
strings. If any one of the regular expressions in the list matches the request it's considered a match. A useful tool
for debugging these regular expressions is called [Regex 101](https://regex101.com/) (ensure you pick the `Golang`
option).

Users should familiarize themselves with the various considerations of [Regular Expressions](#regular-expressions)
before configuring this criteria.

In addition to standard regular expression patterns this criteria can match some [Named Regex Groups](#named-regex-groups).

[resources]: #resources

##### Examples

_Applies the [bypass](#bypass) policy when the domain is `app.{{< sitevar name="domain" nojs="example.com" >}}` and the
URL is `/api`, or starts with either `/api/` or `/api?`, we recommend using the `([/?].*)?$` suffix to match the
trailing slash as well as the query string rather than just using `.*` as this can allow unintended paths to match._

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: 'app.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'bypass'
      resources:
        - '^/api([/?].*)?$'
```

#### query

{{< confkey type="list(list(object))" required="no" >}}

The query criteria is an advanced criteria which can allow configuration of rules that match specific query argument
keys against various rules. It's recommended to use [resources](#resources) rules instead for basic needs.

The format of this rule is unique in as much as it is a list of lists. The logic behind this format is to allow for both
`OR` and `AND` logic. The first level of the list defines the `OR` logic, and the second level defines the `AND` logic.
Additionally each level of these lists does not have to be explicitly defined.

##### key

{{< confkey type="string" required="yes" >}}

The query argument key to check.

##### value

{{< confkey type="string" required="situational" >}}

The value to match against. This is required unless the operator is `absent` or `present`. It's recommended this value
is always quoted as per the examples.

##### operator

{{< confkey type="string" required="situational" >}}

The rule operator for this rule. Valid operators can be found in the
[Rule Operators](../../reference/guides/rule-operators.md#operators) reference guide.

If [key](#key) and [value](#value) are specified this defaults to `equal`, otherwise if [key](#key) is specified it
defaults to `present`.

##### Examples

```yaml {title="configuration.yml"}
access_control:
  rules:
    - domain: 'app.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'bypass'
      query:
        - - operator: 'present'
            key: 'secure'
          - operator: 'absent'
            key: 'insecure'
        - - operator: 'pattern'
            key: 'token'
            value: '^(abc123|zyx789)$'
          - operator: 'not pattern'
            key: 'random'
            value: '^(1|2)$'
```

## Policies

The policy of the first matching rule in the configured list decides the policy applied to the request, if no rule
matches the request the [default_policy](#default_policy) is applied.

[policies]: #policies

### deny

This is the policy applied by default, and is what we recommend as the default policy for all installs. Its effect
is literally to deny the user access to the resource. Additionally you can use this policy to conditionally deny
access in desired situations. Examples include denying access to an API that has no authentication mechanism built in.

[deny]: #deny

### bypass

This policy skips all authentication and allows anyone to use the resource. This policy is not available with a rule
that includes a [subject] restriction because the minimum authentication level required to obtain information
about the subject is [one_factor]. See [Rule Matching Concept 2] for more information.

[bypass]: #bypass

### one_factor

This policy requires the user at minimum complete 1FA successfully (username and password). This means if they have
performed 2FA then they will be allowed to access the resource.

[one_factor]: #one_factor

### two_factor

This policy requires the user to complete 2FA successfully. This is currently the highest level of authentication
policy available.

[two_factor]: #two_factor

## Rule Matching

There are two important concepts to understand when it comes to rule matching. This section covers these concepts.

You can easily evaluate if your access control rules section matches a given request, and why it doesn't match using the
[authelia access-control check-policy](../../reference/cli/authelia/authelia_access-control_check-policy.md) command.

### Rule Matching Concept 1: Sequential Order

Rules are matched in sequential order. The first entry in the list where all criteria match is the rule which is applied.
Some rule criteria additionally allow for a list of criteria, when one of these criteria in the list match a request that
criteria is considered a match for that specific rule.

This is particularly **important** for bypass rules. Bypass rules should generally appear near the top of the rules
list. However you need to carefully evaluate your rule list **in order** to see which rule matches a particular
scenario. A comprehensive understanding of how rules apply is also recommended.

For example the following rule will consider requests for either `{{< sitevar name="domain" nojs="example.com" >}}` or any subdomain of
`{{< sitevar name="domain" nojs="example.com" >}}` a match if they have a path of exactly `/api` or if they start with `/api/`. This means that
the second rule for `app.{{< sitevar name="domain" nojs="example.com" >}}` will not be considered if the request is to
`https://app.{{< sitevar name="domain" nojs="example.com" >}}/api` because the first rule is a match for that request.

```yaml {title="configuration.yml"}
- domain:
    - '{{< sitevar name="domain" nojs="example.com" >}}'
    - '*.{{< sitevar name="domain" nojs="example.com" >}}'
  policy: 'bypass'
  resources:
    - '^/api$'
    - '^/api/'
- domain:
    - 'app.{{< sitevar name="domain" nojs="example.com" >}}'
  policy: 'two_factor'
```

[Rule Matching Concept 1]: #rule-matching-concept-1-sequential-order

### Rule Matching Concept 2: Subject Criteria Requires Authentication

Rules that have subject reliant elements require authentication to determine if they match. Due to this these rules
must not be used with the [bypass] policy. The criteria which have subject reliant elements are:

- The [subject] criteria itself
- The [domain_regex] criteria when it contains the [Named Regex Groups].

In addition if the rule has a subject criteria but all other criteria match then the user will be immediately forwarded
for authentication if no prior rules match the request per [Rule Matching Concept 1]. This means if you have two
identical rules, and one of them has a subject based reliant criteria, and the other one is a [bypass] rule then the
[bypass] rule should generally come first.

[Rule Matching Concept 2]: #rule-matching-concept-2-subject-criteria-requires-authentication

## Regular Expressions

There are several important concepts to understand when it comes to regular expressions.

### Test Your Rules

It's important that you test your rules thoroughly before deploying them to production. It's recommended to use
[Regex 101](https://regex101.com/) to test your regular expressions, and to get advice about the specific way the rule
could be abused prior to using it.

### Escaping Special Characters

Regular Expressions use the `\` character to escape special characters or use special meta characters. It's important
that several characters are escaped when used to match literal strings. The most common special characters users should
make sure to escape are the period `.`, the asterisk `*`, the addition `+`, and the question mark `?`.

### Case Sensitivity

By default Authelia uses case-insensitive regular expressions in appropriate locations. This is different from the
default behavior of the Go standard library which is case-sensitive. This is achieved by prepending a `(?i)` to the
regular expression before parsing it. You can negate this behavior by adding `(?-i)` to the beginning of any regular
expression which explicitly disables case insensitivity.

The main area affected by this is currently:

- The [domain_regex](#domain_regex) criteria

The rationale behind this is that it hardens the security of the system by preventing users from incorrectly forming the
regular expression to match against.

We do not use case-insensitive regular expressions in the [resources](#resources) intentionally. This decision was
reviewed in 2026 as part of a defense-in-depth analysis and we believe it was the correct decision.

It should be noted that [RFC9110](https://www.rfc-editor.org/rfc/rfc9110.html#section-4.2.3) clearly states that only
the scheme and host components are case-insensitive and that every other component is case-sensitive. This is also
reflected in the [RFC3986](https://datatracker.ietf.org/doc/html/rfc3986#section-6.2.2.1) which mirrors this sentiment
more softly but still explicitly states that the path component is case-sensitive.

All regular expressions in Authelia can be modified to be case-insensitive by adding the `(?i)` to the beginning of the
regular expression and can be modified to be case-sensitive by adding the `(?-i)` to the beginning of the regular
expression. You can also adjust certain parts of the regular expression to match case-insensitively or case-sensitively
depending on your needs. Below is a table of examples of how to modify the case-sensitivity of a regular expression.

|       Description        |       Case-Sensitive       |     Case-Insensitive      |
| :----------------------: | :------------------------: | :-----------------------: |
| Adjust the whole pattern |   `(?-i)^/api([/?].*)?$`   |   `(?i)^/api([/?].*)?$`   |
| Adjust a single segment  |  `^/(?-i:api)([/?].*)?$`   |  `^/(?i:api)([/?].*)?$`   |
| Adjust multiple segments | `^/(?-i:api/v1)([/?].*)?$` | `^/(?i:api/v1)([/?].*)?$` |

#### Case Validation

While this decision is backed by the defense-in-depth analysis and the appropriate specifications, it is critically
important to note that a proxy or application may not respect the fact the path component is case-sensitive. As such
it's important to ensure that you test this and adjust the regular expressions accordingly.

For example if you have configured the `^/api([/?].*)?$` resources regular expression then you should validate that the
backend does not return a valid when you request a resource with a capitalized path i.e. `/API/example`.

Example configuration for testing (not to be used in production):

```yaml
access_control:
  rules:
    - domain: 'app.example.com'
      policy: 'one_factor'
      resources:
        - '^/api([/?].*)?$'
    - domain: 'app.example.com'
      policy: 'bypass'
```

Perform the check with credentials and the valid path:

```bash
curl -s -i -u "username:password" https://app.example.com/api/example
```

Output example below. Note the 200 status code indicating a successful response, and the body after the other headers.

```
HTTP/2 200
content-type: application/json; charset=utf-8
content-length: 15

{"status":"OK"}
```

Perform the check without credentials and the valid path:

```bash
curl -s -i https://app.example.com/api/example
```

Output example below. Note the 403 status code indicating a failed response. This may also be a 30x redirect depending
on the configuration.

```
HTTP/2 403
content-type: text/plain; charset=utf-8
content-length: 13

403 Forbidden
```

Perform the check without credentials and the invalid path:

```bash
curl -s -i https://app.example.com/API/example
```

At this point you should see a 404 in most situations. If you see a 200, validate the body of the response does not
match the response with the username and password above. If you see the same response then you need to adjust the
regular expression to match the path case-insensitively.

### Named Regex Groups

Some criteria allow matching named regex groups. These are the groups we accept:

| Group Name | Match Value | Match Type  |
| :--------: | :---------: | :---------: |
|    User    |  username   |   Equals    |
|   Group    |   groups    | Has (Equal) |

Named regex groups are represented with the syntax `(?P<User>\w+)` where `User` is the group name from the table above,
and `\w+` is the pattern for the area of the pattern that should be compared to the match value.

The match type `Equals` matches if the value extracted from the pattern is equal to the match value. The match type
`Has (Equal)` matches if the value extracted from the pattern is equal to one of the values in the match value (the
match value is a list/slice).

The regex groups are case-insensitive due to the fact that the regex groups are used in domain criteria and domain names
should not be compared in a case-sensitive way as per the [RFC4343](https://datatracker.ietf.org/doc/html/rfc4343)
abstract and [RFC3986 Section 3.2.2](https://datatracker.ietf.org/doc/html/rfc3986#section-3.2.2).

We do not currently apply any other normalization to usernames or groups when matching these groups. As such it's
generally _**not recommended**_ to use these patterns with usernames or groups which contain characters that are not
alphanumeric (including spaces).

[Named Regex Groups]: #named-regex-groups

## Detailed example

Here is a detailed example of an example access control section:

```yaml {title="configuration.yml"}
definitions:
  network:
    internal:
      - '10.10.0.0/16'
      - '192.168.2.0/24'
    vpn: '10.9.0.0/16'

access_control:
  default_policy: 'deny'
  rules:
    - domain: 'public.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'bypass'

    - domain: '*.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'bypass'
      methods:
        - 'OPTIONS'

    - domain: 'secure.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'one_factor'
      networks:
        - 'internal'
        - 'vpn'
        - '192.168.1.0/24'
        - '10.0.0.1'

    - domain:
      - 'secure.{{< sitevar name="domain" nojs="example.com" >}}'
      - 'private.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'two_factor'

    - domain: 'singlefactor.{{< sitevar name="domain" nojs="example.com" >}}'
      policy: 'one_factor'

    - domain: 'mx2.mail.{{< sitevar name="domain" nojs="example.com" >}}'
      subject: 'group:admins'
      policy: 'deny'

    - domain: '*.{{< sitevar name="domain" nojs="example.com" >}}'
      subject:
        - 'group:admins'
        - 'group:moderators'
      policy: 'two_factor'

    - domain: 'dev.{{< sitevar name="domain" nojs="example.com" >}}'
      resources:
      - '^/groups/dev([/?].*)?$'
      subject: 'group:dev'
      policy: 'two_factor'

    - domain: 'dev.{{< sitevar name="domain" nojs="example.com" >}}'
      resources:
      - '^/users/john([/?].*)?$'
      subject:
      - ['group:dev', 'user:john']
      - 'group:admins'
      policy: 'two_factor'
```

[RFC7231]: https://datatracker.ietf.org/doc/html/rfc7231
[RFC5789]: https://datatracker.ietf.org/doc/html/rfc5789
[RFC4918]: https://datatracker.ietf.org/doc/html/rfc4918

---

<!-- source: configuration/security/introduction.md -->

# Security

---

<!-- source: configuration/security/password-policy.md -->

# Password Policy

_Authelia_ allows administrators to configure an enforced password policy.

## Configuration

{{< config-alert-example >}}

```yaml {title="configuration.yml"}
password_policy:
  standard:
    enabled: false
    min_length: 8
    max_length: 0
    require_uppercase: false
    require_lowercase: false
    require_number: false
    require_special: false
  zxcvbn:
    enabled: false
    min_score: 3
```

## Options

This section describes the individual configuration options.

### standard

This section allows you to enable standard security policies.

#### enabled

{{< confkey type="boolean" default="false" required="no" >}}

Enables standard password policy.

#### min_length

{{< confkey type="integer" default="8" required="no" >}}

Determines the minimum allowed password length.

#### max_length

{{< confkey type="integer" default="0" required="no" >}}

Determines the maximum allowed password length.

#### require_uppercase

{{< confkey type="boolean" default="false" required="no" >}}

Indicates that at least one UPPERCASE letter must be provided as part of the password.

#### require_lowercase

{{< confkey type="boolean" default="false" required="no" >}}

Indicates that at least one lowercase letter must be provided as part of the password.

#### require_number

{{< confkey type="boolean" default="false" required="no" >}}

Indicates that at least one number must be provided as part of the password.

#### require_special

{{< confkey type="boolean" default="false" required="no" >}}

Indicates that at least one special character must be provided as part of the password.

### zxcvbn

This password policy enables advanced password strength metering, using [zxcvbn](https://github.com/dropbox/zxcvbn).

Note that this password policy do not restrict the user's entry it just gives the user feedback as to how strong their
password is.

#### enabled

{{< confkey type="boolean" default="false" required="no" >}}

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Only one password policy can be applied at a time.
{{< /callout >}}

Enables zxcvbn password policy.

#### min_score

{{< confkey type="integer" default="3" required="no" >}}

Configures the minimum zxcvbn score allowed for new passwords. There are 5 levels in the zxcvbn score system (taken from
[github.com/dropbox/zxcvbn](https://github.com/dropbox/zxcvbn#usage)):

- score 0: too guessable: risky password (guesses < 10^3)
- score 1: very guessable: protection from throttled online attacks (guesses < 10^6)
- score 2: somewhat guessable: protection from unthrottled online attacks. (guesses < 10^8)
- score 3: safely unguessable: moderate protection from offline slow-hash scenario. (guesses < 10^10)
- score 4: very unguessable: strong protection from offline slow-hash scenario. (guesses >= 10^10)

We do not allow score 0, if you set the `min_score` value to 0 instead the default will be used instead.

---

<!-- source: configuration/security/regulation.md -->

# Regulation

**Authelia** can temporarily ban accounts when there are too many authentication attempts on the username / password
endpoint. This helps prevent brute-force attacks.

## Configuration

{{< config-alert-example >}}

```yaml {title="configuration.yml"}
regulation:
  modes:
    - 'user'
    - 'ip'
  max_retries: 3
  find_time: '2m'
  ban_time: '5m'
```

## Options

This section describes the individual configuration options.

### modes

{{< confkey type="list(string)" default="['user']" required="no" >}}

The modes for regulation. The table below describes each option. The recommended mode is `ip`. It should be noted that,
regardless of the currently configured ban modes, if bans exist in the database, the user or IP will be denied access.
See the [authelia storage bans](../../reference/cli/authelia/authelia_storage_bans.md) command for information on
managing ban entries.

| Mode |                      Description                      |
| :--: | :---------------------------------------------------: |
| user | The user account is the subject of any automatic bans |
|  ip  |  The remote ip is the subject of any automatic bans   |

### max_retries

{{< confkey type="integer" default="3" required="no" >}}

The number of failed login attempts before a user may be banned. Setting this option to 0 disables regulation entirely.

### find_time

{{< confkey type="string,integer" syntax="duration" default="2 minutes" required="no" >}}

The period of time analyzed for failed attempts. For
example if you set `max_retries` to 3 and `find_time` to `2m` this means the user must have 3 failed logins in
2 minutes.

### ban_time

{{< confkey type="string,integer" syntax="duration" default="5 minutes" required="no" >}}

The period of time the user is banned for after meeting the `max_retries` and `find_time` configuration. After this
duration the account will be able to login again.

---

<!-- source: integration/openid-connect/clients/immich/index.md -->

# Immich

## Tested Versions

- [Authelia]
  - [v4.39.0](https://github.com/authelia/authelia/releases/tag/v4.39.0)
- [Immich]
  - [v3.1.0](https://github.com/immich-app/immich/releases/tag/v3.1.0)

{{% oidc-common %}}

### Assumptions

This example makes the following assumptions:

- **Application Root URL:** `https://immich.{{< sitevar name="domain" nojs="example.com" >}}/`
- **Authelia Root URL:** `https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/`
- **Client ID:** `immich`
- **Client Secret:** `insecure_secret`

Some of the values presented in this guide can automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

## Configuration

### Authelia

The following YAML configuration is an example **Authelia** [client configuration] for use with [Immich] which will
operate with the application example:

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    ## The other portions of the mandatory OpenID Connect 1.0 configuration go here.
    ## See: https://www.authelia.com/c/oidc
    clients:
      - client_id: 'immich'
        client_name: 'immich'
        client_secret: '$pbkdf2-sha512$310000$c8p78n7pUMln0jzvd4aK4Q$JNRBzwAo0ek5qKn50cFzzvE9RXV88h1wJn5KGiHrD0YKtZaR/nCb2CJPOsKaPK0hjf.9yHxzQGZziziccp6Yng'  # The digest of 'insecure_secret'.
        public: false
        authorization_policy: 'two_factor'
        require_pkce: true
        pkce_challenge_method: 'S256'
        redirect_uris:
          - 'https://immich.{{< sitevar name="domain" nojs="example.com" >}}/auth/login'
          - 'https://immich.{{< sitevar name="domain" nojs="example.com" >}}/user-settings'
          - 'app.immich:///oauth-callback'
        scopes:
          - 'openid'
          - 'profile'
          - 'email'
        response_types:
          - 'code'
        grant_types:
          - 'authorization_code'
        access_token_signed_response_alg: 'none'
        userinfo_signed_response_alg: 'none'
        token_endpoint_auth_method: 'client_secret_basic'
```

### Application

To configure [Immich] there is one method, using the [Web GUI](#web-gui).

#### Web GUI

To configure [Immich] to utilize Authelia as an [OpenID Connect 1.0] Provider, use the following instructions:

1. Login to [Immich].
2. Navigate to OAuth Settings.
3. Configure the following options:
   - Issuer URL: `https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}`.
   - Client ID: `immich`.
   - Client Secret: `insecure_secret`.
   - Scope: `openid profile email`.
   - Token Endpoint Auth Method: `client_secret_basic`.
   - Button Text: `Login with Authelia`.
   - Auto Register: Enable if desired.
4. Press `Save` at the bottom

## See Also

- [Immich OAuth Authentication Guide](https://immich.app/docs/administration/oauth)

[Immich]: https://immich.app/
[Authelia]: https://www.authelia.com
[OpenID Connect 1.0]: ../../introduction.md
[client configuration]: ../../../../configuration/identity-providers/openid-connect/clients.md

---

<!-- source: integration/openid-connect/clients/jellyfin/index.md -->

# Jellyfin

## Tested Versions

- [Authelia]
  - [v4.39.19](https://github.com/authelia/authelia/releases/tag/v4.39.19)
- [Jellyfin]
  - [v10.10.7](https://github.com/jellyfin/jellyfin/releases/tag/v10.10.7)
- [Jellyfin SSO-Auth Plugin]
  - [v4.0.0.3](https://github.com/9p4/jellyfin-plugin-sso/releases/tag/v4.0.0.3)

{{% oidc-common %}}

### Assumptions

This example makes the following assumptions:

- **Application Root URL:** `https://jellyfin.{{< sitevar name="domain" nojs="example.com" >}}/`
- **Authelia Root URL:** `https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/`
- **Client ID:** `jellyfin`
- **Client Secret:** `insecure_secret`

Some of the values presented in this guide can automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

## Configuration

The following example uses the [Jellyfin SSO-Auth Plugin] which is assumed to be installed when following this
section of the guide.

To install the [Jellyfin SSO-Auth Plugin] for [Jellyfin] via the Web GUI:

1. Visit the [Jellyfin] Administration Dashboard.
2. Visit the `Plugins` section.
3. Visit the `Repositories` tab.
4. Click the `+` to add a repository.
5. Enter the following details:
   - Repository Name: `Jellyfin SSO-Auth`
   - Repository URL: `https://raw.githubusercontent.com/9p4/jellyfin-plugin-sso/manifest-release/manifest.json`
6. Click `Save`.
7. Click `Ok` to confirm the repository installation.

### Authelia

The following YAML configuration is an example **Authelia** [client configuration] for use with [Jellyfin] which will
operate with the application example:

```yaml {title="configuration.yml"}
identity_providers:
  oidc:
    ## The other portions of the mandatory OpenID Connect 1.0 configuration go here.
    ## See: https://www.authelia.com/c/oidc
    clients:
      - client_id: 'jellyfin'
        client_name: 'Jellyfin'
        client_secret: '$pbkdf2-sha512$310000$c8p78n7pUMln0jzvd4aK4Q$JNRBzwAo0ek5qKn50cFzzvE9RXV88h1wJn5KGiHrD0YKtZaR/nCb2CJPOsKaPK0hjf.9yHxzQGZziziccp6Yng'  # The digest of 'insecure_secret'.
        public: false
        authorization_policy: 'two_factor'
        require_pkce: true
        pkce_challenge_method: 'S256'
        redirect_uris:
          - 'https://jellyfin.{{< sitevar name="domain" nojs="example.com" >}}/sso/OID/redirect/authelia'
        scopes:
          - 'openid'
          - 'profile'
          - 'groups'
        response_types:
          - 'code'
        grant_types:
          - 'authorization_code'
        access_token_signed_response_alg: 'none'
        userinfo_signed_response_alg: 'none'
        token_endpoint_auth_method: 'client_secret_post'
```

### Application

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
This configuration assumes [Jellyfin](https://jellyfin.org/) administrators are part of the `jellyfin-admins` group, and
[Jellyfin](https://jellyfin.org/) users are part of the `jellyfin-users` group. Depending on your specific group configuration, you will have
to adapt the `AdminRoles` and `Roles` nodes respectively. Alternatively you may elect to create a new authorization
policy in [provider authorization policies](../../../configuration/identity-providers/openid-connect/provider.md#authorization_policies) then utilize that policy as the [client authorization policy](./../../configuration/identity-providers/openid-connect/clients.md#authorization_policy).
{{< /callout >}}

To configure the [Jellyfin SSO-Auth Plugin] there are two methods, using the [Configuration File](#configuration-file), or using the
[Web GUI](#web-gui).

However the following steps must be completed via the UI first regardless of which option you choose:

1. Visit the [Jellyfin] Administration Dashboard.
2. Visit the `Plugins` section.
3. Select **All** plugins and the **Other** Category, find `SSO-Auth` and select it.
4. Click `Install`.
5. Click `Ok` to confirm the plugin installation.
6. Once installed restart [Jellyfin].

#### Configuration File

{{< callout context="tip" title="Did you know?" icon="outline/rocket" >}}
Generally the configuration file is named `SSO-Auth.xml`.
{{< /callout >}}

To configure the [Jellyfin SSO-Auth Plugin] to utilize Authelia as an [OpenID Connect 1.0] Provider, use the following configuration:

```xml {title="SSO-Auth.xml"}
<?xml version="1.0" encoding="utf-8"?>
<PluginConfiguration xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema">
  <SamlConfigs />
  <OidConfigs>
    <item>
      <key>
        <string>authelia</string>
      </key>
      <value>
        <PluginConfiguration>
          <OidEndpoint>https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}</OidEndpoint>
          <OidClientId>jellyfin</OidClientId>
          <OidSecret>insecure_secret</OidSecret>
          <Enabled>true</Enabled>
          <EnableAuthorization>true</EnableAuthorization>
          <EnableAllFolders>true</EnableAllFolders>
          <EnabledFolders />
          <AdminRoles>
            <string>jellyfin-admins</string>
          </AdminRoles>
          <Roles>
            <string>jellyfin-users</string>
            <string>jellyfin-admins</string>
          </Roles>
          <EnableFolderRoles>false</EnableFolderRoles>
          <EnableLiveTvRoles>false</EnableLiveTvRoles>
          <EnableLiveTv>false</EnableLiveTv>
          <EnableLiveTvManagement>false</EnableLiveTvManagement>
          <LiveTvRoles />
          <LiveTvManagementRoles />
          <FolderRoleMappings />
          <RoleClaim>groups</RoleClaim>
          <OidScopes>
            <string>groups</string>
          </OidScopes>
          <CanonicalLinks></CanonicalLinks>
          <DisableHttps>false</DisableHttps>
          <DoNotValidateEndpoints>false</DoNotValidateEndpoints>
          <DoNotValidateIssuerName>false</DoNotValidateIssuerName>
          <SchemeOverride>https</SchemeOverride>
        </PluginConfiguration>
      </value>
    </item>
  </OidConfigs>
</PluginConfiguration>
```

#### Web GUI

To configure the [Jellyfin SSO-Auth Plugin] to utilize Authelia as an [OpenID Connect 1.0] Provider via the Web GUI, use the following instructions:

1. Visit the [Jellyfin] Administration Dashboard.
2. Visit the `Plugins` section.
3. Click the `SSO-Auth` plugin.
4. Click ⚙ Settings button.
5. Add a provider.
6. Configure the following options:
   - Name of the OID Provider: `authelia`
   - OID Endpoint: `https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}`
   - OpenID Client ID: `jellyfin`
   - OID Secret: `insecure_secret`
   - Enabled: Checked
   - Enable Authorization by Plugin: Checked
   - Enable All Folders: Checked
   - Roles: `jellyfin-users`, `jellyfin-admins`
   - Admin Roles: `jellyfin-admins`
   - Role Claim: `groups`
   - Request Additional Scopes: `groups`
   - Set default username claim: `preferred_username`
   - Scheme Override: `https`
7. All other options may remain unchecked or unconfigured.
8. Click `Save`.
9. To log in, visit `https://jellyfin.{{< sitevar name="domain" nojs="example.com" >}}/sso/OID/start/authelia`.
10. Follow the [Jellyfin SSO-Auth Plugin] documentation on how to create a button on the [Jellyfin] login page.

#### Add a Login Button to Jellyfin

The [Jellyfin SSO-Auth Plugin] has example instructions in the [README](https://github.com/9p4/jellyfin-plugin-sso#examples)

## See Also

- [Jellyfin SSO-Auth Plugin] Repository

[Authelia]: https://www.authelia.com
[Jellyfin]: https://jellyfin.org/
[Jellyfin SSO-Auth Plugin]: https://github.com/9p4/jellyfin-plugin-sso
[OpenID Connect 1.0]: ../../introduction.md
[client configuration]: ../../../../configuration/identity-providers/openid-connect/clients.md

---

<!-- source: integration/openid-connect/introduction.md -->

# OpenID Connect 1.0

Authelia can act as an [OpenID Connect 1.0] Provider as part of an open beta. This section details implementation
specifics that can be used for integrating Authelia with an [OpenID Connect 1.0] Relying Party, as well as specific
documentation for some [OpenID Connect 1.0] Relying Party implementations.

See the [OpenID Connect 1.0 Provider](../../configuration/identity-providers/openid-connect/provider.md) and
[OpenID Connect 1.0 Clients](../../configuration/identity-providers/openid-connect/clients.md) configuration guides for
information on how to configure the Authelia [OpenID Connect 1.0] Provider (note the clients guide is for configuring
the registered clients in the provider).

This page is intended as an integration reference point for any implementers who wish to integrate an
[OpenID Connect 1.0] Relying Party (client application) either as a developer or user of the third party Relying Party.

## OpenID Certified™

Authelia is [OpenID Certified™] to the Basic OP / Implicit OP / Hybrid OP / Form Post OP / Config OP profiles of the
[OpenID Connect™ protocol].

{{< figure src="/images/oid-certification.jpg" class="center" sizes="50dvh" >}}

For more information on certified implementations please see the [OpenID Foundations](https://openid.net/foundation/)
publicized [Certified OpenID Providers & Profiles] and [Certified OpenID Providers for Logout Profiles] tables. We will
actively perform the tests on each version of Authelia to maintain the latest conformance standard.

You can view our published conformance tests at [Certified OpenID Providers & Profiles] and
[Certified OpenID Providers for Logout Profiles].

In addition to the published conformance tests, all commits that change any part of the code run integration tests
against every module of the conformance plans that Authelia is certified for or is planning to get certified for. These
plans and modules are all of the tests required for an implementation to become certified. This is both done as a
quality assurance measure to ensure confidence in Authelia's implementation and also to thoroughly test the
implementation against normal use cases.

### OpenID Connect Protocol Suite

<figure>
  <map name="GraffleExport">
    <area coords="127,240,258,299" shape="rect" href="https://openid.net/specs/openid-connect-session-1_0.html" target="_blank">
    <area coords="385,480,465,519" shape="rect" href="https://tools.ietf.org/html/rfc7518" target="_blank">
    <area coords="250,411,346,463" shape="rect" href="https://tools.ietf.org/html/rfc7521" target="_blank">
    <area coords="465,411,570,463" shape="rect" href="https://openid.net/specs/oauth-v2-multiple-response-types-1_0.html" target="_blank">
    <area coords="358,411,453,463" shape="rect" href="https://tools.ietf.org/html/rfc7523" target="_blank">
    <area coords="149,411,238,463" shape="rect" href="https://tools.ietf.org/html/rfc6750" target="_blank">
    <area coords="42,480,121,519" shape="rect" href="https://tools.ietf.org/html/rfc7519" target="_blank">
    <area coords="129,480,202,519" shape="rect" href="https://tools.ietf.org/html/rfc7515" target="_blank">
    <area coords="298,480,377,519" shape="rect" href="https://tools.ietf.org/html/rfc7517" target="_blank">
    <area coords="211,480,290,519" shape="rect" href="https://tools.ietf.org/html/rfc7516" target="_blank">
    <area coords="473,480,569,519" shape="rect" href="https://tools.ietf.org/html/rfc7033" target="_blank">
    <area coords="42,411,137,463" shape="rect" href="https://tools.ietf.org/html/rfc6749" target="_blank">
    <area coords="93,110,224,168" shape="rect" href="https://openid.net/specs/openid-connect-core-1_0.html" target="_blank">
    <area coords="363,240,493,299" shape="rect" href="https://openid.net/specs/oauth-v2-form-post-response-mode-1_0.html" target="_blank">
    <area coords="293,110,403,168" shape="rect" href="https://openid.net/specs/openid-connect-discovery-1_0.html" target="_blank">
    <area coords="436,110,557,168" shape="rect" href="https://openid.net/specs/openid-connect-registration-1_0.html" target="_blank">
  </map>
  <img decoding="async" src="/images/oid-map.png" alt="OpenID Connect Spec Map" usemap="#GraffleExport" border="0" fetchpriority="auto" loading="lazy" class="blur-up center lazyautosizes lazyloaded">
  <figcaption class="center"><a href="https://openid.net/developers/how-connect-works/" target="_blank">The OpenID Connect 1.0 Protocol Suite, image is a trademark of the OpenID Foundation, click here for the source of this image, click the individual specifications to view them.</a></figcaption>
</figure>

The elements we support are Core, Discovery, and the Form Post Response Mode; as well as all the underpinnings except
WebFinger. This leaves Dynamic Client Registration and Session Management as obvious goals which are both planned.

## Request Subset Rules

There are a number of unique situations where certain flows may grant more or fewer `scopes` or `audiences` than
intended.

In particular the common issues are that during the Refresh Flow if the `scope` is widened to more scopes than
originally granted by the user, or during the Refresh Flow if the client is no longer allowed to request the same
scopes.

To this end we implement the same strategies for the `scope`, `resource`, and `audience` parameters. i.e. the requested
scopes and audience of the [Access Token]:

1. If the grant type had a previous interaction which requested scopes or audiences, the scopes and audiences granted
   regardless of the scopes and audiences the client is permitted to obtain are the maximum scopes and audiences
   allowed (they may request less, not more). The [Authorization Code Flow] is a prime example of this i.e. if either of
   these parameters were used then the request to the token endpoint cannot exceed those.
2. If the client does not currently have the scopes or audiences requested, regardless of what they were previously
   granted, they are not allowed to request more than their currently allowed scopes and audiences.

## Audiences

This section describes the audience strategy of Authelia.

### Implementation

Authelia supports three key audience issuance modes.

1. Using the `audience` parameter in the authorization request (at the authorization endpoint) or in the access request
   (at the token endpoint). This allows for opaque and arbitrary audiences.
2. Using the `resource` parameter in the authorization request (at the authorization endpoint) or in the access request
   (at the token endpoint). This allows for audiences that are absolute URIs, which allows for special matching
   behaviors.
3. Implicitly granting all audiences when neither the `audience` or `resource` parameters are used (by policy only).

Both the `audience` and `resource` parameters can be used together. The matching strategy for the `audience` parameter
only allows for exact matches.

The matching strategy for the `resource` parameter however allows for exact matches and also
allows for special matching behaviors, specifically they can request a suffix of an allowed audience if the client is
allowed to request the `https://example.com/example` they can request the `https://example.com/example` or
`https://example.com/example/admin` audience using the resource parameter, but cannot request the
`https://example.com/notexample/admin/users` audience.

Please note that this only applies to absolute URLs and both the `audience` allowed to the client and the `resource`
requested by the client must be absolute URLs, otherwise they are skipped and will eventually result in an error.

### Access Token Audience vs ID Token Audience

When it comes to [OpenID Connect 1.0] there are effectively two types of audiences. There is the audience embedded in
the [ID Token] which should always include the requesting clients identifier and audience of the [Access Token] and
[Refresh Token]. The intention of the audience in the [ID Token] is used to convey which Relying Party or client was the
intended audience of the token. In contrast, the audience of the [Access Token] is used by the Authorization Server or
Resource Server to satisfy an internal policy. You could consider the [ID Token] and its audience to be a public facing
audience, and the audience of other tokens to be private or have private meaning even when the [Access Token] is using
the [JWT Profile for OAuth 2.0 Access Tokens].

It's also important to note that except [RFC9068] there is basically no standardized token format for
an [Access Token] or a [Refresh Token]. Therefore, there is no way without the use of the [Introspection] endpoint to
determine what audiences these tokens are meant for. It should also be noted that like the scope of a [Refresh Token]
should effectively never change this also applies to the audience of this token.

For these reasons the audience of the [Access Token], [Refresh Token], and [ID Token] are effectively completely
separate and Authelia treats them in this manner. An [ID Token] will always and by default only have the client
identifier of the specific client that requested it and will lack the audiences granted to the [Access Token] as per the
specification, the [Access Token] will always have the granted audience of the Authorization Flow or last successful
Refresh Flow, and the [Refresh Token] will always have the granted audience of the Authorization Flow.

You may adjust the derivation of the [ID Token] audience by configuring a
[claims policy](../../configuration/identity-providers/openid-connect/provider.md#claims_policies) and changing the
[id_token_audience_mode](../../configuration/identity-providers/openid-connect/provider.md#id_token_audience_mode)
option.

For more information about the opaque [Access Token] default see
[Why isn't the Access Token a JSON Web Token? (Frequently Asked Questions)](./frequently-asked-questions.md#why-isnt-the-access-token-a-json-web-token).

## Signing and Content Encryption Algorithms

[OpenID Connect 1.0] and OAuth 2.0 support a wide variety of signature and encryption algorithms. Authelia supports
a subset of these.

### Response Object

Authelia's response objects can have the following signature and content encryption algorithms (i.e. the `alg`
parameter):

|     Algorithm      |    Key Type    | Hashing Algorithm |  Use  |            JWK Default Conditions            |                       Notes                        |
| :----------------: | :------------: | :---------------: | :---: | :------------------------------------------: | :------------------------------------------------: |
|       HS256        | Symmetric [^1] |      SHA-256      | `sig` |                     N/A                      |      Not supported for all response objects.       |
|       HS384        | Symmetric [^1] |      SHA-384      | `sig` |                     N/A                      |      Not supported for all response objects.       |
|       HS512        | Symmetric [^1] |      SHA-512      | `sig` |                     N/A                      |      Not supported for all response objects.       |
|       RS256        |      RSA       |      SHA-256      | `sig` | RSA Private Key without a specific algorithm | Requires an RSA Private Key with 2048 bits or more |
|       RS384        |      RSA       |      SHA-384      | `sig` |                     N/A                      | Requires an RSA Private Key with 2048 bits or more |
|       RS512        |      RSA       |      SHA-512      | `sig` |                     N/A                      | Requires an RSA Private Key with 2048 bits or more |
|       ES256        |  ECDSA P-256   |      SHA-256      | `sig` |    ECDSA Private Key with the P-256 curve    | Requires an ECDSA Private Key with a 256 bit curve |
|       ES384        |  ECDSA P-384   |      SHA-384      | `sig` |    ECDSA Private Key with the P-384 curve    | Requires an ECDSA Private Key with a 384 bit curve |
|       ES512        |  ECDSA P-521   |      SHA-512      | `sig` |    ECDSA Private Key with the P-521 curve    | Requires an ECDSA Private Key with a 521 bit curve |
|       PS256        |      RSA       |  SHA-256 (MGF1)   | `sig` |                     N/A                      | Requires an RSA Private Key with 2048 bits or more |
|       PS384        |      RSA       |  SHA-384 (MGF1)   | `sig` |                     N/A                      | Requires an RSA Private Key with 2048 bits or more |
|       PS512        |      RSA       |  SHA-512 (MGF1)   | `sig` |                     N/A                      | Requires an RSA Private Key with 2048 bits or more |
|      Ed25519       |      OKP       |      SHA-512      | `sig` |                     N/A                      |                        N/A                         |
|     EdDSA [^5]     |      OKP       |      SHA-512      | `sig` |                     N/A                      |               Deprecated by RFC 9864               |
|     ML-DSA-44      |      AKP       |     SHAKE256      | `sig` |                     N/A                      |                Preliminary support                 |
|     ML-DSA-65      |      AKP       |     SHAKE256      | `sig` |                     N/A                      |                Preliminary support                 |
|     ML-DSA-87      |      AKP       |     SHAKE256      | `sig` |                     N/A                      |                Preliminary support                 |
|    RSA1_5 [^2]     |      RSA       |        N/A        | `enc` |                     N/A                      | Requires an RSA Private Key with 2048 bits or more |
|      RSA-OAEP      |      RSA       |   SHA-1 (MGF1)    | `enc` |                     N/A                      | Requires an RSA Private Key with 2048 bits or more |
|    RSA-OAEP-256    |      RSA       |  SHA-256 (MGF1)   | `enc` |                     N/A                      | Requires an RSA Private Key with 2048 bits or more |
|       A128KW       | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
|       A192KW       | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
|       A256KW       | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
|        dir         | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
|      ECDH-ES       |     ECDSA      |        N/A        | `enc` |                     N/A                      |           Requires an ECDSA Private Key            |
|   ECDH-ES+A128KW   |     ECDSA      |        N/A        | `enc` |                     N/A                      |           Requires an ECDSA Private Key            |
|   ECDH-ES+A192KW   |     ECDSA      |        N/A        | `enc` |                     N/A                      |           Requires an ECDSA Private Key            |
|   ECDH-ES+A256KW   |     ECDSA      |        N/A        | `enc` |                     N/A                      |           Requires an ECDSA Private Key            |
|     A128GCMKW      | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
|     A192GCMKW      | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
|     A256GCMKW      | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
| PBES2-HS256+A128KW | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
| PBES2-HS384+A192KW | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |
| PBES2-HS512+A256KW | Symmetric [^1] |        N/A        | `enc` |                     N/A                      |              Uses the `client_secret`              |

_In addition to the algorithms listed above, the value `none` is often accepted to indicate no signing and/or encryption
should take place._

### Request Object

Authelia accepts request objects with the following signature and content encryption algorithms (i.e. the `alg`
parameter):

|     Algorithm      |    Key Type    | Hashing Algorithm |  Use  | [Client Authentication Method] |
| :----------------: | :------------: | :---------------: | :---: | :----------------------------: |
|        none        |      None      |       None        |  N/A  |              N/A               |
|       HS256        | Symmetric [^1] |      SHA-256      | `sig` |      `client_secret_jwt`       |
|       HS384        | Symmetric [^1] |      SHA-384      | `sig` |      `client_secret_jwt`       |
|       HS512        | Symmetric [^1] |      SHA-512      | `sig` |      `client_secret_jwt`       |
|       RS256        |      RSA       |      SHA-256      | `sig` |       `private_key_jwt`        |
|       RS384        |      RSA       |      SHA-384      | `sig` |       `private_key_jwt`        |
|       RS512        |      RSA       |      SHA-512      | `sig` |       `private_key_jwt`        |
|       ES256        |  ECDSA P-256   |      SHA-256      | `sig` |       `private_key_jwt`        |
|       ES384        |  ECDSA P-384   |      SHA-384      | `sig` |       `private_key_jwt`        |
|       ES512        |  ECDSA P-521   |      SHA-512      | `sig` |       `private_key_jwt`        |
|       PS256        |      RSA       |  SHA-256 (MGF1)   | `sig` |       `private_key_jwt`        |
|       PS384        |      RSA       |  SHA-384 (MGF1)   | `sig` |       `private_key_jwt`        |
|       PS512        |      RSA       |  SHA-512 (MGF1)   | `sig` |       `private_key_jwt`        |
|      Ed25519       |      OKP       |      SHA-512      | `sig` |       `private_key_jwt`        |
|     EdDSA [^5]     |      OKP       |      SHA-512      | `sig` |       `private_key_jwt`        |
|     ML-DSA-44      |      AKP       |     SHAKE256      | `sig` |       `private_key_jwt`        |
|     ML-DSA-65      |      AKP       |     SHAKE256      | `sig` |       `private_key_jwt`        |
|     ML-DSA-87      |      AKP       |     SHAKE256      | `sig` |       `private_key_jwt`        |
|    RSA1_5 [^2]     |      RSA       |        N/A        | `enc` |       `private_key_jwt`        |
|      RSA-OAEP      |      RSA       |   SHA-1 (MGF1)    | `enc` |       `private_key_jwt`        |
|    RSA-OAEP-256    |      RSA       |  SHA-256 (MGF1)   | `enc` |       `private_key_jwt`        |
|       A128KW       | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
|       A192KW       | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
|       A256KW       | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
|        dir         | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
|      ECDH-ES       |     ECDSA      |        N/A        | `enc` |       `private_key_jwt`        |
|   ECDH-ES+A128KW   |     ECDSA      |        N/A        | `enc` |       `private_key_jwt`        |
|   ECDH-ES+A192KW   |     ECDSA      |        N/A        | `enc` |       `private_key_jwt`        |
|   ECDH-ES+A256KW   |     ECDSA      |        N/A        | `enc` |       `private_key_jwt`        |
|     A128GCMKW      | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
|     A192GCMKW      | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
|     A256GCMKW      | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
| PBES2-HS256+A128KW | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
| PBES2-HS384+A192KW | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |
| PBES2-HS512+A256KW | Symmetric [^1] |        N/A        | `enc` |      `client_secret_jwt`       |

A signed request object must have a `typ` header value of `oauth-authz-req+jwt` or `JWT`. An unsigned request object,
which is only accepted from a client registered with a [request_object_signing_alg] of `none`, may omit the `typ`
header.

[Client Authentication Method]: #client-authentication-method
[request_object_signing_alg]: ../../configuration/identity-providers/openid-connect/clients.md#request_object_signing_alg

## Encryption Algorithms

Authelia accepts request objects and generates response objects with the following encryption algorithms (i.e. the `enc` parameter):

|   Algorithm   |           Notes           |
| :-----------: | :-----------------------: |
| A128CBC-HS256 | Default for all JWE types |
| A192CBC-HS384 |                           |
| A256CBC-HS512 |                           |
|    A128GCM    |                           |
|    A192GCM    |                           |
|    A256GCM    |                           |

## Parameters

The following section describes advanced parameters which can be used in various endpoints as well as their related
configuration options.

### Response Types

The following describes the supported response types. See the [OAuth 2.0 Multiple Response Type Encoding Practices] for
more technical information. The default response modes column indicates which response modes are allowed by default on
clients configured with this flow type value. The value field is both the required value for the `response_type`
parameter in the authorization request and the
[response_types](../../configuration/identity-providers/openid-connect/clients.md#response_types) client configuration
option.

|         Flow Type         |         Value         | Default [Response Modes](#response-modes) Values |
| :-----------------------: | :-------------------: | :----------------------------------------------: |
| [Authorization Code Flow] |        `code`         |               `form_post`, `query`               |
|      [Implicit Flow]      |   `id_token token`    |             `form_post`, `fragment`              |
|      [Implicit Flow]      |      `id_token`       |             `form_post`, `fragment`              |
|      [Implicit Flow]      |        `token`        |             `form_post`, `fragment`              |
|       [Hybrid Flow]       |     `code token`      |             `form_post`, `fragment`              |
|       [Hybrid Flow]       |    `code id_token`    |             `form_post`, `fragment`              |
|       [Hybrid Flow]       | `code id_token token` |             `form_post`, `fragment`              |

[Authorization Code Flow]: https://openid.net/specs/openid-connect-core-1_0.html#CodeFlowAuth
[Implicit Flow]: https://openid.net/specs/openid-connect-core-1_0.html#ImplicitFlowAuth
[Hybrid Flow]: https://openid.net/specs/openid-connect-core-1_0.html#HybridFlowAuth
[OAuth 2.0 Multiple Response Type Encoding Practices]: https://openid.net/specs/oauth-v2-multiple-response-types-1_0.html

### Response Modes

The following describes the supported response modes. See the [OAuth 2.0 Multiple Response Type Encoding Practices] for
more technical information. The default response modes of a client is based on the [Response Types](#response-types)
configuration. The value field is both the required value for the `response_mode` parameter in the authorization request
and the [response_modes](../../configuration/identity-providers/openid-connect/clients.md#response_modes) client
configuration option.

|         Name          | Supported |      Value      |
| :-------------------: | :-------: | :-------------: |
| [OAuth 2.0 Form Post] |    Yes    |   `form_post`   |
|     Query String      |    Yes    |     `query`     |
|       Fragment        |    Yes    |   `fragment`    |
|        [JARM]         |    Yes    |      `jwt`      |
|  [Form Post (JARM)]   |    Yes    | `form_post.jwt` |
| [Query String (JARM)] |    Yes    |   `query.jwt`   |
|   [Fragment (JARM)]   |    Yes    | `fragment.jwt`  |

[OAuth 2.0 Form Post]: https://openid.net/specs/oauth-v2-form-post-response-mode-1_0.html
[Form Post (JARM)]: https://openid.net/specs/openid-financial-api-jarm.html#response-mode-form_post.jwt
[Query String (JARM)]: https://openid.net/specs/openid-financial-api-jarm.html#response-mode-query.jwt
[Fragment (JARM)]: https://openid.net/specs/openid-financial-api-jarm.html#response-mode-fragment.jwt
[JARM]: https://openid.net/specs/openid-financial-api-jarm.html#response-mode-jwt

### Grant Types

The following describes the various [OAuth 2.0] and [OpenID Connect 1.0] grant types and their support level. The value
field is both the required value for the `grant_type` parameter in the access / token request and the
[grant_types](../../configuration/identity-providers/openid-connect/clients.md#grant_types) client configuration option.

|                                  Grant Type                                  | Supported |                       Value                       |                                                         Notes                                                         |
| :--------------------------------------------------------------------------: | :-------: | :-----------------------------------------------: | :-------------------------------------------------------------------------------------------------------------------: |
|                        [OAuth 2.0 Authorization Code]                        |    Yes    |               `authorization_code`                |                                                                                                                       |
|               [OAuth 2.0 Resource Owner Password Credentials]                |    No     |                    `password`                     |              This Grant Type has been deprecated as it's highly insecure and should not normally be used              |
|                        [OAuth 2.0 Client Credentials]                        |    Yes    |               `client_credentials`                | If this is the only grant type for a client then the `openid`, `offline`, and `offline_access` scopes are not allowed |
|                             [OAuth 2.0 Implicit]                             |    Yes    |                    `implicit`                     |                          This Grant Type has been deprecated and should not normally be used                          |
|                          [OAuth 2.0 Refresh Token]                           |    Yes    |                  `refresh_token`                  |                 This Grant Type should only be used for clients which have the `offline_access` scope                 |
|                           [OAuth 2.0 Device Code]                            |    Yes    |  `urn:ietf:params:oauth:grant-type:device_code`   |                                                                                                                       |
|                          [OAuth 2.0 Token Exchange]                          |    No     | `urn:ietf:params:oauth:grant-type:token-exchange` |                                                        Planned                                                        |
|                 [SAML 2.0 Profile for Authorization Grants]                  |    No     |  `urn:ietf:params:oauth:grant-type:saml2-bearer`  |                                                        Planned                                                        |
|               [OAuth 2.0 JWT Profile for Authorization Grants]               |    No     |   `urn:ietf:params:oauth:grant-type:jwt-bearer`   |                                                        Planned                                                        |
| [OpenID Connect Client-Initiated Backchannel Authentication Flow - Core 1.0] |    No     |        `urn:openid:params:grant-type:ciba`        |                                                        Planned                                                        |

[OAuth 2.0 Authorization Code]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.3.1
[OAuth 2.0 Implicit]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.3.2
[OAuth 2.0 Resource Owner Password Credentials]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.3.3
[OAuth 2.0 Client Credentials]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.3.4
[OAuth 2.0 Refresh Token]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.5
[OAuth 2.0 Device Code]: https://datatracker.ietf.org/doc/html/rfc8628#section-3.4
[SAML 2.0 Profile for Authorization Grants]: https://datatracker.ietf.org/doc/html/rfc7522
[OAuth 2.0 JWT Profile for Authorization Grants]: https://datatracker.ietf.org/doc/html/rfc7523

### Client Authentication Method

The following describes the supported client authentication methods. See the [OpenID Connect 1.0 Client Authentication]
and [OAuth 2.0 Client Authentication](https://datatracker.ietf.org/doc/html/rfc6749#section-2.3) documentation for more
information. The value field is the valid values for the
[token_endpoint_auth_method](../../configuration/identity-providers/openid-connect/clients.md#token_endpoint_auth_method)
client configuration option.

|               Description                |             Value             | Credential Type | Supported Client Types | Default for Client Type |                      Assertion Type                      |
| :--------------------------------------: | :---------------------------: | :-------------: | :--------------------: | :---------------------: | :------------------------------------------------------: |
|    Secret via HTTP Basic Auth Scheme     |     `client_secret_basic`     |     Secret      |     `confidential`     |           N/A           |                           N/A                            |
|        Secret via HTTP POST Body         |     `client_secret_post`      |     Secret      |     `confidential`     |           N/A           |                           N/A                            |
|   [JSON Web Token] (signed by secret)    |      `client_secret_jwt`      |     Secret      |     `confidential`     |           N/A           | `urn:ietf:params:oauth:client-assertion-type:jwt-bearer` |
| [JSON Web Token] (signed by private key) |       `private_key_jwt`       |   Private Key   |     `confidential`     |           N/A           | `urn:ietf:params:oauth:client-assertion-type:jwt-bearer` |
|          [OAuth 2.0 Mutual-TLS]          |       `tls_client_auth`       |   Private Key   |     Not Supported      |           N/A           |                           N/A                            |
|   [OAuth 2.0 Mutual-TLS] (Self Signed)   | `self_signed_tls_client_auth` |   Private Key   |     Not Supported      |           N/A           |                           N/A                            |
|            No Authentication             |            `none`             |       N/A       |        `public`        |        `public`         |                           N/A                            |

[OpenID Connect 1.0 Client Authentication]: https://openid.net/specs/openid-connect-core-1_0.html#ClientAuthentication
[OAuth 2.0 Mutual-TLS]: https://datatracker.ietf.org/doc/html/rfc8705
[OAuth 2.0 - Client Types]: https://datatracker.ietf.org/doc/html/rfc8705#section-2.1

#### Client Assertion Audience

The client authentication methods which use the JWT Bearer Client Assertions such as `client_secret_jwt` and
`private_key_jwt` **require** that the JWT contains an audience (i.e. the `aud` claim) which exactly matches the
full URL for the [token endpoint](#endpoint-implementations) and it **must** be lowercase.

Per the [RFC7523 Section 3: JWT Format and Processing Requirements](https://datatracker.ietf.org/doc/html/rfc7523#section-3)
this claim must be compared using [RFC3987 Section 6.2.1: Simple String Comparison] and to assist with making this
predictable for implementers we ensure the comparison is done against the lowercase form of this URL.

## Authentication Method References

Authelia currently supports adding the `amr` [Claim] to the [ID Token] utilizing the [RFC8176] Authentication Method
Reference values.

The values this [Claim] has, are not strictly defined by the [OpenID Connect 1.0] specification. As such, some backends
may
expect a specification other than [RFC8176] for this purpose. If you have such an application and wish for us to support
it then you're encouraged to create a [feature request](https://www.authelia.com/l/fr).

A list of [RFC8176] Authentication Method Reference Values can be found in the
[reference guide](../../reference/guides/authentication-method-references.md).

[RFC8176]: https://datatracker.ietf.org/doc/html/rfc8176

## Introspection Signing Algorithm

The following table describes the response from the [Introspection] endpoint depending on the
[introspection_signing_alg](../../configuration/identity-providers/openid-connect/clients.md#introspection_signed_response_alg).

When responding with the Signed [JSON Web Token] the [JSON Web Token] `typ` header has the value of
`token-introspection+jwt`.

| Signing Algorithm |     Encoding     |                     Content Type                     |
| :---------------: | :--------------: | :--------------------------------------------------: |
|      `none`       |      [JSON]      |          `application/json; charset=utf-8`           |
|      `RS256`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|      `RS384`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|      `RS512`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|      `PS256`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|      `PS384`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|      `PS512`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|      `ES256`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|      `ES384`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|      `ES512`      | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|     `Ed25519`     | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|   `EdDSA` [^5]    | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|    `ML-DSA-44`    | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|    `ML-DSA-65`    | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |
|    `ML-DSA-87`    | [JSON Web Token] | `application/token-introspection+jwt; charset=utf-8` |

## User Information Signing Algorithm

The following table describes the response from the [UserInfo Endpoint] depending on the
[userinfo_signed_response_alg](../../configuration/identity-providers/openid-connect/clients.md#userinfo_signed_response_alg).

| Signing Algorithm |     Encoding     |           Content Type            |
| :---------------: | :--------------: | :-------------------------------: |
|      `none`       |      [JSON]      | `application/json; charset=utf-8` |
|      `RS256`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|      `RS384`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|      `RS512`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|      `PS256`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|      `PS384`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|      `PS512`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|      `ES256`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|      `ES384`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|      `ES512`      | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|     `Ed25519`     | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|   `EdDSA` [^5]    | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|    `ML-DSA-44`    | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|    `ML-DSA-65`    | [JSON Web Token] | `application/jwt; charset=utf-8`  |
|    `ML-DSA-87`    | [JSON Web Token] | `application/jwt; charset=utf-8`  |

## Endpoint Implementations

The following section documents the endpoints we implement and their respective paths. This information can
traditionally be discovered by Relying Parties that utilize [OpenID Connect Discovery 1.0], however this information may
be useful for clients which do not implement this.

The endpoints can be discovered easily by visiting the Discovery and Metadata endpoints. It is recommended regardless
of your version of Authelia that you utilize this version as it will always produce the correct endpoint URLs. The paths
for the Discovery/Metadata endpoints are part of IANA's well known registration but are also documented in a table
below.

These tables document the endpoints we currently support and their paths in the most recent version of Authelia. The
paths are appended to the end of the primary URL used to access Authelia. The tables use the url
https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}} as an
example of the Authelia root URL which is also the OpenID Connect 1.0 Issuer.

### Well Known Discovery Endpoints

These endpoints can be utilized to discover other endpoints and metadata about the Authelia OP.

|                 Endpoint                  |                                                                         Path                                                                          |
| :---------------------------------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------: |
|      [OpenID Connect Discovery 1.0]       |    https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/.well-known/openid-configuration    |
| [OAuth 2.0 Authorization Server Metadata] | https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/.well-known/oauth-authorization-server |

### Discoverable Endpoints

These endpoints implement OpenID Connect 1.0 Provider specifications.

|            Endpoint             |                                                                         Path                                                                         |          Discovery Attribute          |
| :-----------------------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------: | :-----------------------------------: |
|       [JSON Web Key Set]        |               https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/jwks.json               |               jwks_uri                |
|         [Authorization]         |        https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/api/oidc/authorization         |        authorization_endpoint         |
|     [Device Authorization]      |     https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/api/oidc/device-authorization     |     device_authorization_endpoint     |
| [Pushed Authorization Requests] | https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/api/oidc/pushed-authorization-request | pushed_authorization_request_endpoint |
|             [Token]             |            https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/api/oidc/token             |            token_endpoint             |
|           [UserInfo]            |           https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/api/oidc/userinfo           |           userinfo_endpoint           |
|         [Introspection]         |        https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/api/oidc/introspection         |        introspection_endpoint         |
|          [Revocation]           |          https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/api/oidc/revocation          |          revocation_endpoint          |

## Security

The following information covers some security topics some users may wish to be familiar with. All of these elements
offer hardening to the flows in differing ways (i.e. some validate the authorization server and some validate the
client / Relying Party) which are not essential but recommended.

#### Pushed Authorization Requests Endpoint

The [Pushed Authorization Requests] endpoint is discussed in depth in [RFC9126] as well as in the
[OAuth 2.0 Pushed Authorization Requests](https://oauth.net/2/pushed-authorization-requests/) documentation.

Essentially it's a special endpoint that takes the same parameters as the [Authorization Endpoint] (including
[Proof Key for Code Exchange](#proof-key-for-code-exchange)) with a few caveats:

1. The same [Client Authentication] mechanism required by the [Token Endpoint] **MUST** be used.
2. The request **MUST** use the [HTTP POST method].
3. The request **MUST** use the `application/x-www-form-urlencoded` content type (i.e. the parameters **MUST** be in the
   body, not the URI).
4. The request **MUST** occur over the back-channel.

The response of this endpoint is [JSON] encoded with two key-value pairs:

- `request_uri`
- `expires_in`

The `expires_in` indicates how long the `request_uri` is valid for. The `request_uri` is used as a parameter to the
[Authorization Endpoint] instead of the standard parameters (as the `request_uri` parameter).

The advantages of this approach are as follows:

1. [Pushed Authorization Requests] cannot be created or influenced by any party other than the Relying Party (client).
2. Since you can force all [Authorization] requests to be initiated via [Pushed Authorization Requests] you drastically
   improve the authorization flows resistance to phishing attacks (this can be done globally or on a per-client basis).
3. Since the [Pushed Authorization Requests] endpoint requires all of the same [Client Authentication] mechanisms as the
   [Token Endpoint]:
   1. Clients using the confidential [Client Type] can't have [Pushed Authorization Requests] generated by parties who do not
      have the credentials.
   2. Clients using the public [Client Type] and utilizing [Proof Key for Code Exchange](#proof-key-for-code-exchange) never
      transmit the verifier over any front-channel making even the `plain` challenge method relatively secure.

#### OAuth 2.0 Authorization Server Issuer Identification

The [RFC9207: OAuth 2.0 Authorization Server Issuer Identification] implementation allows Relying Parties to validate
the Authorization Response was returned by the expected issuer by ensuring the response includes the exact issuer in
the response. This is an additional check in addition to the `state` parameter.

This validation is not supported by many clients, but it should be utilized if it is supported.

#### JWT Secured Authorization Response Mode (JARM)

The [JWT Secured Authorization Response Mode for OAuth 2.0 (JARM)] implementation similar to
[OAuth 2.0 Authorization Server Issuer Identification](#oauth-20-authorization-server-issuer-identification) allows a
Relying Party to ensure the Authorization Response was returned by the expected issuer and also ensures the response
was not tampered with or forged as it is cryptographically signed.

This response mode is not supported by many clients, but we recommend it is used if it's supported.

#### Proof Key for Code Exchange

The [Proof Key for Code Exchange] mechanism is discussed in depth in [RFC7636] as well as in the
[OAuth 2.0 Proof Key for Code Exchange](https://oauth.net/2/pkce/) documentation.

Essentially a random opaque value (the `code_verifier`) is generated by the Relying Party and transformed into the
`code_challenge` by computing the SHA-256 digest over the ASCII representation of the `code_verifier` and then
Base64URL-encoding that digest (i.e. the `code_challenge` is never the raw or hexadecimal SHA-256 value). The original
value is saved by the Relying Party, and the transformed value is sent in the [Authorization] request in the
`code_challenge` parameter, which must be accompanied by the `code_challenge_method` parameter.

Every Relying Party capable of performing the `S256` transformation must use the `S256` method. The `plain` method,
which sends the `code_verifier` as the `code_challenge` without transforming it, should only be used by Relying Parties
which are unable to support `S256` for technical reasons, and only where the Authorization Server explicitly supports
the `plain` method.

When the Relying Party requests the token from the [Token Endpoint], they must include the `code_verifier` parameter
(in the body), but this time they send the value without it being hashed.

The advantages of this approach are as follows:

1. Provided the `S256` method was used, the party redeeming the authorization code must prove possession of the
   `code_verifier` bound to that code, which mitigates authorization code interception attacks.
2. This protection applies even when using the public [Client Type], which cannot authenticate at the
   [Token Endpoint]. It should be noted that this is proof of possession of the `code_verifier`, not authentication of
   the client itself.

## Support Chart

The following support chart is a list of various specifications in the OpenID Connect 1.0 and OAuth 2.0 space that we've
either implemented, have our eye on, or are refusing to implement.

|                                                        Name                                                        |    Support    |                                   Additional Documentation                                    |
| :----------------------------------------------------------------------------------------------------------------: | :-----------: | :-------------------------------------------------------------------------------------------: |
|                                             [OpenID Connect Core 1.0]                                              |   Certified   |                                              N/A                                              |
|                                           [OpenID Connect Discovery 1.0]                                           |   Certified   |                                              N/A                                              |
|                                        [OAuth 2.0 Multiple Response Types]                                         |   Certified   |                                              N/A                                              |
|                                        [OAuth 2.0 Form Post Response Mode]                                         |   Certified   |                                              N/A                                              |
|                                  [OpenID Connect Dynamic Client Registration 1.0]                                  |     None      |                                              N/A                                              |
|                                [OpenID Connect Relying Party Metadata Choices 1.0]                                 |     None      |                                              N/A                                              |
|                                      [OpenID Connect RP-Initiated Logout 1.0]                                      |     None      |                                              N/A                                              |
|                                      [OpenID Connect Session Management 1.0]                                       |     None      |                                              N/A                                              |
|                                     [OpenID Connect Front-Channel Logout 1.0]                                      |     None      |                                              N/A                                              |
|                                      [OpenID Connect Back-Channel Logout 1.0]                                      |     None      |                                              N/A                                              |
|                                       [OpenID Connect 1.0 User Registration]                                       |     None      |                                              N/A                                              |
|                [OpenID Connect Client-Initiated Backchannel Authentication Flow - Core 1.0] (CIBA)                 |     None      |                                              N/A                                              |
|                                    [OpenID Shared Signals Framework 1.0] (SSF)                                     |     None      |                                              N/A                                              |
|                                     [CAEP Interoperability Profile 1.0] (SSF)                                      |     None      |                                              N/A                                              |
|                           [OpenID Continuous Access Evaluation Profile 1.0] (CAEP - SSF)                           |     None      |                                              N/A                                              |
|                                    [OpenID Connect for Identity Assurance 1.0]                                     |     None      |                                              N/A                                              |
|                                           [Proof Key for Code Exchange]                                            | Certified[^3] |         [RFC7636], [OAuth 2.0 Simplified](https://www.oauth.com/oauth2-servers/pkce/)         |
|                                                  [OAuth 2.0 Core]                                                  | Certified[^3] |                                           [RFC6749]                                           |
|                                            [OAuth 2.0 Token Revocation]                                            |   Complete    |                                           [RFC7009]                                           |
|                                          [OAuth 2.0 Token Introspection]                                           |   Complete    |                                           [RFC7662]                                           |
|                                   JWT Response for OAuth 2.0 Token Introspection                                   |   Complete    |                                           [RFC9701]                                           |
|                                             [OAuth 2.0 Token Exchange]                                             |     None      |                                           [RFC8693]                                           |
|                                      [OAuth 2.0 Dynamic Client Registration]                                       |     None      |                                           [RFC7591]                                           |
|                                 [OAuth 2.0 Dynamic Client Registration Management]                                 |     None      |                                           [RFC7592]                                           |
|                                   OAuth 2.0 Resource Owner Password Credentials                                    |   None[^4]    |     [RFC6749 Section 1.3.3](https://datatracker.ietf.org/doc/html/rfc6749#section-1.3.3)      |
|                                     [OAuth 2.0 Authorization Server Metadata]                                      |   Complete    |                                           [RFC8414]                                           |
|                                     [OAuth 2.0 Pushed Authorization Requests]                                      |   Complete    |                                           [RFC9126]                                           |
|                                [OAuth 2.0 Demonstrating Proof of Possession (DPoP)]                                |     None      |                                           [RFC9449]                                           |
|                  [OAuth 2.0 Mutual-TLS Client Authentication and Certificate-Bound Access Tokens]                  |     None      |                                           [RFC8705]                                           |
|                                            [OAuth 2.0 for Native Apps]                                             |   Complete    |                                           [RFC8252]                                           |
|                           [OAuth 2.0 Device Flow / OAuth 2.0 Device Authorization Grant]                           |   Complete    |                                           [RFC8628]                                           |
|                                     [OAuth 2.0 JWT Profile for Access Tokens]                                      |   Complete    |                                           [RFC9068]                                           |
|                                      [OAuth 2.0 Rich Authorization Requests]                                       |     None      |                                           [RFC9396]                                           |
|                      OAuth 2.0 JWT Profile for Client Authentication and Authorization Grants                      |    Partial    |                                           [RFC7523]                                           |
|                                OAuth 2.0 Step-up Authentication Challenge Protocol                                 |     None      |                                           [RFC9470]                                           |
|                                          OAuth 2.0 for Browser-Based Apps                                          |   Complete    |    [IETF Draft](https://datatracker.ietf.org/doc/html/draft-ietf-oauth-browser-based-apps)    |
|                                  SD-JWT-based Verifiable Credentials (SD-JWT VC)                                   |     None      |        [IETF Draft](https://datatracker.ietf.org/doc/html/draft-ietf-oauth-sd-jwt-vc)         |
|                                       Selective Disclosure for JWTs (SD-JWT)                                       |     None      | [IETF Draft](https://datatracker.ietf.org/doc/html/draft-ietf-oauth-selective-disclosure-jwt) |
|                                         Resource Indicators for OAuth 2.0                                          |   Complete    |                                           [RFC8707]                                           |
|                                             [OAuth 2.0 Bearer Tokens]                                              |   Complete    |                                           [RFC6750]                                           |
|                 [OAuth 2.0 Assertion Framework for Client Authentication and Authorization Grants]                 |   Complete    |                                           [RFC7521]                                           |
|                                            [OAuth 2.0 Private Key JWT]                                             |   Complete    |                                           [RFC7523]                                           |
|                                    OAuth 2.0 JWT-Secured Authorization Request                                     |   Complete    |                                           [RFC9101]                                           |
|                                OAuth 2.0 Authorization Server Issuer Identification                                |   Complete    |                                           [RFC9207]                                           |
|                                       OAuth 2.0 Protected Resource Metadata                                        |     None      |                                           [RFC9728]                                           |
|                                 OAuth 2.0 JWT Secured Authorization Response Mode                                  |   Complete    |                                       [OpenID 1.0 JARM]                                       |
|                                            [FAPI 2.0] Security Profile                                             |    Partial    |                            [OpenID 1.0 FAPI 2.0 Security Profile]                             |
|                                             [FAPI 2.0] Message Signing                                             |    Partial    |                             [OpenID 1.0 FAPI 2.0 Message Signing]                             |
|                                             [FAPI 2.0] Attacker Model                                              |    Partial    |                             [OpenID 1.0 FAPI 2.0 Attacker Model]                              |
|                                       Authentication Method Reference Values                                       |   Complete    |                                           [RFC8176]                                           |
| Security Assertion Markup Language (SAML) 2.0 Profile for OAuth 2.0 Client Authentication and Authorization Grants |     None      |                                           [RFC7522]                                           |
|                                                JSON Web Token (JWT)                                                |   Complete    |                                           [RFC7519]                                           |

## Footnotes

[^1]:
    It should be noted the key type `Symmetric` nearly always uses a symmetric shared secret derived from the client
    secret, which means the client secret itself must be stored using a plaintext format.

[^2]:
    This algorithm is strongly discouraged due to concerns about its security and it is only supported for
    compatibility.

[^3]:
    This is [OpenID Certified™] by it being used within one or more conformance suites which have been
    [OpenID Certified™]. This specification may not have a direct certification process but reasonably should be
    assumed to be certified by the requirements of another certification process.

[^4]:
    The Resource Owner Password Grant is currently
    [heavily discouraged and deprecated](https://oauth.net/2/grant-types/password/) by the OAuth 2.0 specifications
    body, disallowed by
    [OAuth 2.0 Security Best Current Practice](https://datatracker.ietf.org/doc/html/rfc9700#name-resource-owner-password-cre),
    and being removed in [OAuth 2.1](https://oauth.net/2.1/) due to the poor security qualities it has. For these
    reasons Authelia has very intentionally decided not to implement this Grant Type.

[^5]:
    The `EdDSA` identifier from [RFC8037] does not identify which Edwards curve is in use and [RFC9864] Section 4.1.2
    has consequently deprecated it in the IANA registry in favor of the fully specified `Ed25519` identifier. Authelia
    accepts and advertises both identifiers for compatibility, and a key configured with either identifier satisfies a
    request for the other, however we recommend configuring `Ed25519`.

[ID Token]: https://openid.net/specs/openid-connect-core-1_0.html#IDToken
[Access Token]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.4
[Refresh Token]: https://openid.net/specs/openid-connect-core-1_0.html#RefreshTokens
[Claims]: https://openid.net/specs/openid-connect-core-1_0.html#Claims
[Claim]: https://openid.net/specs/openid-connect-core-1_0.html#Claims
[OAuth 2.0]: https://oauth.net/2/
[OpenID Connect 1.0]: https://openid.net/connect/
[OpenID Connect Discovery 1.0]: https://openid.net/specs/openid-connect-discovery-1_0.html
[OAuth 2.0 Authorization Server Metadata]: https://datatracker.ietf.org/doc/html/rfc8414
[JSON]: https://datatracker.ietf.org/doc/html/rfc8259
[JSON Web Token]: https://datatracker.ietf.org/doc/html/rfc7519
[JSON Web Key Set]: https://datatracker.ietf.org/doc/html/rfc7517#section-5
[Offline Access]: https://openid.net/specs/openid-connect-core-1_0.html#OfflineAccess
[Authorization]: https://openid.net/specs/openid-connect-core-1_0.html#AuthorizationEndpoint
[Authorization Endpoint]: https://openid.net/specs/openid-connect-core-1_0.html#AuthorizationEndpoint
[Token]: https://openid.net/specs/openid-connect-core-1_0.html#TokenEndpoint
[Token Endpoint]: https://openid.net/specs/openid-connect-core-1_0.html#TokenEndpoint
[UserInfo]: https://openid.net/specs/openid-connect-core-1_0.html#UserInfo
[UserInfo Endpoint]: https://openid.net/specs/openid-connect-core-1_0.html#UserInfo
[Device Authorization]: https://datatracker.ietf.org/doc/html/rfc8628
[Pushed Authorization Requests]: https://datatracker.ietf.org/doc/html/rfc9126
[Introspection]: https://datatracker.ietf.org/doc/html/rfc7662
[Revocation]: https://datatracker.ietf.org/doc/html/rfc7009
[Proof Key for Code Exchange]: https://www.rfc-editor.org/rfc/rfc7636.html
[Client Authentication]: https://datatracker.ietf.org/doc/html/rfc6749#section-2.3
[Client Type]: https://oauth.net/2/client-types/
[HTTP POST method]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Methods/POST
[RFC4122]: https://datatracker.ietf.org/doc/html/rfc4122
[RFC7636]: https://datatracker.ietf.org/doc/html/rfc7636
[RFC9126]: https://datatracker.ietf.org/doc/html/rfc9126
[RFC7519]: https://datatracker.ietf.org/doc/html/rfc7519
[RFC9068]: https://datatracker.ietf.org/doc/html/rfc9068
[JWT Profile for OAuth 2.0 Access Tokens]: https://oauth.net/2/jwt-access-tokens/
[RFC3987 Section 6.2.1: Simple String Comparison]: https://datatracker.ietf.org/doc/html/rfc3986#section-6.2.1
[JWT Secured Authorization Response Mode for OAuth 2.0 (JARM)]: https://openid.net/specs/oauth-v2-jarm.html
[RFC9207: OAuth 2.0 Authorization Server Issuer Identification]: https://datatracker.ietf.org/doc/html/rfc9207
[OpenID Connect 1.0 User Registration]: https://openid.net/specs/openid-connect-prompt-create-1_0.html
[FAPI 2.0]: https://oauth.net/fapi/
[OpenID 1.0 FAPI 2.0 Security Profile]: https://openid.bitbucket.io/fapi/fapi-2_0-security-profile.html
[OpenID 1.0 FAPI 2.0 Message Signing]: https://openid.bitbucket.io/fapi/fapi-2_0-message-signing.html
[OpenID 1.0 FAPI 2.0 Attacker Model]: https://openid.bitbucket.io/fapi/fapi-2_0-attacker-model.html
[OpenID Connect Core 1.0]: https://openid.net/specs/openid-connect-core-1_0.html
[OpenID Connect Dynamic Client Registration 1.0]: https://openid.net/specs/openid-connect-registration-1_0.html
[OpenID Connect Relying Party Metadata Choices 1.0]: https://openid.net/specs/openid-connect-rp-metadata-choices-1_0-final.html
[OpenID Connect RP-Initiated Logout 1.0]: https://openid.net/specs/openid-connect-rpinitiated-1_0.html
[OpenID Connect Session Management 1.0]: https://openid.net/specs/openid-connect-session-1_0.html
[OpenID Connect Front-Channel Logout 1.0]: https://openid.net/specs/openid-connect-frontchannel-1_0.html
[OpenID Connect Back-Channel Logout 1.0]: https://openid.net/specs/openid-connect-backchannel-1_0.html
[OpenID Connect Client-Initiated Backchannel Authentication Flow - Core 1.0]: https://openid.net/specs/openid-client-initiated-backchannel-authentication-core-1_0.html
[OpenID Shared Signals Framework 1.0]: https://openid.net/specs/openid-sharedsignals-framework-1_0-ID3.html
[OpenID Continuous Access Evaluation Profile 1.0]: https://openid.net/specs/openid-caep-1_0-ID2.html
[OpenID Connect for Identity Assurance 1.0]: https://openid.net/specs/openid-connect-4-identity-assurance-1_0.html
[CAEP Interoperability Profile 1.0]: https://openid.net/specs/openid-caep-interoperability-profile-1_0-ID1.html
[OAuth 2.0 Multiple Response Types]: https://openid.net/specs/oauth-v2-multiple-response-types-1_0.html
[OAuth 2.0 Form Post Response Mode]: https://openid.net/specs/oauth-v2-form-post-response-mode-1_0.html
[OAuth 2.0 Core]: https://oauth.net/2/
[OAuth 2.0 Token Revocation]: https://oauth.net/2/token-revocation/
[OAuth 2.0 Token Introspection]: https://oauth.net/2/token-introspection/
[OAuth 2.0 Token Exchange]: https://oauth.net/2/token-exchange/
[OAuth 2.0 Dynamic Client Registration]: https://oauth.net/2/dynamic-client-registration/
[OAuth 2.0 Dynamic Client Registration Management]: https://oauth.net/2/dynamic-client-management/
[OAuth 2.0 Pushed Authorization Requests]: https://oauth.net/2/pushed-authorization-requests/
[OAuth 2.0 Demonstrating Proof of Possession (DPoP)]: https://oauth.net/2/dpop/
[OAuth 2.0 Mutual-TLS Client Authentication and Certificate-Bound Access Tokens]: https://oauth.net/2/mtls/
[OAuth 2.0 JWT Profile for Access Tokens]: https://oauth.net/2/jwt-access-tokens/
[OAuth 2.0 for Native Apps]: https://oauth.net/2/native-apps/
[OAuth 2.0 Device Flow / OAuth 2.0 Device Authorization Grant]: https://oauth.net/2/device-flow/
[OAuth 2.0 Bearer Tokens]: https://oauth.net/2/bearer-tokens/
[OAuth 2.0 Assertion Framework for Client Authentication and Authorization Grants]: https://oauth.net/private-key-jwt/
[OAuth 2.0 Private Key JWT]: https://oauth.net/private-key-jwt/
[OAuth 2.0 Rich Authorization Requests]: https://oauth.net/2/rich-authorization-requests/
[OpenID 1.0 JARM]: https://openid.net/specs/oauth-v2-jarm.html
[RFC6749]: https://datatracker.ietf.org/doc/html/rfc6749
[RFC7009]: https://datatracker.ietf.org/doc/html/rfc7009
[RFC7662]: https://datatracker.ietf.org/doc/html/rfc7662
[RFC8252]: https://datatracker.ietf.org/doc/html/rfc8252
[RFC8628]: https://datatracker.ietf.org/doc/html/rfc8628
[RFC8693]: https://datatracker.ietf.org/doc/html/rfc8693
[RFC8414]: https://datatracker.ietf.org/doc/html/rfc8414
[RFC7591]: https://datatracker.ietf.org/doc/html/rfc7591
[RFC7592]: https://datatracker.ietf.org/doc/html/rfc7592
[RFC8705]: https://datatracker.ietf.org/doc/html/rfc8705
[RFC6750]: https://datatracker.ietf.org/doc/html/rfc6750
[RFC7521]: https://datatracker.ietf.org/doc/html/rfc7521
[RFC9101]: https://datatracker.ietf.org/doc/html/rfc9101
[RFC9701]: https://datatracker.ietf.org/doc/html/rfc9701
[RFC9207]: https://datatracker.ietf.org/doc/html/rfc9207
[RFC9449]: https://datatracker.ietf.org/doc/html/rfc9449
[RFC7523]: https://datatracker.ietf.org/doc/html/rfc7523
[RFC9396]: https://datatracker.ietf.org/doc/html/rfc9396
[RFC8707]: https://datatracker.ietf.org/doc/html/rfc8707
[RFC7522]: https://datatracker.ietf.org/doc/html/rfc7522
[RFC9470]: https://datatracker.ietf.org/doc/html/rfc9470
[RFC9728]: https://datatracker.ietf.org/doc/html/rfc9728
[RFC8037]: https://datatracker.ietf.org/doc/html/rfc8037
[RFC9864]: https://datatracker.ietf.org/doc/html/rfc9864
[Certified OpenID Providers & Profiles]: https://openid.net/certification/#OPENID-OP-P
[Certified OpenID Providers for Logout Profiles]: https://openid.net/certification/#OPENID-OP-LP
[OpenID Certified™]: https://openid.net/certification/
[OpenID Connect™ protocol]: https://openid.net/developers/how-connect-works/

---

<!-- source: integration/openid-connect/openid-connect-1.0-claims.md -->

# OpenID Connect 1.0 Claims

## Claims

The [OAuth 2.0] and [OpenID Connect 1.0] effectively names the individual content of a token as a [Claim]. Each [Claim]
can either be granted individually via:

1. The requested and granted [Scope] which generally makes the associated [Claim] values available at the [UserInfo]
   endpoint, **_not_** within the [ID Token].
2. The [Claims Parameter] which can request the authorization server explicitly
   include a [Claim] in the [ID Token] and/or [UserInfo] endpoint.

Authelia supports several claims related features:

1. The availability of the [Standard Claims] using the appropriate [scopes](#scope-definitions):
   - These claims come from the standard attributes available in the authentication backends, usually with the attribute
     of the same name.
2. The availability of creating your own [custom claims](#custom-claims) and [custom scopes](#custom-scopes).
3. The ability to create [Custom Attributes] to bolster the [custom claims](#custom-claims) functionality.
4. The ability to request individual claims by clients with the [Claims Parameter] assuming the client is allowed to
   request the specified claim.

Because Authelia supports the [Claims Parameter] the [ID Token] only returns claims in a way that is privacy and
security focused, resulting in a minimal [ID Token] which solely proves authorization occurred. This allows various
flows which require the relying party to share the [ID Token] with another party to prove they have been authorized, and
relies on the [Access Token] which should be kept completely private to request the additional granted claims from the
[UserInfo] endpoint.

The [Scope Definitions] indicate the default locations for a specific claim depending on the granted [Scope] when the
[Claims Parameter] is not used and the default behavior is not overridden by the registered client configuration.

[Scope Definitions]: #scope-definitions
[Scope]: https://openid.net/specs/openid-connect-core-1_0.html#ScopeClaims
[Claims Parameter]: https://openid.net/specs/openid-connect-core-1_0.html#ClaimsParameter

### Authentication Method References

Authelia currently supports adding the `amr` [Claim] to the [ID Token] utilizing the [RFC8176] Authentication Method
Reference values.

The values this [Claim] has, are not strictly defined by the [OpenID Connect 1.0] specification. As such, some backends
may
expect a specification other than [RFC8176] for this purpose. If you have such an application and wish for us to support
it then you're encouraged to create a [feature request](https://www.authelia.com/l/fr).

The [Authentication Method References Guide](../../reference/guides/authentication-method-references.md) has a list of
the potential values we place in the [Claim] and their meaning.

### Custom Claims

Authelia supports methods to define your own claims. These can either come from [Standard Attributes] or
[Custom Attributes]. These claims are delivered to relying parties either via an [ID Token] minted by Authelia or
via the User Information endpoint when requested with the [Access Token]. The claims are made available to clients by
assigning them to a custom scope, and then allowing that client to request that scope. Clients which are allowed to
request a claim by requested scope, are also able to request that same claim via the claims parameter.

In the example below we configure 6 elements.

1. The authentication backend is configured to provide the `extra_example` attribute.
2. The definitions section is configured to provide the `attribute_name` attribute.
3. The claims policy named `custom_claims_policy` is configured to provide two claims named `claim_name` and
   `extra_claim_name` which comes from the attributes named `attribute_name` and `extra_example` respectively.
4. The claims `claim_name` and `extra_claim_name` are then made available via the scope named `scope_name`.
5. The claims policy `custom_claims_policy` is assigned to the client with id `client_example_id`.
6. The custom scope named `scope_name` is permitted to be requested by the client with id `client_example_id` via the
   registered `scopes` which makes the claims available to the client via the `scope` or `claism` parameters.

```yaml
authentication_backend:
  ldap:
    attributes:
      extra:
        ## Gives Authelia access to a user attribute named 'extra_example'.
        extra_example:
          multi_valued: false
          value_type: 'string'
definitions:
  user_attributes:
    ## Gives Authelia access to a user attribute named 'attribute_name'.
    attribute_name:
      expression: '"attribute_name_users" in groups'
identity_providers:
  oidc:
    claims_policies:
      custom_claims_policy:
        custom_claims:
          ## Gives the 'custom_claims_policy' claim policy access to the 'claim_name' and 'extra_claim_name' claims.
          claim_name:
            attribute: 'attribute_name'
          extra_claim_name:
            attribute: 'extra_example'
    scopes:
      ## Gives the arbitrary scope 'scope_name` access to the 'claim_name' and 'extra_claim_name' claims.
      scope_name:
        claims:
          - 'claim_name'
          - 'extra_claim_name'
    clients:
      - client_id: 'client_example_id'
        ## Assigns the 'custom_claims_policy' claims policy to this client.
        claims_policy: 'custom_claims_policy'
        ## Allows this client to request the scope with the extra claims or the individual claims themselves.
        scopes:
          - 'scope_name'
```

#### Example Integrations

The following integrations leverage all or part of the custom claims functionality:

- [SFTPGo](clients/sftpgo/index.md)

### Restore Functionality Prior to Claims Parameter

The introduction of the claims parameter has removed most claims from the [ID Token] leaving it with only the claims
required by the specification for additional privacy and performance. It should also be noted that
[Requesting Claims using Scope Values](https://openid.net/specs/openid-connect-core-1_0.html#ScopeClaims) is expressly
expected to only make the claims available at the [UserInfo Endpoint]. This is because the Scope Values directly apply
to the [Access Token] when the flow would result in one. At the time of this writing the only time an [Access Token]
should not be returned while an [ID Token] is, is when using the Implicit Flow using the `response_type` value of
`id_token`.

This may not work for some relying parties which do not make requests to the [UserInfo Endpoint] which must contain most
or all claims, and they may additionally not support the claims parameter. We strongly recommend investigating if the
relying party can fix this bug on their end and add support the [UserInfo Endpoint] for the purpose of obtaining claims;
as this is very clearly a bug on their end. If you're more interested in why this is a bug or would like to pass it on
to the developers of the application you can see the [blog post](../../blog/technical-oidc-nuances) about it.

However we acknowledge this is not entirely possible in all situations due to projects that are no longer maintained or
don't have developers with enough time to work on these things, for this reason we allow administrators to make
adjustments to individual clients to work around this enhancement.

The following example is a claims policy which restores that behavior for those broken clients. Users may choose to
expand on this on their own as they desire. This example also shows how to apply this policy to a client using the
`claims_policy` option. This example restores all of the claims which were previously incorrectly present within
ID Tokens, it's recommended that users ascertain the exact claims necessary and only include those, adapting the example
as necessary.

We strongly recommend implementers use the standard process for obtaining the extra claims not generally intended to be
included in the [ID Token] by using the [Access Token] to obtain them from the [UserInfo Endpoint]. This process is
considered significantly more stable and forms the basis for the future guarantee. This option only exists as a
break-glass measure and is only offered on a best-effort basis.

```yaml
identity_providers:
  oidc:
    claims_policies:
      ## Creates the 'default' claims policy.
      default:
        id_token: ['rat', 'groups', 'email', 'email_verified', 'alt_emails', 'preferred_username', 'name']
    clients:
      - client_id: 'client_example_id'
        ## Assigns the 'default' claims policy to this client.
        claims_policy: 'default'
```

## Scope Definitions

The following scope definitions describe each scope supported and the associated effects including the individual claims
returned by granting this scope. By default, we do not issue any claims which reveal the users identity which allows
administrators semi-granular control over which claims the client is entitled to.

### openid

This scope implements specific functionality. Specifically it is the scope which enables [OpenID Connect 1.0] and
the [OpenID Connect 1.0] specific semantics like returning an [ID Token], specific parameters that are only available
in [OpenID Connect 1.0], etc.

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
The combination of the issuer (i.e. `iss`) [Claim](https://openid.net/specs/openid-connect-core-1_0.html#Claims) and
subject (i.e. `sub`) [Claim](https://openid.net/specs/openid-connect-core-1_0.html#Claims) are utilized to uniquely
identify a
user and per the specification the only reliable way to do so as they are guaranteed to be a unique combination. As such
this is the supported method for linking an account to Authelia. The `preferred_username` and `email` claims from the
`profile` and `email` scopes respectively should only be utilized for provisioning a new account.

In addition, the `sub` [Claim](https://openid.net/specs/openid-connect-core-1_0.html#Claims) utilizes
a [RFC4122](https://datatracker.ietf.org/doc/html/rfc4122) UUID V4 to identify the individual user as per the
[Subject Identifier Types](https://openid.net/specs/openid-connect-core-1_0.html#SubjectIDTypes) section of
the [OpenID Connect 1.0](https://openid.net/connect/) specification.
{{< /callout >}}

|  [Claim]  |   JWT Type    | Authelia Attribute | Default Location |                         Description                         |
| :-------: | :-----------: | :----------------: | :--------------: | :---------------------------------------------------------: |
|    iss    |    string     |      hostname      |    [ID Token]    |             The issuer name, determined by URL              |
|    jti    | string(uuid)  |       _N/A_        |    [ID Token]    |     A [RFC4122] UUID V4 representing the JWT Identifier     |
|    sub    | string(uuid)  |     opaque id      |    [ID Token]    |    A [RFC4122] UUID V4 linked to the user who logged in     |
|    aud    | array[string] |       _N/A_        |    [ID Token]    |                          Audience                           |
|    exp    |    number     |       _N/A_        |    [ID Token]    |                           Expires                           |
|    iat    |    number     |       _N/A_        |    [ID Token]    |             The time when the token was minted              |
| auth_time |    number     |       _N/A_        |    [ID Token]    |        The time the user authenticated with Authelia        |
|   nonce   |    string     |       _N/A_        |    [ID Token]    |        The time the user authenticated with Authelia        |
|    amr    | array[string] |       _N/A_        |    [ID Token]    | An [RFC8176] list of authentication method reference values |
|    azp    |    string     |    id (client)     |    [ID Token]    |                    The authorized party                     |
|    rat    |    number     |       _N/A_        |    [UserInfo]    |        The time when the authorization was requested        |
|   scope   |    string     |       scopes       |    [UserInfo]    |              Granted scopes (space delimited)               |
|    scp    | array[string] |       scopes       |    [UserInfo]    |                       Granted scopes                        |
| client_id |    string     |    id (client)     |    [UserInfo]    |                        The client id                        |

### offline_access

This scope is a special scope designed to allow applications to obtain a [Refresh Token] which allows extended access to
an application on behalf of a user. A [Refresh Token] is a special [Access Token] that allows refreshing previously
issued token credentials via the [Refresh Flow], effectively allowing the relying party to request that new tokens be
periodically minted and granted.

As per [OpenID Connect 1.0] Section 11 [Offline Access] can only be granted during the [Authorization Code Flow] or a
As per [OpenID Connect 1.0] Section 11, [Offline Access] can only be granted during the [Authorization Code Flow] or a
[Hybrid Flow]. The [Refresh Token] will only ever be returned by the [Token Endpoint] when all the following are
true:

1. The client is exchanging a [OAuth 2.0 Authorization Code].
2. The client is permitted to request [Offline Access], i.e., it is explicitly configured with the `offline_access` scope.
3. The client is permitted to use [Refresh Tokens] i.e. it is explicitly configured with the `refresh_token`
   [Grant Type](introduction.md#grant-types).
4. The resource owner has explicitly provided consent in one of the following scenarios:
   1. During the process of completing the current flow.
   2. During the process of completing a previous flow and requested that this decision is remembered, and the decision
      is still relevant (i.e. not expired and matches the access level requested).

Generally unless an application supports this and actively requests this scope they should not be granted this scope via
the client configuration.

It is also important to note that we treat a [Refresh Token] as single-use, and we mint and grant a new [Refresh Token]
during the [Refresh Flow] (i.e., [Refresh Token] Rotation). This aligns with the
[Refresh Token Protection](https://datatracker.ietf.org/doc/html/rfc9700#refresh_token_protection) recommendations
from [RFC9700].

### profile

This scope allows the client to access the profile information the authentication backend reports about the user.

|      [Claim]       | JWT Type | Authelia Attribute | Default Location |               Description                |
| :----------------: | :------: | :----------------: | :--------------: | :--------------------------------------: |
|        name        |  string  |    display_name    |    [UserInfo]    |          The users display name          |
|    family_name     |  string  |    family_name     |    [UserInfo]    |          The users family name           |
|     given_name     |  string  |     given_name     |    [UserInfo]    |           The users given name           |
|    middle_name     |  string  |    middle_name     |    [UserInfo]    |          The users middle name           |
|      nickname      |  string  |      nickname      |    [UserInfo]    |            The users nickname            |
| preferred_username |  string  |      username      |    [UserInfo]    | The username the user used to login with |
|      profile       |  string  |      profile       |    [UserInfo]    |          The users profile URL           |
|      picture       |  string  |      picture       |    [UserInfo]    |          The users picture URL           |
|      website       |  string  |      website       |    [UserInfo]    |          The users website URL           |
|       gender       |  string  |       gender       |    [UserInfo]    |             The users gender             |
|     birthdate      |  string  |     birthdate      |    [UserInfo]    |           The users birthdate            |
|      zoneinfo      |  string  |      zoneinfo      |    [UserInfo]    |            The users zoneinfo            |
|       locale       |  string  |       locale       |    [UserInfo]    |             The users locale             |

### email

This scope allows the client to access the email information the authentication backend reports about the user.

|    [Claim]     |   JWT Type    | Authelia Attribute | Default Location |                        Description                        |
| :------------: | :-----------: | :----------------: | :--------------: | :-------------------------------------------------------: |
|     email      |    string     |      email[0]      |    [UserInfo]    |       The first email address in the list of emails       |
| email_verified |     bool      |       _N/A_        |    [UserInfo]    | If the email is verified, assumed true for the time being |
|   alt_emails   | array[string] |     email[1:]      |    [UserInfo]    |  All email addresses that are not in the email JWT field  |

### address

This scope allows the client to access the address information the authentication backend reports about the user. See
the [Address Claim](https://openid.net/specs/openid-connect-core-1_0.html#AddressClaim) definition for information on
the format of this claim.

| [Claim] | JWT Type | Authelia Attribute | Default Location |          Description          |
| :-----: | :------: | :----------------: | :--------------: | :---------------------------: |
| address |  object  |      various       |    [UserInfo]    | The users address information |

The following table indicates the various sub-claims within the address claim.

|    [Claim]     | JWT Type | Authelia Attribute |                       Description                       |
| :------------: | :------: | :----------------: | :-----------------------------------------------------: |
| street_address |  string  |   street_address   |                The users street address                 |
|    locality    |  string  |      locality      |             The users locality such as city             |
|     region     |  string  |       region       | The users region such as state, province, or prefecture |
|  postal_code   |  string  |    postal_code     |                   The users postcode                    |
|    country     |  string  |      country       |                    The users country                    |

### phone

This scope allows the client to access the address information the authentication backend reports about the user.

|        [Claim]        | JWT Type |       Authelia Attribute       | Default Location |                                              Description                                              |
| :-------------------: | :------: | :----------------------------: | :--------------: | :---------------------------------------------------------------------------------------------------: |
|     phone_number      |  string  | phone_number + phone_extension |    [UserInfo]    | The combination of the users phone number and extension in the format specified in OpenID Connect 1.0 |
| phone_number_verified | boolean  |              N/A               |    [UserInfo]    |                        Currently returns true if the phone number has a value.                        |

### groups

This scope includes the groups the authentication backend reports the user is a member of in the [Claims] of the
[ID Token].

| [Claim] |   JWT Type    | Authelia Attribute | Default Location |                                               Description                                               |
| :-----: | :-----------: | :----------------: | :--------------: | :-----------------------------------------------------------------------------------------------------: |
| groups  | array[string] |       groups       |    [UserInfo]    | List of user's groups discovered via [authentication](../../configuration/first-factor/introduction.md) |

### Special Scopes

The following scopes represent special permissions granted to a specific token.

#### authelia.bearer.authz

This scope allows the granted access token to be utilized with the bearer authorization scheme on endpoints protected
via Authelia.

The specifics about this scope are discussed in the
[OAuth 2.0 Bearer Token Usage for Authorization Endpoints](oauth-2.0-bearer-token-usage.md#authorization-endpoints)
guide.

#### authelia.pam

This scope is consumed by the [pam_authelia](https://github.com/authelia/pam) PAM module to authenticate Linux
system logins (e.g. SSH, console) against Authelia using the OAuth 2.0 Device Authorization Grant flow. When granted,
the issued tokens carry the `authelia.pam.username` claim which `pam_authelia` matches against the local Linux username
to defend against confused-deputy attacks where one Authelia user approves another user's login.

Unlike the other special scopes, `authelia.pam` is user-customizable: claims attached to it via
[Scopes](../../configuration/identity-providers/openid-connect/provider.md#scopes) are added on top of the built-in
`authelia.pam.username` claim, allowing operators to project additional user attributes into the access token or
[UserInfo] response for use by downstream PAM-aware tooling.

[OAuth 2.0]: https://oauth.net/2/
[OpenID Connect 1.0]: https://openid.net/connect/
[ID Token]: https://openid.net/specs/openid-connect-core-1_0.html#IDToken
[Access Token]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.4
[Refresh Token]: https://openid.net/specs/openid-connect-core-1_0.html#RefreshTokens
[Refresh Tokens]: https://openid.net/specs/openid-connect-core-1_0.html#RefreshTokens
[Claims]: https://openid.net/specs/openid-connect-core-1_0.html#Claims
[Standard Claims]: https://openid.net/specs/openid-connect-core-1_0.html#StandardClaims
[Claim]: https://openid.net/specs/openid-connect-core-1_0.html#Claims
[Offline Access]: https://openid.net/specs/openid-connect-core-1_0.html#OfflineAccess
[UserInfo Endpoint]: https://openid.net/specs/openid-connect-core-1_0.html#UserInfo
[Standard Attributes]: ../../reference/guides/attributes.md#standard-attributes
[Custom Attributes]: ../../reference/guides/attributes.md#custom-attributes
[Authorization Code Flow]: https://openid.net/specs/openid-connect-core-1_0.html#CodeFlowAuth
[Hybrid Flow]: https://openid.net/specs/openid-connect-core-1_0.html#HybridFlowAuth
[Refresh Flow]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.5
[Token Endpoint]: https://openid.net/specs/openid-connect-core-1_0.html#TokenEndpoint
[UserInfo]: https://openid.net/specs/openid-connect-core-1_0.html#UserInfo
[RFC4122]: https://datatracker.ietf.org/doc/html/rfc4122
[RFC8176]: https://datatracker.ietf.org/doc/html/rfc8176
[OAuth 2.0 Authorization Code]: https://datatracker.ietf.org/doc/html/rfc6749#section-1.3.1
[RFC9700]: https://datatracker.ietf.org/doc/html/rfc9700/

---

<!-- source: integration/proxies/_index.md -->

# Proxies

---

<!-- source: integration/proxies/caddy.md -->

# Caddy

[Caddy] is a reverse proxy supported by **Authelia**.

**Authelia** offers integration support for the official forward auth integration method Caddy provides, we don't
officially support any plugin that supports this though we don't specifically prevent such plugins working and there may
be plugins that work fine provided they support the forward authentication specification correctly.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Requirements

You need the following to run **Authelia** with [Caddy]:

- [Caddy] [v2.5.1](https://github.com/caddyserver/caddy/releases/tag/v2.5.1) or greater

## Trusted Proxies and Integration Security

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
In addition to this section which is important to read, you should read the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
and perform the validation steps as part of your regular security validation routine when using this integration.
{{< /callout >}}

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

_**Important:** The included example is **NOT** meant for production use. It's used expressly as an example to showcase
how you can configure multiple IP ranges. You should customize this example to fit your specific architecture and needs.
You should only include the specific IP address ranges of the trusted proxies within your architecture and should not
trust entire subnets unless that subnet only has trusted proxies and no other services._

[Caddy] by default doesn't trust any other proxies and removes potentially fabricated headers that are likely to lead
to security issues, and it is difficult to configure this incorrectly. This is an important security feature that is
common with proxies with good security practices.

You should read the [Caddy Trusted Proxies Documentation] as part of configuring this. It's important to ensure you take
the time to configure this carefully and correctly.

In the example, we have a commented [trusted_proxies] directive, which shows an example of adding the following networks
to the trusted proxy list in [Caddy]:

- 10.0.0.0/8
- 172.16.0.0/12
- 192.168.0.0/16
- fc00::/7

## Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - you're using a different container name
    - you deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - you have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
- All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
  - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
    just testing or you want to use that specific domain

## Implementation

[Caddy] utilizes the [ForwardAuth](../../reference/guides/proxy-authorization.md#forwardauth) Authz implementation. The
associated [Metadata](../../reference/guides/proxy-authorization.md#forwardauth-metadata) should be considered required.

The examples below assume you are using the default
[Authz Endpoints Configuration](../../configuration/miscellaneous/server-endpoints-authz.md) or one similar to the
following minimal configuration:

```yaml {title="configuration.yml"}
server:
  endpoints:
    authz:
      forward-auth:
        implementation: 'ForwardAuth'
```

The examples below also assume you are using the modern
[Session Configuration](../../configuration/session/introduction.md) which includes the `domain`, `authelia_url`, and
`default_redirection_url` as a subkey of the `session.cookies` key as a list item. Below is an example of the modern
configuration as well as the legacy configuration for context.

{{< sessionTabs "Generate Random Password" >}}
{{< sessionTab "Modern" >}}

```yaml {title="configuration.yml"}
session:
  cookies:
    - domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
      authelia_url: 'https://{{</* sitevar name="subdomain-authelia" nojs="auth" */>}}.{{</* sitevar name="domain" nojs="example.com" */>}}'
      default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< sessionTab "Legacy" >}}

```yaml {title="configuration.yml"}
default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
session:
  domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< /sessionTabs >}}

## Configuration

Below you will find commented examples of the following configuration:

- Authelia Portal
- Protected Endpoint (Nextcloud)

### Basic examples

This example is the preferred example for integration with [Caddy]. There is an [advanced example](#advanced-example)
but we _**strongly urge**_ anyone who needs to use this for a particular reason to either reach out to us or Caddy for
support to ensure the basic example covers your use case in a secure way.

#### Subdomain

```caddyfile
## Uncomment & adjust the following line to configure specific ranges which should be considered as trustworthy.
## It is important to read the following document before enabling this section:
##     https://www.authelia.com/integration/proxies/caddy/#trusted-proxies-and-integration-security
# trusted_proxies 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16 fc00::/7

# Authelia Portal.
{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}} {
        reverse_proxy {{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}
}

# Protected Endpoint.
nextcloud.{{< sitevar name="domain" nojs="example.com" >}} {
        forward_auth {{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}} {
                uri /api/authz/forward-auth
                ## The following commented line is for configuring the Authelia URL in the proxy. We strongly suggest
                ## this is configured in the Session Cookies section of the Authelia configuration.
                # uri /api/authz/forward-auth?authelia_url=https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/
                copy_headers Remote-User Remote-Groups Remote-Email Remote-Name
        }

        reverse_proxy nextcloud:80
}
```

#### Subpath

_**Important:** In order to use a subpath, you must also update your Authelia
[server address configuration](../../configuration/miscellaneous/server.md#address) to listen on the new endpoint._

{{< details "Caddyfile" >}}

```caddyfile
## Uncomment & adjust the following line to configure specific ranges which should be considered as trustworthy.
## It is important to read the following document before enabling this section:
##     https://www.authelia.com/integration/proxies/caddy/#trusted-proxies-and-integration-security
# trusted_proxies 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16 fc00::/7

{{</* sitevar name="domain" nojs="example.com" */>}} {
        # Authelia Portal.
        @authelia path /authelia /authelia/*
        handle @authelia {
                reverse_proxy {{</* sitevar name="host" nojs="authelia" */>}}:{{</* sitevar name="port" nojs="9091" */>}}
        }

        # Protected Endpoint.
        @nextcloud path /nextcloud /nextcloud/*
        handle @nextcloud {
                forward_auth {{</* sitevar name="host" nojs="authelia" */>}}:{{</* sitevar name="port" nojs="9091" */>}} {
                        uri /api/authz/forward-auth?authelia_url=https://{{</* sitevar name="domain" nojs="example.com" */>}}/authelia/
                        copy_headers Remote-User Remote-Groups Remote-Email Remote-Name
                }

                reverse_proxy nextcloud:80
        }
}
```

{{< /details >}}

### Advanced examples

#### Removing the Authelia Session Header

Some users may wish to prevent the Authelia session cookie from reaching the backend. It's theoretically possible to
remove that value from the Cookie header. While this is untested, it's likely the following example, which includes a
[header_up] directive will remove that value from the Cookie header provided the configured name for the cookie is
`authelia_session`:

```Caddyfile
nextcloud.{{< sitevar name="domain" nojs="example.com" >}} {
        forward_auth {{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}} {
                uri /api/authz/forward-auth
                copy_headers Remote-User Remote-Groups Remote-Email Remote-Name
        }

        reverse_proxy nextcloud:80 {
                header_up Cookie "authelia_session=[^;]+" "authelia_session=_"
        }
}
```

#### Explicit Forward Auth

The advanced example allows for more flexible customization, however the [basic example](#basic-examples) should be
preferred in _most_ situations. If you are unsure of what you're doing please don't use this method.

_**Important:** Making a mistake when configuring the advanced example could lead to authentication bypass or errors._

{{< details "Caddyfile" >}}

```caddyfile
## Uncomment & adjust the following line to configure specific ranges which should be considered as trustworthy.
## It is important to read the following document before enabling this section:
##     https://www.authelia.com/integration/proxies/caddy/#trusted-proxies-and-integration-security
# trusted_proxies 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16 fc00::/7

# Authelia Portal.
{{</* sitevar name="subdomain-authelia" nojs="auth" */>}}.{{</* sitevar name="domain" nojs="example.com" */>}} {
        reverse_proxy {{</* sitevar name="host" nojs="authelia" */>}}:{{</* sitevar name="port" nojs="9091" */>}}
}

# Protected Endpoint.
nextcloud.{{</* sitevar name="domain" nojs="example.com" */>}} {
        reverse_proxy {{</* sitevar name="host" nojs="authelia" */>}}:{{</* sitevar name="port" nojs="9091" */>}} {
                method GET
                rewrite "/api/authz/forward-auth?authelia_url=https://{{</* sitevar name="subdomain-authelia" nojs="auth" */>}}.{{</* sitevar name="domain" nojs="example.com" */>}}/"

                header_up X-Forwarded-Method {method}
                header_up X-Forwarded-URI {uri}

                ## If the auth request:
                ##   1. Responds with a status code IN the 200-299 range.
                ## Then:
                ##   1. Proxy the request to the backend.
                ##   2. Copy the relevant headers from the auth request and provide them to the backend.
                @good status 2xx
                handle_response @good {
                        request_header Remote-User {http.reverse_proxy.header.Remote-User}
                        request_header Remote-Groups {http.reverse_proxy.header.Remote-Groups}
                        request_header Remote-Email {http.reverse_proxy.header.Remote-Email}
                        request_header Remote-Name {http.reverse_proxy.header.Remote-Name}
                }
        }

        reverse_proxy nextcloud:80
}
```

{{< /details >}}

## See Also

- [Caddy General Documentation](https://caddyserver.com/docs/)
- [Caddy Forward Auth Documentation]
- [Caddy Trusted Proxies Documentation]
- [Caddy Trusted Proxies Documentation (Global)]
- [Caddy Snippet] Documentation
- [Forwarded Headers]

[Caddy]: https://caddyserver.com
[Caddy Snippet]: https://caddyserver.com/docs/caddyfile/concepts#snippets
[Caddy Forward Auth Documentation]: https://caddyserver.com/docs/caddyfile/directives/forward_auth
[Caddy Trusted Proxies Documentation]: https://caddyserver.com/docs/caddyfile/directives/reverse_proxy#trusted_proxies
[Caddy Trusted Proxies Documentation (Global)]: https://caddyserver.com/docs/caddyfile/options#trusted-proxies
[Forwarded Headers]: forwarded-headers
[trusted_proxies]: https://caddyserver.com/docs/caddyfile/options#trusted-proxies
[header_up]: https://caddyserver.com/docs/caddyfile/directives/reverse_proxy#header_up
[forward_auth]: https://caddyserver.com/docs/caddyfile/directives/forward_auth

---

<!-- source: integration/proxies/envoy.md -->

# Envoy

[Envoy] is supported by **Authelia**.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Trusted Proxies and Integration Security

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
In addition to this section which is important to read, you should read the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
and perform the validation steps as part of your regular security validation routine when using this integration.
{{< /callout >}}

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

_**Important:** The included example is **NOT** meant for production use. It's used expressly as an example to showcase
how you can configure multiple IP ranges. You should customize this example to fit your specific architecture and needs.
You should only include the specific IP address ranges of the trusted proxies within your architecture and should not
trust entire subnets unless that subnet only has trusted proxies and no other services._

## Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - you're using a different container name
    - you deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - you have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
- All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
  - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
    just testing or you want to use that specific domain

## Implementation

[Envoy] utilizes the [ExtAuthz](../../reference/guides/proxy-authorization.md#extauthz) Authz implementation. The
associated [Metadata](../../reference/guides/proxy-authorization.md#extauthz-metadata) should be considered required.

The examples below assume you are using the default
[Authz Endpoints Configuration](../../configuration/miscellaneous/server-endpoints-authz.md) or one similar to the
following minimal configuration:

```yaml {title="configuration.yml"}
server:
  endpoints:
    authz:
      ext-authz:
        implementation: 'ExtAuthz'
```

The examples below also assume you are using the modern
[Session Configuration](../../configuration/session/introduction.md) which includes the `domain`, `authelia_url`, and
`default_redirection_url` as a subkey of the `session.cookies` key as a list item. Below is an example of the modern
configuration as well as the legacy configuration for context.

{{< sessionTabs "Generate Random Password" >}}
{{< sessionTab "Modern" >}}

```yaml {title="configuration.yml"}
session:
  cookies:
    - domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
      authelia_url: 'https://{{</* sitevar name="subdomain-authelia" nojs="auth" */>}}.{{</* sitevar name="domain" nojs="example.com" */>}}'
      default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< sessionTab "Legacy" >}}

```yaml {title="configuration.yml"}
default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
session:
  domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< /sessionTabs >}}

## Configuration

Below you will find commented examples of the following configuration:

- Authelia Portal
- Protected Endpoint (Nextcloud)

### Example

Support for [Envoy] is possible with Authelia v4.37.0 and higher via the [Envoy] proxy [external authorization] filter.

[external authorization]: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_authz/v3/ext_authz.proto.html#extensions-filters-http-ext-authz-v3-extauthz

```yaml {title="compose.yml"}
---
networks:
  net:
    driver: 'bridge'
services:
  envoy:
    container_name: 'envoy'
    image: 'envoyproxy/envoy:v1.24'
    restart: 'unless-stopped'
    networks:
      net: {}
    ports:
      - '80:8080'
      - '443:8443'
    volumes:
      - '${PWD}/data/envoy/envoy.yaml:/etc/envoy/envoy.yaml'
      - '${PWD}/data/certificates:/certificates'
  authelia:
    container_name: '{{< sitevar name="host" nojs="authelia" >}}'
    image: 'authelia/authelia'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/authelia/config:/config'
    environment:
      TZ: 'Australia/Melbourne'
  nextcloud:
    container_name: 'nextcloud'
    image: 'linuxserver/nextcloud'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/nextcloud/config:/config'
      - '${PWD}/data/nextcloud/data:/data'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
```

```yaml {title="envoy.yml"}
static_resources:
  listeners:
    - name: 'listener_http'
      address:
        socket_address:
          address: '0.0.0.0'
          port_value: 8080
      filter_chains:
        - filters:
            - name: 'envoy.filters.network.http_connection_manager'
              typed_config:
                "@type": 'type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager'
                codec_type: 'auto'
                stat_prefix: 'ingress_http'
                route_config:
                  name: 'local_route'
                  virtual_hosts:
                    - name: 'backend'
                      domains: ['*']
                      routes:
                        - match:
                            prefix: '/'
                          redirect:
                            https_redirect: true
                  http_filters:
                    - name: 'envoy.filters.http.router'
                      typed_config:
                        "@type": 'type.googleapis.com/envoy.extensions.filters.http.router.v3.Router'
    - name: 'listener_https'
      address:
        socket_address:
          address: '0.0.0.0'
          port_value: 8443
      filter_chains:
        - filters:
            - name: 'envoy.filters.network.http_connection_manager'
              typed_config:
                "@type": 'type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager'
                stat_prefix: 'ingress_http'
                use_remote_address: true
                skip_xff_append: false
                route_config:
                  name: 'local_route'
                  virtual_hosts:
                    - name: 'whoami_service'
                      domains: ['nextcloud.{{< sitevar name="domain" nojs="example.com" >}}']
                      routes:
                        - match:
                            prefix: '/'
                          route:
                            cluster: 'nextcloud'
                    - name: 'authelia_service'
                      domains: ['{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}']
                      typed_per_filter_config:
                        envoy.filters.http.ext_authz:
                          "@type": 'type.googleapis.com/envoy.extensions.filters.http.ext_authz.v3.ExtAuthzPerRoute'
                          disabled: true
                      routes:
                        - match:
                            prefix: '/'
                          route:
                            cluster: 'authelia'
                http_filters:
                  - name: 'envoy.filters.http.ext_authz'
                    typed_config:
                      "@type": 'type.googleapis.com/envoy.extensions.filters.http.ext_authz.v3.ExtAuthz'
                      transport_api_version: 'v3'
                      allowed_headers:
                        patterns:
                          - exact: 'authorization'
                          - exact: 'proxy-authorization'
                          - exact: 'accept'
                          - exact: 'cookie'
                          - exact: 'location'
                      http_service:
                        path_prefix: '/api/authz/ext-authz/'
                        server_uri:
                          uri: '{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}'
                          cluster: 'authelia'
                          timeout: '0.25s'
                        authorization_request:
                          allowed_headers:
                            patterns:
                              - exact: 'authorization'
                              - exact: 'proxy-authorization'
                              - exact: 'accept'
                              - exact: 'cookie'
                              - exact: 'location'
                          headers_to_add:
                            - key: 'X-Forwarded-Proto'
                              value: '%REQ(:SCHEME)%'
                            ## The following commented lines are for configuring the Authelia URL in the proxy. We
                            ## strongly suggest this is configured in the Session Cookies section of the Authelia configuration.
                            # - key: X-Authelia-URL
                            #   value: https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}
                        authorization_response:
                          allowed_upstream_headers:
                            patterns:
                              - prefix: 'remote-'
                              - prefix: 'authelia-'
                          allowed_client_headers:
                            patterns:
                              - exact: 'set-cookie'
                          allowed_client_headers_on_success:
                            patterns:
                              - exact: 'set-cookie'
                      failure_mode_allow: false
                  - name: 'envoy.filters.http.router'
                    typed_config:
                      "@type": 'type.googleapis.com/envoy.extensions.filters.http.router.v3.Router'
  clusters:
    - name: 'nextcloud'
      connect_timeout: '0.25s'
      type: 'logical_dns'
      dns_lookup_family: 'v4_only'
      lb_policy: 'round_robin'
      load_assignment:
        cluster_name: 'nextcloud'
        endpoints:
          - lb_endpoints:
              - endpoint:
                  address:
                    socket_address:
                      address: 'nextcloud'
                      port_value: 80
    - name: 'authelia'
      connect_timeout: '0.25s'
      type: 'logical_dns'
      dns_lookup_family: 'v4_only'
      lb_policy: 'round_robin'
      load_assignment:
        cluster_name: 'authelia'
        endpoints:
          - lb_endpoints:
              - endpoint:
                  address:
                    socket_address:
                      address: 'authelia'
                      port_value: 9091
layered_runtime:
  layers:
    - name: 'static_layer_0'
      static_layer:
        envoy:
          resource_limits:
            listener:
              example_listener_name:
                connection_limit: 10000
        overload:
          global_downstream_max_connections: 50000
```

## Kubernetes

Authelia supports some of the [Envoy] based Kubernetes Ingresses such as [Envoy Gateway](../kubernetes/envoy/gateway.md)
and [Istio](../kubernetes/envoy/istio.md). To see the full list see the
[Kubernetes Integration Guide](../kubernetes/envoy/introduction.md).

## See Also

- [Envoy External Authorization Documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_authz/v3/ext_authz.proto.html#extensions-filters-http-ext-authz-v3-extauthz)
- [Forwarded Headers]

[Envoy]: https://www.envoyproxy.io/
[Forwarded Headers]: forwarded-headers

---

<!-- source: integration/proxies/forwarded-headers/index.md -->

# Forwarded Headers

The`X-Forwarded-*` headers presented to **Authelia** must be from trusted sources. As such you must ensure that the
reverse proxies and load balancers utilized with **Authelia** are configured to remove and replace specific headers when
they come directly from clients and not from proxies in your trusted environment.

Some proxies require users explicitly configure the proxy to trust another proxy, however some implicitly trust all
headers regardless of the source so you will have to manually configure them.

## Network Rules

In particular this is important for [Access Control Rules](../../../configuration/security/access-control.md#rules) as
the [network criteria](../../../configuration/security/access-control.md#networks) relies on the [X-Forwarded-For]
header. This header is expected to have a true representation of the client's actual IP address.

If this is not removed from non-trusted proxies a user could theoretically hijack any rule that contains this criteria
to potentially skip an authentication criteria depending on how it is configured.

## Cloud Proxies

In addition to configuring your own proxies to remove this header from untrusted sources, when using a cloud proxy like
[Cloudflare](#cloudflare) you must ensure they do this or you configure a rule to do it. We aim to have documentation
in this section for cloud proxies that do this, but you should test this yourself and check the documentation for the
cloud proxy.

In addition to this it's important if you wish to preserve the clients actual IP address that you trust the IP addresses
of the cloud proxy in your on-premise proxies. If you don't do this most if not all proxies configured as per our guides
will remove the header and everyone external will appear to come from a proxies source IP address rather than their real
IP address in both logging and access control.

These same rules apply to any off-site hosted proxy or load balancing solution that alters the source IP address.

### Cloudflare

[Cloudflare] adds the [X-Forwarded-For] header if it does not exist, and if it does exist it will just append another IP
to it. This means a client can forge their remote IP address with the most widely accepted remote IP header out of the
box.

#### Remove Client IPs from X-Forwarded-For Header

[Cloudflare] has managed rules with one of them removing client IPs from the X-Forwarded-For header. ***Please Note:** This is by no means an
exhaustive guide on using [Cloudflare] managed transforms, however it's enough to configure this rule which should
achieve a secure result. Please see the [Cloudflare] documentation on
[managed transforms](https://developers.cloudflare.com/rules/transform/managed-transforms/) for more information._

##### Method 1 Steps

`Rules → Overview → Create rule → Request Header Transform Rule`

{{< figure
src="cloudflare.png"
alt="Image of Cloudflare dashboard with steps 1 to 4 labeled"
width="736"
caption="Steps 1 - 4: Image of Cloudflare dashboard with steps 1 to 4 labeled for method 1"
title="Steps 1 - 4: Image of Cloudflare dashboard with steps 1 to 4 labeled for method 1" >}}

#### Allow Trusted IPs to Add Client IPs to X-Forwarded-For Header

The Managed Transforms option removes visitor IP values from the X-Forwarded-For header regardless of if it originates from a trusted source. If you wish to allow certain IPs to be included in this header, you will need to create a Transform Rule under Overview. *Please Note: This is by no means an exhaustive guide on using Cloudflare transform rules, however it's enough to configure this rule which should achieve a secure result. Please refer to the Cloudflare documentation on [transform rules](https://developers.cloudflare.com/rules/transform/) for more information._

##### Method 2 Steps

1. On the left sidebar, click `Rules`.
2. Click `Overview`.
3. Scroll down to `Request Header Transform Rules` and click `Create rule`.
4. Set the `Rule name` to something appropriate like `Remove X-Forwarded-For Header`.
5. Set the `Field` option in the `When incoming requests match` section to `IP Source Address`.
6. Set the `Operator` option in the `When incoming requests match` section to `does not equal`.
7. Set the `Value` option in the `When incoming requests match` section to any of the IP addresses you trust.
8. Set the `Then` section dropdown to `Remove`.
9. Set the `Then` section Header name to `X-Forwarded-For`.
10. Click `Deploy`.

{{< figure
src="cloudflare2.png"
alt="Image of Cloudflare dashboard with steps 1 to 3 labeled"
width="736"
caption="Steps 1 - 3: Image of Cloudflare dashboard with steps 1 to 3 labeled for method 2"
title="Steps 1 - 3: Image of Cloudflare dashboard with steps 1 to 3 labeled for method 2" >}}

{{< figure
src="cloudflare3.png"
alt="Image of Cloudflare dashboard with steps 4 to 10 labeled"
width="736"
caption="Steps 4 - 10: Image of Cloudflare dashboard with steps 4 to 10 labeled for method 2"
title="Steps 4 - 10: Image of Cloudflare dashboard with steps 4 to 10 labeled for method 2" >}}

Cloudflare publishes its IP address ranges publicly at the easy to remember address
[https://www.cloudflare.com/ips/](https://www.cloudflare.com/ips/). You should use this with the trusted proxies section
of your relevant proxy to ensure it's trusted if you intend to use Cloudflare.

[X-Forwarded-For]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Forwarded-For
[Cloudflare]: https://www.cloudflare.com

---

<!-- source: integration/proxies/haproxy.md -->

# HAProxy

[HAProxy] is a reverse proxy supported by **Authelia**.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Requirements

You need the following to run **Authelia** with [HAProxy]:

- [HAProxy] 1.8.4+ (2.2.0+ recommended)
  \-`USE_LUA=1` set at compile time
  - [haproxy-lua-http](https://github.com/haproxytech/haproxy-lua-http) must be available within the Lua path
    - A `json` library within the Lua path (dependency of haproxy-lua-http, usually found as OS package `lua-json`)
    - With [HAProxy] 2.1.3+ you can use the `lua-prepend-path` configuration option to specify the search path
  - [haproxy-auth-request](https://github.com/TimWolla/haproxy-auth-request/blob/master/auth-request.lua)

## Trusted Proxies and Integration Security

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
In addition to this section which is important to read, you should read the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
and perform the validation steps as part of your regular security validation routine when using this integration.
{{< /callout >}}

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

_**Important:** The included example is **NOT** meant for production use. It's used expressly as an example to showcase
how you can configure multiple IP ranges. You should customize this example to fit your specific architecture and needs.
You should only include the specific IP address ranges of the trusted proxies within your architecture and should not
trust entire subnets unless that subnet only has trusted proxies and no other services._

With [HAProxy] the most convenient method to configure trusted proxies is to create a src ACL from the contents of a
file. The example utilizes this method and trusted proxies can then easily be added or removed from the ACL file.

[HAProxy] implicitly trusts all external proxies by default so it's important you configure this for a trusted
environment.

[HAProxy] by default **does** trust all other proxies. This means it's essential that you configure this correctly.

In the example we have a `trusted_proxies.src.acl` file which is used by one `http-request del-header X-Forwarded-For`
line in the main configuration which shows an example of not trusting any proxies or alternatively an example on adding
the following networks to the trusted proxy list in [HAProxy]:

- 10.0.0.0/8
- 172.16.0.0/12
- 192.168.0.0/16
- fc00::/7

## Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - you're using a different container name
    - you deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - you have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
  - All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
    - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
      just testing or you want to use that specific domain

## Implementation

[HAProxy] utilizes the [ForwardAuth](../../reference/guides/proxy-authorization.md#forwardauth) Authz implementation. The
associated [Metadata](../../reference/guides/proxy-authorization.md#forwardauth-metadata) should be considered required.

The examples below assume you are using the default
[Authz Endpoints Configuration](../../configuration/miscellaneous/server-endpoints-authz.md) or one similar to the
following minimal configuration:

```yaml {title="configuration.yml"}
server:
  endpoints:
    authz:
      forward-auth:
        implementation: 'ForwardAuth'
```

The examples below also assume you are using the modern
[Session Configuration](../../configuration/session/introduction.md) which includes the `domain`, `authelia_url`, and
`default_redirection_url` as a subkey of the `session.cookies` key as a list item. Below is an example of the modern
configuration as well as the legacy configuration for context.

{{< sessionTabs "Generate Random Password" >}}
{{< sessionTab "Modern" >}}

```yaml {title="configuration.yml"}
session:
  cookies:
    - domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
      authelia_url: 'https://{{</* sitevar name="subdomain-authelia" nojs="auth" */>}}.{{</* sitevar name="domain" nojs="example.com" */>}}'
      default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< sessionTab "Legacy" >}}

```yaml {title="configuration.yml"}
default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
session:
  domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< /sessionTabs >}}

## Configuration

Below you will find commented examples of the following configuration:

- Authelia Portal
- Protected Endpoints (Nextcloud)

With this configuration you can protect your virtual hosts with Authelia, by following the steps below:

1. Add host(s) to the `protected-frontends` ACLs to support protection with Authelia. You can separate each subdomain
   with a `|` in the regex, for example:

   ```text
   acl protected-frontends hdr(host) -m reg -i ^(?i)(jenkins|nextcloud|phpmyadmin)\.example\.com
   ```

2. Add host ACL(s) in the form of `host-service`, this will be utilized to route to the correct
   backend upon successful authentication, for example:

   ```text
   acl host-jenkins hdr(host) -i jenkins.{{< sitevar name="domain" nojs="example.com" >}}
   acl host-nextcloud hdr(host) -i nextcloud.{{< sitevar name="domain" nojs="example.com" >}}
   acl host-phpmyadmin hdr(host) -i phpmyadmin.{{< sitevar name="domain" nojs="example.com" >}}
   acl host-heimdall hdr(host) -i heimdall.{{< sitevar name="domain" nojs="example.com" >}}
   ```

3. Add backend route for your service(s), for example:

   ```text
   use_backend be_jenkins if host-jenkins
   use_backend be_nextcloud if host-nextcloud
   use_backend be_phpmyadmin if host-phpmyadmin
   use_backend be_heimdall if host-heimdall
   ```

4. Add backend definitions for your service(s), for example:

   ```text
   backend be_jenkins
       server jenkins jenkins:8080
   backend be_nextcloud
       server nextcloud nextcloud:443 ssl verify none
   backend be_phpmyadmin
       server phpmyadmin phpmyadmin:80
   backend be_heimdall
       server heimdall heimdall:443 ssl verify none
   ```

### Common

```text {title="trusted_proxies.src.acl"}
10.0.0.0/8
172.16.0.0/12
192.168.0.0/16
fc00::/7
```

### Standard Example

```text {title="haproxy.cfg"}
global
    # Path to haproxy-lua-http, below example assumes /usr/local/etc/haproxy/haproxy-lua-http/http.lua
    lua-prepend-path /usr/local/etc/haproxy/?/http.lua
    # Path to haproxy-auth-request
    lua-load /usr/local/etc/haproxy/auth-request.lua
    log stdout format raw local0 debug

defaults
    mode http
    log global
    option httplog

frontend fe_http
    bind *:443 ssl crt {{< sitevar name="domain" nojs="example.com" >}}.pem

    ## Trusted Proxies.
    http-request del-header X-Forwarded-For

    ## Comment the above directive and the two directives below to enable the trusted proxies ACL.
    # acl src-trusted_proxies src -f trusted_proxies.src.acl
    # http-request del-header X-Forwarded-For if !src-trusted_proxies

    ## Ensure X-Forwarded-For is set for the auth request.
    acl hdr-xff_exists req.hdr(X-Forwarded-For) -m found
    http-request set-header X-Forwarded-For %[src] if !hdr-xff_exists
    option forwardfor

    # Host ACLs
    acl protected-frontends hdr(Host) -m reg -i ^(?i)(nextcloud|heimdall)\.example\.com
    acl host-authelia hdr(Host) -i {{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}
    acl host-nextcloud hdr(Host) -i nextcloud.{{< sitevar name="domain" nojs="example.com" >}}
    acl host-heimdall hdr(Host) -i heimdall.{{< sitevar name="domain" nojs="example.com" >}}

    http-request set-var(req.scheme) str(https) if { ssl_fc }
    http-request set-var(req.scheme) str(http) if !{ ssl_fc }
    http-request set-var(req.questionmark) str(?) if { query -m found }

    # Required Headers
    http-request set-header X-Forwarded-Method %[method]
    http-request set-header X-Forwarded-Proto  %[var(req.scheme)]
    http-request set-header X-Forwarded-Host   %[req.hdr(Host)]
    http-request set-header X-Forwarded-URI    %[path]%[var(req.questionmark)]%[query]

    # Protect endpoints with haproxy-auth-request and Authelia
    http-request lua.auth-intercept be_authelia /api/authz/forward-auth HEAD * remote-user,remote-groups,remote-name,remote-email - if protected-frontends
    http-request deny if protected-frontends !{ var(txn.auth_response_successful) -m bool } { var(txn.auth_response_code) -m int 403 }
    http-request redirect location %[var(txn.auth_response_location)] if protected-frontends !{ var(txn.auth_response_successful) -m bool }

    # Authelia backend route
    use_backend be_authelia if host-authelia

    # Service backend route(s)
    use_backend be_nextcloud if host-nextcloud
    use_backend be_heimdall if host-heimdall

backend be_authelia
    server authelia {{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}

backend be_nextcloud
    ## Pass the Set-Cookie response headers to the user.
    acl set_cookie_exist var(req.auth_response_header.set_cookie) -m found
    http-response set-header Set-Cookie %[var(req.auth_response_header.set_cookie)] if set_cookie_exist

    server nextcloud nextcloud:443 ssl verify none

backend be_heimdall
    ## Pass the Set-Cookie response headers to the user.
    acl set_cookie_exist var(req.auth_response_header.set_cookie) -m found
    http-response set-header Set-Cookie %[var(req.auth_response_header.set_cookie)] if set_cookie_exist

    server heimdall heimdall:443 ssl verify none
```

### TLS Example

```text {title="haproxy.cfg"}
global
    # Path to haproxy-lua-http, below example assumes /usr/local/etc/haproxy/haproxy-lua-http/http.lua
    lua-prepend-path /usr/local/etc/haproxy/?/http.lua
    # Path to haproxy-auth-request
    lua-load /usr/local/etc/haproxy/auth-request.lua
    log stdout format raw local0 debug

defaults
    mode http
    log global
    option httplog
    option forwardfor

frontend fe_http
    bind *:443 ssl crt /usr/local/etc/haproxy/haproxy.pem

    ## Trusted Proxies.
    http-request del-header X-Forwarded-For

    ## Comment the above directive and the two directives below to enable the trusted proxies ACL.
    # acl src-trusted_proxies src -f trusted_proxies.src.acl
    # http-request del-header X-Forwarded-For if !src-trusted_proxies

    ## Ensure X-Forwarded-For is set for the auth request.
    acl hdr-xff_exists req.hdr(X-Forwarded-For) -m found
    http-request set-header X-Forwarded-For %[src] if !hdr-xff_exists
    option forwardfor

    # Host ACLs
    acl protected-frontends hdr(Host) -m reg -i ^(?i)(nextcloud|heimdall)\.example\.com
    acl host-authelia hdr(Host) -i auth.{{< sitevar name="domain" nojs="example.com" >}}
    acl host-nextcloud hdr(Host) -i nextcloud.{{< sitevar name="domain" nojs="example.com" >}}
    acl host-heimdall hdr(Host) -i heimdall.{{< sitevar name="domain" nojs="example.com" >}}

    http-request set-var(req.scheme) str(https) if { ssl_fc }
    http-request set-var(req.scheme) str(http) if !{ ssl_fc }
    http-request set-var(req.questionmark) str(?) if { query -m found }

    # Required Headers
    http-request set-header X-Forwarded-Method %[method]
    http-request set-header X-Forwarded-Proto  %[var(req.scheme)]
    http-request set-header X-Forwarded-Host   %[req.hdr(Host)]
    http-request set-header X-Forwarded-URI    %[path]%[var(req.questionmark)]%[query]

    # Protect endpoints with haproxy-auth-request and Authelia
    http-request lua.auth-intercept be_authelia_proxy /api/authz/forward-auth HEAD * remote-user,remote-groups,remote-name,remote-email - if protected-frontends
    http-request deny if protected-frontends !{ var(txn.auth_response_successful) -m bool } { var(txn.auth_response_code) -m int 403 }
    http-request redirect location %[var(txn.auth_response_location)] if protected-frontends !{ var(txn.auth_response_successful) -m bool }

    # Authelia backend route
    use_backend be_authelia if host-authelia

    # Service backend route(s)
    use_backend be_nextcloud if host-nextcloud
    use_backend be_heimdall if host-heimdall

backend be_authelia
    server authelia {{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}

backend be_authelia_proxy
    mode http
    server proxy 127.0.0.1:9092

listen authelia_proxy
    mode http
    bind 127.0.0.1:9092
    server authelia {{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}} ssl verify none

backend be_nextcloud
    ## Pass the Set-Cookie response headers to the user.
    acl set_cookie_exist var(req.auth_response_header.set_cookie) -m found
    http-response set-header Set-Cookie %[var(req.auth_response_header.set_cookie)] if set_cookie_exist

    server nextcloud nextcloud:443 ssl verify none

backend be_heimdall
    ## Pass the Set-Cookie response headers to the user.
    acl set_cookie_exist var(req.auth_response_header.set_cookie) -m found
    http-response set-header Set-Cookie %[var(req.auth_response_header.set_cookie)] if set_cookie_exist

    server heimdall heimdall:443 ssl verify none
```

## See Also

- [HAProxy Auth Request lua plugin Documentation](https://github.com/TimWolla/haproxy-auth-request)
- [Forwarded Headers]

[HAproxy]: https://www.haproxy.org/
[Forwarded Headers]: forwarded-headers

---

<!-- source: integration/proxies/introduction.md -->

# Proxies

**Authelia** works in collaboration with several reverse proxies. In this section you will find the documentation of the
various tested proxies with examples of how you may configure them. We are eager for users to help us provide better
examples of already documented proxies, as well as provide us examples of undocumented proxies.

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

It's also important that users check the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
when using these integrations.

## Support

See [support](support.md) for support information.

### Required Headers

There are several required headers for Authelia to operate properly. These headers are considered part of the supported
configuration and they are assumed to be present for future development.

You may not be able to do several things that rely on these headers such as but not limited to:

- Properly identify the request information for Access Control, such as client IP, hostname, request URL or Scheme,
  etc.
- Properly identify the correct domain for session cookies.
- Properly identify the public facing URL for redirection or email links making redirection or email based
  verifications inoperable.
- Properly identify the OpenID Connect 1.0 Issuer or Endpoint URL's making OpenID Connect 1.0 inoperable.
- Properly identify the WebAuthn Relying Party Identifier making WebAuthn inoperable.

In addition to the [Proxy Authorization Endpoint](../../reference/guides/proxy-authorization.md) implementations and the
headers required by those, **Authelia** itself requires the following headers are set when secured behind a reverse
proxy i.e. the headers a reverse proxy must include for the **Authelia** portal app itself:

- Scheme Detection:
  - Default: [X-Forwarded-Proto] (header)
  - Fallback: TLS (listening socket state)
- Host Detection:
  - Default: [X-Forwarded-Host] (header)
  - Fallback: [Host] (header)
- Path Detection:
  - Default: X-Forwarded-URI (header)
  - Fallback: [Start Line] Request Target (start line)
- Remote IP:
  - Default: [X-Forwarded-For]
  - Fallback: TCP source IP

[Host]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Host
[Start Line]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Messages#start_line
[X-Forwarded-For]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Forwarded-For
[X-Forwarded-Proto]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Forwarded-Proto
[X-Forwarded-Host]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Forwarded-Host

## Important Notes

{{< callout context="danger" title="Important Notes" icon="outline/alert-octagon" >}}
The following section has important notes for integrating Authelia with your proxy.
{{< /callout >}}

- When configuring Authelia on a subpath either by the
  [server address](../../configuration/miscellaneous/server.md#address) or the deprecated server `path` option it's
  strongly recommended that when users are integrating the `/api/authz/*` or `/api/verify` endpoints do not include the
  configured path within those URLs. This is because the handler will listen on both the root path and the configured
  path and several misconfiguration issues can be avoided by doing this.

## Integration Implementation

Authelia is capable of being integrated into many proxies due to the decisions regarding the implementation. We handle
requests to the authz endpoints with specific headers and return standardized responses based on the headers and
the policy engines determination about what must be done.

### Destination Identification

Broadly speaking, the method to identify the destination of a request relies on metadata headers which need to be set by
your reverse proxy. The headers we rely on at the authz endpoints are as follows:

- [X-Forwarded-Proto](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Forwarded-Proto)
- [X-Forwarded-Host](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Forwarded-Host)
- X-Forwarded-URI
- [X-Forwarded-For](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Forwarded-For)
- X-Forwarded-Method / X-Original-Method
- X-Original-URL

The specifics however are dictated by the specific
[Authorization Implementation](../../reference/guides/proxy-authorization.md) used. Please refer to the specific
implementation you're using.

### User Identification

A logged in user must be identified via standard means. Users are identified by one of two methods:

- A session cookie with the HTTP only option set, and the secure option set meaning the cookie must only be sent over the
  [HTTPS scheme](https://developer.mozilla.org/en-US/docs/Glossary/https).
- The [Proxy-Authorization](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Proxy-Authorization) header
  utilizing the
  [basic authentication scheme](https://developer.mozilla.org/en-US/docs/Web/HTTP/Authentication#basic_authentication_scheme).

### Response Statuses

Authelia responds in various ways depending on the result of the authorization policies.

When the user is authenticated and authorized to access a resource we respond with a HTTP
[200 OK](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/200). When the user is not logged in and we need them
to authenticate with 1FA, or if they are already authenticated with only 1FA and they need to perform 2FA, the user is
redirected to the portal with:

- A HTTP [401 Unauthorized](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/401) status if the original request
  was an [XMLHTTPRequest](https://developer.mozilla.org/en-US/docs/Web/API/XMLHttpRequest) provided Authelia is able to
  detect it.
- A HTTP [302 Found](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/302) status if the original request had
  the [GET](https://developer.mozilla.org/en-US/docs/Web/HTTP/Methods/GET) or
  [OPTIONS](https://developer.mozilla.org/en-US/docs/Web/HTTP/Methods/OPTIONS) method verb.
- A HTTP [303 See Other](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/303) status if neither of the above
  conditions is met.

When the user is denied either by a default policy, or by an explicit policy we respond with a HTTP
[403 Forbidden](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/403) status.

### Response Headers

With the exception of the [403 Forbidden](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/403) and
[200 OK](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/200) status responses above,
Authelia responds with a [Location](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Location) header to
redirect the user to the authentication portal.

In the instance of a [200 OK](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/200) status response Authelia
also responds with various headers which can be forwarded by your reverse proxy to the backend application which are
potentially useful for SSO depending on if the backend application supports it.

See the [Trusted Header SSO](../trusted-header-sso/introduction.md) documentation for more information.

---

<!-- source: integration/proxies/nginx-proxy-manager/index.md -->

# NGINX Proxy Manager

[NGINX Proxy Manager] is supported by **Authelia**. It's a [NGINX] proxy with a configuration UI.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Requirements

[NGINX Proxy Manager] supports the required [NGINX](../nginx.md#requirements) requirements for **Authelia** out-of-the-box.

## Trusted Proxies

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

To configure trusted proxies for [NGINX Proxy Manager] see the [NGINX] section on
[Trusted Proxies](../nginx.md#trusted-proxies). Adapting this to [NGINX Proxy Manager] is beyond the scope of
this documentation.

## Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - you're using a different container name
    - you deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - you have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
- All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
  - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
    just testing or you want to use that specific domain

## Docker Compose

The following docker compose example has various applications suitable for setting up an example environment.

```yaml {title="compose.yml"}
---
networks:
  net:
    driver: 'bridge'

services:
  nginx:
    container_name: 'nginx'
    image: 'jc21/nginx-proxy-manager'
    restart: 'unless-stopped'
    networks:
      net:
        aliases: []
    ports:
      - '80:80'
      - '81:81'
      - '443:443'
    volumes:
      - '${PWD}/data/nginx-proxy-manager/data:/data'
      - '${PWD}/data/nginx-proxy-manager/letsencrypt:/etc/letsencrypt'
      - '${PWD}/data/nginx/snippets:/snippets'
    environment:
      TZ: 'Australia/Melbourne'
  authelia:
    container_name: '{{< sitevar name="host" nojs="authelia" >}}'
    image: 'authelia/authelia'
    restart: 'unless-stopped'
    networks:
      net:
        aliases: []
    volumes:
      - '${PWD}/data/authelia/config:/config'
    environment:
      TZ: 'Australia/Melbourne'
  nextcloud:
    container_name: 'nextcloud'
    image: 'lscr.io/linuxserver/nextcloud'
    restart: 'unless-stopped'
    networks:
      net:
        aliases: []
    volumes:
      - '${PWD}/data/nextcloud/config:/config'
      - '${PWD}/data/nextcloud/data:/data'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
  whoami:
    container_name: 'whoami'
    image: 'docker.io/traefik/whoami'
    restart: 'unless-stopped'
    networks:
      net:
        aliases: []
    environment:
      TZ: 'Australia/Melbourne'
...
```

## Configuration

### Assumptions

_**Important:** Our examples make assumptions about your configuration. These assumptions represent sections that
either most likely require an adjustment, or may require an adjustment if you're not configuring it in the same way._

- The domain for Authelia is `{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}` which should be adjusted in all examples and snippets to your actual
  domain.
- The required configuration snippets are mounted in the container or otherwise available in the `/snippets/` directory.
  If you choose a different directory, you're required to adjust every instance of `/snippets/` appropriately to your
  needs.
- You have not configured the Authelia configuration YAML with a server TLS certificate/key.
- You are running Authelia on the default port.
- You are running Authelia with the `container_name` of `authelia` or the Authelia process is otherwise resolvable by
  [NGINX Proxy Manager] as `authelia`.
- If you want to use a [Custom Location](#protected-application-custom-locations) and wish for it to be protected, you should
  follow the [Protected Application Custom Location](#protected-application-custom-locations) guide.

### Snippets

The examples assume you've mounted a volume containing the relevant
[NGINX Snippets](../nginx.md#supporting-configuration-snippets) from the [NGINX Integration Guide](../nginx.md). The
suggested snippets are the `proxy.conf`, `authelia-location.conf`, and `authelia-authrequest.conf`. It may be fine to
substitute the standard variant of the `proxy.conf` for the headers only variant but this is untested. You will need `websocket.conf` if any protected applications require websockets.

These snippets make the addition of a protected proxy host substantially easier.

### Authelia Portal

The Authelia portal requires minimal configuration.

1. Create a new `Proxy Host`.
2. Set the following items in the `Details` tab:
   - Domain Names: `{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}`
   - Scheme: `http`
   - Forward Hostname / IP: `authelia`
   - Forward Port: `9091`
3. Configure your `SSL` tab to:
   - Serve a valid certificate.
   - Force SSL: `true`
4. Configure your `Advanced` tab:

```nginx
location / {
    include /snippets/proxy.conf;
    proxy_pass $forward_scheme://$server:$port;
}
```

#### Authelia Portal Screenshots

Authelia Portal `Details` tab example:

{{< picture src="authelia.details.png" alt="Step 2" width="450" >}}

Authelia Portal `Advanced` tab example:

{{< picture src="authelia.advanced.png" alt="Step 4" width="450" >}}

### Protected Application

The following example shows how to configure a protected application. We often use Nextcloud for such examples.

1. Create a new `Proxy Host`.
2. Set the following items in the `Details` tab:
   - Domain Names: `nextcloud.{{< sitevar name="domain" nojs="example.com" >}}`
   - Scheme: `http`
   - Forward Hostname / IP: `nextcloud`
   - Forward Port: `80`
3. Configure your `SSL` tab to:
   - Serve a valid certificate.
   - Force SSL: `true`
4. Configure your `Advanced` tab:

```nginx
include /snippets/authelia-location.conf;

location / {
    include /snippets/proxy.conf;
    include /snippets/authelia-authrequest.conf;
    proxy_pass $forward_scheme://$server:$port;
}
```

{{< callout context="note" title="Websockets" icon="outline/info-circle" >}}
Note that because we are using the advanced configuration tab, the switches on the `Details` tab will have no effect. If websockets are required for a protected application, you must include the websocket.conf from the [NGINX Snippets](../nginx.md#supporting-configuration-snippets).
{{< /callout >}}

#### Protected Application Screenshots

Protected Application (Nextcloud) `Details` tab example:

{{< picture src="nextcloud.details.png" alt="Step 2" width="450" >}}

Protected Application (Nextcloud) `Advanced` tab example:

{{< picture src="protectedapp.advanced.png" alt="Step 4" width="450" >}}

#### Protected Application Custom Locations

It's important to note if you define locations in the `Custom Locations` tab of a proxy host that they will not be
checked with Authelia for authorization effectively bypassing the authorization policies you implement. If you want a
custom location then you can also define this in the advanced tab.

To replicate the `Custom Location` tab below a location block can be _**ADDED**_ to the
[Protected Application](#protected-application) `Advanced` tab:

```nginx
location /custom {
    include /snippets/proxy.conf;
    include /snippets/authelia-authrequest.conf;
    proxy_pass http://192.168.1.20:8080;
}
```

{{< picture src="protectedapp.customlocation.png" alt="Custom Location" width="450" >}}

#### Proxy Hosts Screenshot

The following screenshot shows an example of following the directions for the Authelia Portal and two applications:

{{< picture src="proxyhosts.png" alt="Step 4" width="450" >}}

## See Also

- [NGINX Proxy Manager Documentation](https://nginxproxymanager.com/setup/)
- [NGINX ngx_http_auth_request_module Module Documentation](https://nginx.org/en/docs/http/ngx_http_auth_request_module.html)
- [Forwarded Headers]

[NGINX Proxy Manager]: https://nginxproxymanager.com/
[NGINX]: https://www.nginx.com/
[Forwarded Headers]: ../forwarded-headers

---

<!-- source: integration/proxies/nginx.md -->

# NGINX

[NGINX] is a reverse proxy supported by **Authelia**.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Requirements

You need the following to run **Authelia** with [NGINX]:

- [NGINX] must be built with the `http_auth_request` module which is relatively common
- [NGINX] must be built with the `http_realip` module which is relatively common
- [NGINX] must be built with the `http_set_misc` module or the `nginx-mod-http-set-misc` package if you want to use the
  legacy method and preserve more than one query parameter when redirected to the portal due to a limitation in [NGINX]

## Trusted Proxies and Integration Security

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
In addition to this section which is important to read, you should read the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
and perform the validation steps as part of your regular security validation routine when using this integration.
{{< /callout >}}

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

_**Important:** The included example is **NOT** meant for production use. It's used expressly as an example to showcase
how you can configure multiple IP ranges. You should customize this example to fit your specific architecture and needs.
You should only include the specific IP address ranges of the trusted proxies within your architecture and should not
trust entire subnets unless that subnet only has trusted proxies and no other services._

[NGINX]'s `http_realip` module is used to configure the trusted proxies' configuration. In our examples this is
configured in the `proxy.conf` file. Each `set_realip_from` directive adds a trusted proxy address range to the trusted
proxies list. Any request that comes from a source IP not in one of the configured ranges results in the header being
replaced with the source IP of the client.

## Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - you're using a different container name
    - you deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - you have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
- All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
  - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
    just testing or you want to use that specific domain

## Implementation

[NGINX] utilizes the [AuthRequest](../../reference/guides/proxy-authorization.md#authrequest) Authz implementation. The
associated [Metadata](../../reference/guides/proxy-authorization.md#authrequest-metadata) should be considered required.

The examples below assume you are using the default
[Authz Endpoints Configuration](../../configuration/miscellaneous/server-endpoints-authz.md) or one similar to the
following minimal configuration:

```yaml {title="configuration.yml"}
server:
  endpoints:
    authz:
      auth-request:
        implementation: 'AuthRequest'
```

The examples below also assume you are using the modern
[Session Configuration](../../configuration/session/introduction.md) which includes the `domain`, `authelia_url`, and
`default_redirection_url` as a subkey of the `session.cookies` key as a list item. Below is an example of the modern
configuration as well as the legacy configuration for context.

{{< sessionTabs "Generate Random Password" >}}
{{< sessionTab "Modern" >}}

```yaml {title="configuration.yml"}
session:
  cookies:
    - domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
      authelia_url: 'https://{{</* sitevar name="subdomain-authelia" nojs="auth" */>}}.{{</* sitevar name="domain" nojs="example.com" */>}}'
      default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< sessionTab "Legacy" >}}

```yaml {title="configuration.yml"}
default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
session:
  domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< /sessionTabs >}}

## Docker Compose

The following docker compose example has various applications suitable for setting up an example environment.

It uses the [nginx image](https://github.com/linuxserver/docker-nginx) from [linuxserver.io] which includes all of the
required modules including the `http_set_misc` module.

It also includes the [nginx-proxy-confs](https://github.com/linuxserver/docker-mods/tree/nginx-proxy-confs) mod where
they have several configuration examples in the `/config/nginx/proxy-confs` directory. This can be omitted if desired.

If you're looking for a more complete solution [linuxserver.io] also have an nginx container called [SWAG](swag.md)
which includes ACME and various other useful utilities.

```yaml {title="compose.yml"}
---
networks:
  net:
    driver: 'bridge'

services:
  nginx:
    container_name: 'nginx'
    image: 'lscr.io/linuxserver/nginx'
    restart: 'unless-stopped'
    networks:
      net:
        aliases:
          - '{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}'
    ports:
      - '80:80/tcp'
      - '443:443/tcp'
      - '443:443/udp'
    volumes:
      - '${PWD}/data/nginx/snippets:/config/nginx/snippets'
      - '${PWD}/data/nginx/site-confs:/config/nginx/site-confs'
    environment:
      TZ: 'Australia/Melbourne'
      DOCKER_MODS: 'linuxserver/mods:nginx-proxy-confs'
  authelia:
    container_name: '{{< sitevar name="host" nojs="authelia" >}}'
    image: 'authelia/authelia'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/authelia/config:/config'
    environment:
      TZ: 'Australia/Melbourne'
  nextcloud:
    container_name: 'nextcloud'
    image: 'lscr.io/linuxserver/nextcloud'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/nextcloud/config:/config'
      - '${PWD}/data/nextcloud/data:/data'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
  whoami:
    container_name: 'whoami'
    image: 'docker.io/traefik/whoami'
    restart: 'unless-stopped'
    networks:
      net: {}
    environment:
      TZ: 'Australia/Melbourne'
...
```

## Configuration

Below you will find commented examples of the following configuration:

- [Authelia Portal](#standard-example)
  - Running in Docker
  - Has the container name `authelia`
- [Protected Endpoint (Nextcloud)](#standard-example)
  - Running in Docker
  - Has the container name `nextcloud`
- [Supporting Configuration Snippets](#supporting-configuration-snippets)
- Assumes the following since we cannot reasonably provide a configuration for every architecture:
  - [NGINX] is also running in Docker and uses Docker DNS as a
    [resolver](https://nginx.org/en/docs/http/ngx_http_core_module.html#resolver) which is standard
  - [NGINX] shares a network with the `authelia` and `nextcloud` containers

### Assumptions

- Authelia is accessible to [NGINX] process with the hostname `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}` making the URL
  `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}`. If this is not the case adjust all instances of this as appropriate.
- The [NGINX] configuration is in the folder `/config/nginx`. If this is not the case adjust all instances of this as
  appropriate.
- The URL you wish Authelia to be accessible on is `https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}`. If this is not the case adjust all
  instances of this as appropriate.

### Standard Example

This example is for using the **Authelia** portal redirection flow on a specific endpoint. It requires you to have the
[authelia-location.conf](#authelia-locationconf),
[authelia-authrequest.conf](#authelia-authrequestconf), and [proxy.conf](#proxyconf) snippets. In the example these
files exist in the `/config/nginx/snippets/` directory. The `/config/nginx/snippets/ssl.conf` snippet is expected to have
the configuration for TLS or SSL but is not included as part of the examples.

The directive `include /config/nginx/snippets/authelia-authrequest.conf;` within the `location` block is what directs
[NGINX] to perform authorization with Authelia. Every `location` block you wish for Authelia to perform authorization for
should include this directive.

```nginx {title="site-confs/auth.conf"}
server {
    listen 80;
    server_name auth.*;

    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name auth.*;

    include /config/nginx/snippets/ssl.conf;

    set $upstream {{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}};

    location / {
        include /config/nginx/snippets/proxy.conf;
        proxy_pass $upstream;
    }
}
```

```nginx {title="site-confs/nextcloud.conf"}
server {
    listen 80;
    server_name nextcloud.*;

    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name nextcloud.*;

    include /config/nginx/snippets/ssl.conf;
    include /config/nginx/snippets/authelia-location.conf;

    set $upstream http://nextcloud;

    location / {
        include /config/nginx/snippets/proxy.conf;
        include /config/nginx/snippets/authelia-authrequest.conf;
        proxy_pass $upstream;
    }
}
```

```nginx {title="site-confs/portainer.conf"}
server {
    listen 80;
    server_name portainer.*;

    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name portainer.*;

    include /config/nginx/snippets/ssl.conf;
    include /config/nginx/snippets/authelia-location.conf;

    set $upstream http://portainer:9000;

    location / {
        include /config/nginx/snippets/proxy.conf;
        include /config/nginx/snippets/authelia-authrequest.conf;
        proxy_pass $upstream;
    }

    location /api/websocket/ {
        include /config/nginx/snippets/proxy.conf;
        include /config/nginx/snippets/websocket.conf;
        include /config/nginx/snippets/authelia-authrequest.conf;
        proxy_pass $upstream;
    }
}
```

```nginx {title="site-confs/whoami.conf"}
server {
    listen 80;
    server_name whoami.*;

    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name whoami.*;

    include /config/nginx/snippets/ssl.conf;
    include /config/nginx/snippets/authelia-location.conf;

    set $upstream http://whoami;

    location / {
        include /config/nginx/snippets/proxy.conf;
        include /config/nginx/snippets/authelia-authrequest.conf;
        proxy_pass $upstream;
    }
}
```

### HTTP Basic Authentication Example

This example is for using HTTP basic auth on a specific endpoint. It is based on the full example above. It requires you
to have the [authelia-location-basic.conf](#authelia-location-basicconf),
[authelia-authrequest-basic.conf](#authelia-authrequest-basicconf), and [proxy.conf](#proxyconf) snippets. In the
example these files exist in the `/config/nginx/snippets/` directory. The `/config/nginx/snippets/ssl.conf` snippet is expected to have
the configuration for TLS or SSL but is not included as part of the examples.

The Authelia Portal file from the [Standard Example](#standard-example) configuration can be reused for this example as
such it isn't repeated.

```nginx {title="site-confs/nextcloud.conf"}
server {
    listen 80;
    server_name nextcloud.*;

    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name nextcloud.*;

    include /config/nginx/snippets/ssl.conf;
    include /config/nginx/snippets/authelia-location-basic.conf; # Use the "basic" endpoint

    set $upstream https://nextcloud;

    location / {
        include /config/nginx/snippets/proxy.conf;
        include /config/nginx/snippets/authelia-authrequest-basic.conf;
        proxy_pass $upstream;
    }
}
```

### Supporting Configuration Snippets

The following configuration files are snippets that are used as includes in other files. The includes in the other files
match the headings, so if you wish to put them in a specific location or rename them, then make sure to update the
includes appropriately. Only the [proxy.conf](#proxyconf), [authelia-location.conf](#authelia-locationconf), and
[authelia-authrequest.conf](#authelia-authrequestconf) are required; see the descriptions for the others as to their
use cases.

#### proxy.conf

The following is an example `proxy.conf`. The important directives include the `real_ip` directives which you should read
[Trusted Proxies](#trusted-proxies-and-integration-security) section to understand, or set the `X-Forwarded-Proto`, `X-Forwarded-Host`,
`X-Forwarded-URI`, and `X-Forwarded-For` headers.

##### Standard Variant

Generally this variant is the suggested variant.

```nginx {title="proxy.conf"}
## Headers
proxy_set_header Host $host;
proxy_set_header X-Original-URL $scheme://$host$request_uri;
proxy_set_header X-Forwarded-Proto $scheme;
proxy_set_header X-Forwarded-Host $host;
proxy_set_header X-Forwarded-URI $request_uri;
proxy_set_header X-Forwarded-Ssl on;
proxy_set_header X-Forwarded-For $remote_addr;
proxy_set_header X-Real-IP $remote_addr;

## Basic Proxy Configuration
client_body_buffer_size 128k;
proxy_next_upstream error timeout invalid_header http_500 http_502 http_503; ## Timeout if the real server is dead.
proxy_redirect  http://  $scheme://;
proxy_http_version 1.1;
proxy_cache_bypass $cookie_session;
proxy_no_cache $cookie_session;
proxy_buffers 64 256k;

## Trusted Proxies Configuration
## Please read the following documentation before configuring this:
##     https://www.authelia.com/integration/proxies/nginx/#trusted-proxies-and-integration-security
# set_real_ip_from 10.0.0.0/8;
# set_real_ip_from 172.16.0.0/12;
# set_real_ip_from 192.168.0.0/16;
# set_real_ip_from fc00::/7;
real_ip_header X-Forwarded-For;
real_ip_recursive on;

## Advanced Proxy Configuration
send_timeout 5m;
proxy_read_timeout 360;
proxy_send_timeout 360;
proxy_connect_timeout 360;
```

##### Headers Only Variant

Generally the [standard variant](#standard-variant) is the suggested variant. This variant only contains the required
headers for Authelia to operate.

```nginx {title="proxy.conf"}
## Headers
proxy_set_header Host $host;
proxy_set_header X-Original-URL $scheme://$host$request_uri;
proxy_set_header X-Forwarded-Proto $scheme;
proxy_set_header X-Forwarded-Host $host;
proxy_set_header X-Forwarded-URI $request_uri;
proxy_set_header X-Forwarded-Ssl on;
proxy_set_header X-Forwarded-For $remote_addr;
```

#### websocket.conf

The following is an example `websocket.conf`. This can be utilized on locations that require websockets. The standard
example has an example usage of this file.

```nginx {title="websocket.conf"}
## WebSocket Example
proxy_set_header Upgrade $http_upgrade;
proxy_set_header Connection "upgrade";
```

#### authelia-location.conf

_The following snippet is used within the `server` block of a virtual host as a supporting endpoint used by
`auth_request` and is paired with [authelia-authrequest.conf](#authelia-authrequestconf)._

```nginx {title="authelia-location.conf"}
set $upstream_authelia {{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/auth-request;

## Virtual endpoint created by nginx to forward auth requests.
location /internal/authelia/authz {
    ## Essential Proxy Configuration
    internal;
    proxy_pass $upstream_authelia;

    ## Headers
    ## The headers starting with X-* are required.
    proxy_set_header X-Original-Method $request_method;
    proxy_set_header X-Original-URL $scheme://$host$request_uri;
    proxy_set_header X-Forwarded-For $remote_addr;
    proxy_set_header Content-Length "";
    proxy_set_header Connection "";

    ## Basic Proxy Configuration
    proxy_pass_request_body off;
    proxy_next_upstream error timeout invalid_header http_500 http_502 http_503; # Timeout if the real server is dead
    proxy_redirect http:// $scheme://;
    proxy_http_version 1.1;
    proxy_cache_bypass $cookie_session;
    proxy_no_cache $cookie_session;
    proxy_buffers 4 32k;
    client_body_buffer_size 128k;

    ## Advanced Proxy Configuration
    send_timeout 5m;
    proxy_read_timeout 240;
    proxy_send_timeout 240;
    proxy_connect_timeout 240;
}
```

#### authelia-authrequest.conf

_The following snippet is used within a `location` block of a virtual host which uses the appropriate location block
and is paired with [authelia-location.conf](#authelia-locationconf)._

```nginx {title="authelia-authrequest.conf"}
## Send a subrequest to Authelia to verify if the user is authenticated and has permission to access the resource.
auth_request /internal/authelia/authz;

## Save the upstream metadata response headers from Authelia to variables.
auth_request_set $user $upstream_http_remote_user;
auth_request_set $groups $upstream_http_remote_groups;
auth_request_set $name $upstream_http_remote_name;
auth_request_set $email $upstream_http_remote_email;

## Inject the metadata response headers from the variables into the request made to the backend.
proxy_set_header Remote-User $user;
proxy_set_header Remote-Groups $groups;
proxy_set_header Remote-Email $email;
proxy_set_header Remote-Name $name;

## Configure the redirection when the authz failure occurs. Lines starting with 'Modern Method' and 'Legacy Method'
## should be commented / uncommented as pairs. The modern method uses the session cookies configuration's authelia_url
## value to determine the redirection URL here. It's much simpler and compatible with the multi-cookie domain easily.

## Modern Method: Set the $redirection_url to the Location header of the response to the Authz endpoint.
auth_request_set $redirection_url $upstream_http_location;

## Modern Method: When there is a 401 response code from the authz endpoint redirect to the $redirection_url.
error_page 401 =302 $redirection_url;

## Legacy Method: Set $target_url to the original requested URL.
## This requires http_set_misc module, replace 'set_escape_uri' with 'set' if you don't have this module.
# set_escape_uri $target_url $scheme://$host$request_uri;

## Legacy Method: When there is a 401 response code from the authz endpoint redirect to the portal with the 'rd'
## URL parameter set to $target_url. This requires users update '{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/' with their external authelia URL.
# error_page 401 =302 https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/?rd=$target_url;
```

#### authelia-location-basic.conf

_The following snippet is used within the `server` block of a virtual host as a supporting endpoint used by
`auth_request` and is paired with [authelia-authrequest-basic.conf](#authelia-authrequest-basicconf). This particular
snippet is rarely required. It's only used if you want to only allow
[HTTP Basic Authentication](https://developer.mozilla.org/en-US/docs/Web/HTTP/Authentication) for a particular
endpoint. It's recommended to use [authelia-location.conf](#authelia-locationconf) instead._

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
This example assumes you configured an authz endpoint with the name `auth-request/basic` and the
implementation `AuthRequest` which contains the `HeaderAuthorization` and `HeaderProxyAuthorization` strategies.
{{< /callout >}}

```nginx {title="authelia-location-basic.conf"}
set $upstream_authelia {{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/auth-request/basic;

# Virtual endpoint created by nginx to forward auth requests.
location /internal/authelia/authz/basic {
    ## Essential Proxy Configuration
    internal;
    proxy_pass $upstream_authelia;

    ## Headers
    ## The headers starting with X-* are required.
    proxy_set_header X-Original-Method $request_method;
    proxy_set_header X-Original-URL $scheme://$host$request_uri;
    proxy_set_header X-Forwarded-Method $request_method;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header X-Forwarded-Host $host;
    proxy_set_header X-Forwarded-URI $request_uri;
    proxy_set_header X-Forwarded-For $remote_addr;
    proxy_set_header Content-Length "";
    proxy_set_header Connection "";

    ## Basic Proxy Configuration
    proxy_pass_request_body off;
    proxy_next_upstream error timeout invalid_header http_500 http_502 http_503; # Timeout if the real server is dead
    proxy_redirect http:// $scheme://;
    proxy_http_version 1.1;
    proxy_cache_bypass $cookie_session;
    proxy_no_cache $cookie_session;
    proxy_buffers 4 32k;
    client_body_buffer_size 128k;

    ## Advanced Proxy Configuration
    send_timeout 5m;
    proxy_read_timeout 240;
    proxy_send_timeout 240;
    proxy_connect_timeout 240;
}
```

#### authelia-authrequest-basic.conf

_The following snippet is used within a `location` block of a virtual host which uses the appropriate location block
and is paired with [authelia-location-basic.conf](#authelia-location-basicconf). This particular snippet is rarely
required. It's only used if you want to only allow
[HTTP Basic Authentication](https://developer.mozilla.org/en-US/docs/Web/HTTP/Authentication) for a particular
endpoint. It's recommended to use [authelia-authrequest.conf](#authelia-authrequestconf) instead._

```nginx {title="authelia-authrequest-basic.conf"}
## Send a subrequest to Authelia to verify if the user is authenticated and has permission to access the resource.
auth_request /internal/authelia/authz/basic;

## Save the upstream response headers from Authelia to variables.
auth_request_set $user $upstream_http_remote_user;
auth_request_set $groups $upstream_http_remote_groups;
auth_request_set $name $upstream_http_remote_name;
auth_request_set $email $upstream_http_remote_email;

## Inject the response headers from the variables into the request made to the backend.
proxy_set_header Remote-User $user;
proxy_set_header Remote-Groups $groups;
proxy_set_header Remote-Name $name;
proxy_set_header Remote-Email $email;
```

#### authelia-location-detect.conf

_The following snippet is used within the `server` block of a virtual host as a supporting endpoint used by
`auth_request` and is paired with [authelia-authrequest-detect.conf](#authelia-authrequest-detectconf). This particular
snippet is rarely required. It's only used if you want to conditionally require
[HTTP Basic Authentication](https://developer.mozilla.org/en-US/docs/Web/HTTP/Authentication) for a particular
endpoint. It's recommended to use [authelia-location.conf](#authelia-locationconf) instead._

```nginx {title="authelia-location-detect.conf"}
include /config/nginx/snippets/authelia-location.conf;

set $is_basic_auth ""; # false value

## Detect the client you want to force basic auth for here
## For the example we just match a path on the original request
if ($request_uri = "/force-basic") {
    set $is_basic_auth "true";
    set $upstream_authelia "$upstream_authelia?auth=basic";
}

## A new virtual endpoint to used if the auth_request failed
location  /internal/authelia/authz/detect {
    internal;

    if ($is_basic_auth) {
        ## This is a request where we decided to use basic auth, return a 401.
        ## Nginx will also proxy back the WWW-Authenticate header from Authelia's
        ## response. This is what informs the client we're expecting basic auth.
        return 401;
    }

    ## IMPORTANT: The below URL `https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/` MUST be replaced with the externally accessible URL of the
    ## Authelia Portal/Site.
    ##
    ## The original request didn't target /force-basic, redirect to the pretty login page
    ## This is what `error_page 401 =302 https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/?rd=$target_url;` did.
    return 302 https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/$is_args$args;
}
```

#### authelia-authrequest-detect.conf

_The following snippet is used within a `location` block of a virtual host which uses the appropriate location block
and is paired with [authelia-location-detect.conf](#authelia-location-detectconf). This particular snippet is rarely
required. It's only used if you want to conditionally require
[HTTP Basic Authentication](https://developer.mozilla.org/en-US/docs/Web/HTTP/Authentication) for a particular
endpoint. It's recommended to use [authelia-authrequest.conf](#authelia-authrequestconf) instead._

```nginx {title="authelia-authrequest-detect.conf"}
## Send a subrequest to Authelia to verify if the user is authenticated and has permission to access the resource.
auth_request /internal/authelia/authz;

## Comment this line if you're using nginx without the http_set_misc module.
set_escape_uri $target_url $scheme://$host$request_uri;

## Uncomment this line if you're using NGINX without the http_set_misc module.
# set $target_url $scheme://$host$request_uri;

## Save the upstream response headers from Authelia to variables.
auth_request_set $user $upstream_http_remote_user;
auth_request_set $groups $upstream_http_remote_groups;
auth_request_set $name $upstream_http_remote_name;
auth_request_set $email $upstream_http_remote_email;

## Inject the response headers from the variables into the request made to the backend.
proxy_set_header Remote-User $user;
proxy_set_header Remote-Groups $groups;
proxy_set_header Remote-Name $name;
proxy_set_header Remote-Email $email;

## If the subreqest returns 200 pass to the backend, if the subrequest returns 401 redirect to the portal.
error_page 401 =302 /internal/authelia/authz/detect?rd=$target_url;
```

## FAQ

### Why are both the X-Forwarded-* and X-Original-URL headers required?

The `X-Forwarded-*` headers are required for Authelia to function properly itself when you are making requests to the
portal or API. This means that the `X-Forwarded-*` headers are not essential for anything other than Authelia itself. We
do however recommend you use them.

The `X-Original-URL` header is required for the `auth_request` directive to work properly. This header was chosen simply
so that it's natively compatible with the [Kubernetes](#kubernetes) integrations. This means most of the time you do not
need to include it, only for the `auth_request` directive to work.

### I want to run nginx on a custom port, how do I do that?

If you're using nginx with a custom port i.e. not 443 you will be required to adapt this configuration to handle this.
Specifically you will need to change the `proxy_set_header X-Forwarded-Host` and `proxy_set_header X-Original-URL`
directives. The advice is to either replace all instances of `$host` with `$host:{port}` i.e. static configuration or
create a map.

#### Static Configuration Example

Before:

```nginx
proxy_set_header X-Forwarded-Host $host;
proxy_set_header X-Original-URL $scheme://$host$request_uri;
```

After (assuming port 8080):

```nginx
proxy_set_header X-Forwarded-Host $host:8080;
proxy_set_header X-Original-URL $scheme://$host:8080$request_uri;
```

#### Map Example

You need to add this map in the `http {}` block for your configuration.

```nginx
http {
    map $http_host $port_suffix {
        "~:(?<port>\d+)$"  ":$port";
        default            "";
    }
}
```

Before:

```nginx
proxy_set_header X-Forwarded-Host $host;
proxy_set_header X-Original-URL $scheme://$host$request_uri;
```

After (assuming port 8080):

```nginx
proxy_set_header X-Forwarded-Host $host$port_suffix;
proxy_set_header X-Original-URL $scheme://$host$port_suffix$request_uri;
```

## Kubernetes

Authelia supports some of the [NGINX] based Kubernetes Ingress. See the
[Kubernetes Integration Guide](../kubernetes/nginx-ingress.md) for more information.

## See Also

- [NGINX ngx_http_auth_request_module Module Documentation](https://nginx.org/en/docs/http/ngx_http_auth_request_module.html)
- [NGINX ngx_http_realip_module Module Documentation](https://nginx.org/en/docs/http/ngx_http_realip_module.html)
- [Forwarded Headers]

[NGINX]: https://www.nginx.com/
[Forwarded Headers]: forwarded-headers
[linuxserver.io]: https://www.linuxserver.io/

---

<!-- source: integration/proxies/skipper.md -->

# Skipper

[Skipper] is probably supported by **Authelia**.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

## UNDER CONSTRUCTION

It's currently not certain, but fairly likely that [Skipper] is supported by **Authelia**. We wish to add documentation
and thus if anyone has this working please let us know.

We will aim to perform documentation for this on our own but there is no current timeframe.

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Trusted Proxies and Integration Security

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
In addition to this section which is important to read, you should read the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
and perform the validation steps as part of your regular security validation routine when using this integration.
{{< /callout >}}

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

_**Important:** The included example is **NOT** meant for production use. It's used expressly as an example to showcase
how you can configure multiple IP ranges. You should customize this example to fit your specific architecture and needs.
You should only include the specific IP address ranges of the trusted proxies within your architecture and should not
trust entire subnets unless that subnet only has trusted proxies and no other services._

## Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - you're using a different container name
    - you deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - you have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
- All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
  - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
    just testing or you want to use that specific domain

## Potential

Support for [Skipper] should be possible via [Skipper]'s
[Webhook Filter](https://opensource.zalando.com/skipper/reference/filters/#webhook).

## See Also

- [Skipper Webhook Filter Documentation](https://opensource.zalando.com/skipper/reference/filters/#webhook)
- [Forwarded Headers]

[Skipper]: https://opensource.zalando.com/skipper/
[Forwarded Headers]: forwarded-headers

---

<!-- source: integration/proxies/support.md -->

# Support

|                  Proxy                  | [Implementation] |                 [Standard](#standard)                 |                                [Kubernetes](#kubernetes)                                 |   [XHR Redirect](#xhr-redirect)   | [Request Method](#request-method) |
| :-------------------------------------: | :--------------: | :---------------------------------------------------: | :--------------------------------------------------------------------------------------: | :-------------------------------: | :-------------------------------: |
|     [Traefik] ([guide](/i/traefik))     |  [ForwardAuth]   |   {{% support support="full" link="/i/traefik" %}}    |  {{% support support="full" link="../../integration/kubernetes/traefik-ingress.md" %}}   |  {{% support support="full" %}}   |  {{% support support="full" %}}   |
|       [Caddy] ([guide](/i/caddy))       |  [ForwardAuth]   |    {{% support support="full" link="/i/caddy" %}}     |                            {{% support support="unknown" %}}                             |  {{% support support="full" %}}   |  {{% support support="full" %}}   |
|       [Envoy] ([guide](/i/envoy))       |    [ExtAuthz]    |    {{% support support="full" link="/i/envoy" %}}     | {{% support support="full" link="../../integration/kubernetes/envoy/introduction.md" %}} | {{% support support="unknown" %}} |  {{% support support="full" %}}   |
|       [NGINX] ([guide](/i/nginx))       |  [AuthRequest]   |    {{% support support="full" link="/i/nginx" %}}     |   {{% support support="full" link="../../integration/kubernetes/nginx-ingress.md" %}}    |          {{% support %}}          |  {{% support support="full" %}}   |
| [NGINX Proxy Manager] ([guide](/i/npm)) |  [AuthRequest]   |     {{% support support="full" link="/i/npm" %}}      |                            {{% support support="unknown" %}}                             |          {{% support %}}          |  {{% support support="full" %}}   |
|        [SWAG] ([guide](/i/swag))        |  [AuthRequest]   |     {{% support support="full" link="/i/swag" %}}     |                            {{% support support="unknown" %}}                             |          {{% support %}}          |  {{% support support="full" %}}   |
|     [HAProxy] ([guide](/i/haproxy))     |  [ForwardAuth]   |   {{% support support="full" link="/i/haproxy" %}}    |                            {{% support support="unknown" %}}                             | {{% support support="unknown" %}} |  {{% support support="full" %}}   |
|     [Skipper] ([guide](/i/skipper))     |  [ForwardAuth]   |   {{% support support="full" link="/i/skipper" %}}    |                            {{% support support="unknown" %}}                             | {{% support support="unknown" %}} | {{% support support="unknown" %}} |
| [Traefik] 1.x ([guide](/i/traefik/v1))  |  [ForwardAuth]   | {{% support support="legacy" link="/i/traefik/v1" %}} |                            {{% support support="unknown" %}}                             | {{% support support="legacy" %}}  | {{% support support="legacy" %}}  |
|                [Apache]                 |       N/A        |            {{% support link="#apache" %}}             |                                     {{% support %}}                                      |          {{% support %}}          |          {{% support %}}          |
|                  [IIS]                  |       N/A        |              {{% support link="#iis" %}}              |                                     {{% support %}}                                      |          {{% support %}}          |          {{% support %}}          |

[ForwardAuth]: ../../reference/guides/proxy-authorization.md#forwardauth
[AuthRequest]: ../../reference/guides/proxy-authorization.md#authrequest
[ExtAuthz]: ../../reference/guides/proxy-authorization.md#extauthz
[Implementation]: ../../reference/guides/proxy-authorization.md#implementations

Legend:

|               Icon                |                  Meaning                  |
| :-------------------------------: | :---------------------------------------: |
|  {{% support support="full" %}}   |                 Supported                 |
| {{% support support="unknown" %}} |                  Unknown                  |
| {{% support support="partial" %}} | Partially Supported and/or Legacy Support |
| {{% support support="legacy" %}}  | Previously / Formally Supported (Legacy)  |
|  {{% support support="none" %}}   |               Not Supported               |

## Support

### Standard

Standard support includes the essential features in securing an application with Authelia such as:

- Redirecting users to the Authelia portal if they are not authenticated.
- Redirecting users to the target application after authentication has occurred successfully.

It does not include actually running Authelia as a service behind the proxy, any proxy should be compatible with serving
the Authelia portal itself. Standard support is only important for protected applications.

### Kubernetes

While proxies that generally support Authelia outside a [Kubernetes] cluster, there are a few situations where that does
not translate to being possible when used as an [Ingress Controller]. There are various reasons for this such as the
reverse proxy in question does not even support running as a [Kubernetes] [Ingress Controller], or the required modules
to perform authentication transparently to the user are not typically available inside a cluster.

More information about [Kubernetes] deployments of Authelia can be read in the
[documentation](../../integration/kubernetes/introduction.md).

### XHR Redirect

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
The XHR is a deprecated web feature and applications should be using the new [Fetch API](https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API) which does not have
the same issues regarding redirects (the [Fetch API](https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API) allows developers to
[control how to handle them](https://developer.mozilla.org/en-US/docs/Web/API/Request/redirect)). As such the fact
a proxy does not support it should only be seen as a means to communicate a feature not that the proxy should not be
used.
{{< /callout >}}

XML HTTP Requests do not typically redirect browsers when returned 30x status codes. Instead, the standard method is to
return a 401 status code with a Location header. While this may seem trivial; currently there isn't wide support for it.
For example the nginx ngx_http_auth_request_module does not seem to support this in any way.

### Request Method

Authelia detects the upstream request method using the X-Forwarded-Method header. Some proxies set this out of the box,
some require you to configure this manually. At the present time all proxies that have
[Standard Support](#standard) do support this.

## Specific Proxy Notes

### HAProxy

[HAProxy] is only supported via a lua [module](https://github.com/haproxytech/haproxy-lua-http). Lua is typically not
available in [Kubernetes]. You would likely have to build your own [HAProxy] image.

### Envoy

[Envoy] is supported with Authelia v4.37.0 and higher via the [Envoy] proxy [external authorization] filter.

[external authorization]: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_authz/v3/ext_authz.proto.html#extensions-filters-http-ext-authz-v3-extauthz

### Caddy

[Caddy] needs to be version 2.5.1 or greater.

### Apache

[Apache] is not supported as it has no module that supports this kind of authentication method. It's not certain this
would even be possible, however if anyone did something like this in the future we'd be interested in a contribution.

### IIS

Microsoft [IIS] is not supported as it has no module that supports this kind of authentication method. It's not certain
this would even be possible, however if anyone did something like this in the future we'd be interested in a
contribution.

[NGINX]: https://www.nginx.com/
[NGINX Proxy Manager]: https://nginxproxymanager.com/
[SWAG]: https://docs.linuxserver.io/general/swag
[Traefik]: https://traefik.io/
[Caddy]: https://caddyserver.com/
[HAProxy]: https://www.haproxy.com/
[Envoy]: https://www.envoyproxy.io/
[Skipper]: https://opensource.zalando.com/skipper/
[Caddy]: https://caddyserver.com/
[Apache]: https://httpd.apache.org/
[IIS]: https://www.iis.net/
[Kubernetes]: https://kubernetes.io/
[Ingress Controller]: https://kubernetes.io/docs/concepts/services-networking/ingress-controllers/

---

<!-- source: integration/proxies/swag.md -->

# SWAG

[SWAG] is a reverse proxy supported by **Authelia**. It's an [NGINX] proxy container with bundled configurations to make
your life easier.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

## Introduction

As [SWAG] is a [NGINX] proxy with curated configurations, integration of **Authelia** with [SWAG] is very easy and you
only need to enabled two includes.

{{< callout context="note" title="Note" icon="outline/info-circle" >}}
All paths in this guide are the locations inside the container. You will have to either edit the files within
the container or adapt the path to the path you have mounted the relevant container path to.
{{< /callout >}}

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Requirements

[SWAG] supports the required [NGINX](nginx.md#requirements) requirements for **Authelia** out-of-the-box.

## Trusted Proxies and Integration Security

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
In addition to this section which is important to read, you should read the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
and perform the validation steps as part of your regular security validation routine when using this integration.
{{< /callout >}}

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

To configure trusted proxies for [SWAG] see the [NGINX] section on [Trusted Proxies](nginx.md#trusted-proxies).
Adapting this to [SWAG] is beyond the scope of this documentation.

### Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- You have followed the [Get Started](../prologue/get-started.md) guide and configured
- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - You're using a different container name
    - You deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - You have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
- All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
  - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
    just testing or you want to use that specific domain

### Docker Compose

The following docker compose example has various applications suitable for setting up an example environment.

It uses the [nginx image](https://github.com/linuxserver/docker-nginx) from [linuxserver.io] which includes all of the
required modules including the `http_set_misc` module.

It also includes the [nginx-proxy-confs](https://github.com/linuxserver/docker-mods/tree/nginx-proxy-confs) mod where
they have several configuration examples in the `/config/nginx/proxy-confs` directory. This can be omitted if desired.

If you're looking for a more complete solution [linuxserver.io] also have an nginx container called [SWAG](swag.md)
which includes ACME and various other useful utilities.

```yaml {title="compose.yml"}
---
networks:
  net:
    driver: 'bridge'

services:
  swag:
    container_name: 'swag'
    image: 'lscr.io/linuxserver/swag'
    restart: 'unless-stopped'
    networks:
      net:
        aliases:
          - '{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}'
    ports:
      - '80:80'
      - '443:443'
    volumes:
      - '${PWD}/data/swag:/config'
      ## Uncomment the line below if you want to use the Authelia configuration snippets.
      #- '${PWD}/data/nginx/snippets:/snippets'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
      URL: '{{< sitevar name="domain" nojs="example.com" >}}'
      SUBDOMAINS: 'www,whoami,auth,organizr'
      VALIDATION: 'http'
      STAGING: 'true'
    cap_add:
      - 'NET_ADMIN'
  authelia:
    container_name: '{{< sitevar name="host" nojs="authelia" >}}'
    image: 'authelia/authelia'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/authelia/config:/config'
    environment:
      TZ: 'Australia/Melbourne'
  organizr:
    container_name: 'organizr'
    image: 'organizr/organizr'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/organizr/config:/config'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
  whoami:
    container_name: 'whoami'
    image: 'docker.io/traefik/whoami'
    restart: 'unless-stopped'
    networks:
      net: {}
    environment:
      TZ: 'Australia/Melbourne'
...
```

### Configuration Options

There are two configuration options for [SWAG]. The recommended option is
[Using the Default Configuration](#option-1-using-the-default-configuration).

### Option 1: Using the Default Configuration

#### Configure Authelia Site Configuration

1. In the `/config/nginx/proxy-confs/` directory copy `authelia.subdomain.conf.sample` to `authelia.subdomain.conf`.
2. Edit `authelia.subdomain.conf` and adjust `server_name authelia.*;` to be `server_name auth.*;`.

#### Configure Organizr Site Configuration

We're using Organizr as an example application.

1. In the `/config/nginx/proxy-confs/` directory copy `organizr.subdomain.conf.sample` to `organizr.subdomain.conf`.
2. Edit `organizr.subdomain.conf` and remove the leading `#` (i.e. uncomment) the
3. `#include /config/nginx/authelia-server.conf;` line and the `#include /config/nginx/authelia-location.conf;` line.

#### Restart the Container

Once these changes have occurred you can restart [SWAG] and Organizr and Authelia should be configured correctly.

## Option 2: Using the Authelia Supplementary Configuration Snippets

See standard [NGINX](nginx.md) guide (which _can be used_ with [SWAG]) and run Authelia as its own subdomain.

### Prerequisite Steps

In the [SWAG] `/config` mount which is mounted to `${PWD}/data/swag` in our example:

1. Create a folder named `snippets/authelia`:
   - The `mkdir -p ${PWD}/data/swag/nginx/snippets/authelia` command should achieve this on Linux.
2. Create the `${PWD}/data/swag/nginx/snippets/authelia/location.conf` file which can be found [here](nginx.md#authelia-locationconf).
3. Create the `${PWD}/data/swag/nginx/snippets/authelia/authrequest.conf` file which can be found [here](nginx.md#authelia-authrequestconf).
   - Ensure you adjust the line `error_page 401 =302 https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/?rd=$target_url;` replacing `https://{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}/` with your external Authelia URL.

### Protected Application

In the server configuration for the application you want to protect:

1. Edit the `/config/nginx/proxy-confs/` file for the application you wish to protect.
2. Under the `#include /config/nginx/authelia-server.conf;` line which should be within the `server` block
   but not inside any `location` blocks add the following line: `include /config/nginx/snippets/authelia/location.conf;`.
3. Under the `#include /config/nginx/authelia-location.conf;` line which should be within the applications
   `location` block add the following line `include /config/nginx/snippets/authelia/authrequest.conf;`.

### Example

```nginx
server {
    listen 443 ssl;
    listen [::]:443 ssl;

    server_name whoami.*;

    include /config/nginx/ssl.conf;

    client_max_body_size 0;

    # Authelia: Step 1.
    #include /config/nginx/authelia-server.conf;
    include /config/nginx/snippets/authelia/location.conf;

    location / {
        # Authelia: Step 2.
        #include /config/nginx/authelia-location.conf;
        include /config/nginx/snippets/authelia/authrequest.conf;

        include /config/nginx/proxy.conf;
        resolver 127.0.0.11 valid=30s;
        set $upstream_app whoami;
        set $upstream_port 80;
        set $upstream_proto http;
        proxy_pass $upstream_proto://$upstream_app:$upstream_port;
    }
}
```

## See Also

- [Authelia NGINX Integration Documentation](nginx.md)
- [LinuxServer.io Setting Up Authelia With SWAG Documentation / Blog Post](https://www.linuxserver.io/blog/2020-08-26-setting-up-authelia)
- [NGINX ngx_http_auth_request_module Module Documentation](https://nginx.org/en/docs/http/ngx_http_auth_request_module.html)
- [Forwarded Headers]

[SWAG]: https://docs.linuxserver.io/general/swag
[NGINX]: https://www.nginx.com/
[Forwarded Headers]: forwarded-headers
[linuxserver.io]: https://www.linuxserver.io/

---

<!-- source: integration/proxies/traefik.md -->

# Traefik

[Traefik] is a reverse proxy supported by **Authelia**.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

## Requirements

Authelia by default only generally provides support for versions of products that are also supported by their respective
developer. As such we only support the versions [Traefik] officially provides support for. The versions and lifetime
of support for [Traefik] can be read about in the official
[Traefik Deprecation Notices](https://doc.traefik.io/traefik/deprecation/releases/) documentation.

It should be noted that while these are the listed versions that are supported you may have luck with older versions.

We can officially guarantee the following versions of [Traefik] as these are the versions we perform integration testing
with at the current time:

{{% supported-product product="traefik" format="* [Traefik $version](https://github.com/traefik/traefik/releases/tag/$version)" %}}

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Trusted Proxies and Integration Security

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
In addition to this section which is important to read, you should read the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
and perform the validation steps as part of your regular security validation routine when using this integration.
{{< /callout >}}

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

_**Important:** The included example is **NOT** meant for production use. It's used expressly as an example to showcase
how you can configure multiple IP ranges. You should customize this example to fit your specific architecture and needs.
You should only include the specific IP address ranges of the trusted proxies within your architecture and should not
trust entire subnets unless that subnet only has trusted proxies and no other services._

[Traefik] by default doesn't trust any other proxies requiring explicit configuration of which proxies are trusted
and removes potentially fabricated headers that are likely to lead to security issues, and it is difficult to configure
this incorrectly. This is an important security feature that is common with proxies with good security practices.

In the example we have four commented lines which configure `trustedIPs` which show an example on adding the following
networks to the trusted proxy list in [Traefik]:

- 10.0.0.0/8
- 172.16.0.0/12
- 192.168.0.0/16
- fc00::/7

See the [Entry Points](https://doc.traefik.io/traefik/routing/entrypoints) documentation for more information.

## Implementation

[Traefik] utilizes the [ForwardAuth](../../reference/guides/proxy-authorization.md#forwardauth) Authz implementation. The
associated [Metadata](../../reference/guides/proxy-authorization.md#forwardauth-metadata) should be considered required.

The examples below assume you are using the default
[Authz Endpoints Configuration](../../configuration/miscellaneous/server-endpoints-authz.md) or one similar to the
following minimal configuration:

```yaml {title="configuration.yml"}
server:
  endpoints:
    authz:
      forward-auth:
        implementation: 'ForwardAuth'
```

The examples below also assume you are using the modern
[Session Configuration](../../configuration/session/introduction.md) which includes the `domain`, `authelia_url`, and
`default_redirection_url` as a subkey of the `session.cookies` key as a list item. Below is an example of the modern
configuration as well as the legacy configuration for context.

{{< sessionTabs "Generate Random Password" >}}
{{< sessionTab "Modern" >}}

```yaml {title="configuration.yml"}
session:
  cookies:
    - domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
      authelia_url: 'https://{{</* sitevar name="subdomain-authelia" nojs="auth" */>}}.{{</* sitevar name="domain" nojs="example.com" */>}}'
      default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< sessionTab "Legacy" >}}

```yaml {title="configuration.yml"}
default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
session:
  domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< /sessionTabs >}}

## Configuration

Below you will find commented examples of the following docker deployment:

- [Traefik]
- Authelia portal
- Protected endpoint (Nextcloud)
- Protected endpoint with [Authorization] header for basic authentication (Heimdall)

The below configuration looks to provide examples of running [Traefik] 3.x with labels to protect your endpoint
(Nextcloud in this case).

Please ensure that you also setup the respective [ACME configuration](https://docs.traefik.io/https/acme/) for your
[Traefik] setup as this is not covered in the example below.

## Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - you're using a different container name
    - you deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - you have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
- All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
  - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
    just testing or you want to use that specific domain

### Docker Compose

This is an example configuration using [docker compose] labels:

```yaml {title="compose.yml"}
---
networks:
  net:
    driver: bridge
services:
  traefik:
    container_name: 'traefik'
    image: 'traefik:v3.5'
    restart: 'unless-stopped'
    command:
      - '--api=true'
      - '--api.dashboard=true'
      - '--api.insecure=false'
      - '--pilot.dashboard=false'
      - '--global.sendAnonymousUsage=false'
      - '--global.checkNewVersion=false'
      - '--log=true'
      - '--log.level=DEBUG'
      - '--log.filepath=/config/traefik.log'
      - '--providers.docker=true'
      - '--providers.docker.exposedByDefault=false'
      - '--entryPoints.http=true'
      - '--entryPoints.http.address=:8080/tcp'
      - '--entryPoints.http.http.redirections.entryPoint.to=https'
      - '--entryPoints.http.http.redirections.entryPoint.scheme=https'
      ## Please see the Forwarded Header Trust section of the Authelia Traefik Integration documentation.
      # - '--entryPoints.http.forwardedHeaders.trustedIPs=10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7'
      # - '--entryPoints.http.proxyProtocol.trustedIPs=10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7'
      - '--entryPoints.http.forwardedHeaders.insecure=false'
      - '--entryPoints.http.proxyProtocol.insecure=false'
      - '--entryPoints.https=true'
      - '--entryPoints.https.address=:8443/tcp'
      ## Please see the Forwarded Header Trust section of the Authelia Traefik Integration documentation.
      # - '--entryPoints.https.forwardedHeaders.trustedIPs=10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7'
      # - '--entryPoints.https.proxyProtocol.trustedIPs=10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7'
      - '--entryPoints.https.forwardedHeaders.insecure=false'
      - '--entryPoints.https.proxyProtocol.insecure=false'
    networks:
      net: {}
    ports:
      - '80:8080'
      - '443:8443'
    volumes:
      - '/var/run/docker.sock:/var/run/docker.sock'
      - '${PWD}/data/traefik:/config'
    labels:
      traefik.enable: 'true'
      traefik.http.routers.api.rule: 'Host(`traefik.{{< sitevar name="domain" nojs="example.com" >}}`)'
      traefik.http.routers.api.entryPoints: 'https'
      traefik.http.routers.api.tls: 'true'
      traefik.http.routers.api.service: 'api@internal'
      traefik.http.routers.api.middlewares: 'authelia@docker'
  authelia:
    container_name: '{{< sitevar name="host" nojs="authelia" >}}'
    image: 'authelia/authelia'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/authelia/config:/config'
    environment:
      TZ: "Australia/Melbourne"
    labels:
      traefik.enable: 'true'
      traefik.http.routers.authelia.rule: 'Host(`{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}`)'
      traefik.http.routers.authelia.entryPoints: 'https'
      traefik.http.routers.authelia.tls: 'true'
      traefik.http.middlewares.authelia.forwardAuth.address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth'
      ## The following commented line is for configuring the Authelia URL in the proxy. We strongly suggest this is
      ## configured in the Session Cookies section of the Authelia configuration.
      # traefik.http.middlewares.authelia.forwardAuth.address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth?authelia_url=https%3A%2F%2F{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}%2F'
      traefik.http.middlewares.authelia.forwardAuth.trustForwardHeader: 'true'
      traefik.http.middlewares.authelia.forwardAuth.maxResponseBodySize: '8192'
      traefik.http.middlewares.authelia.forwardAuth.authResponseHeaders: 'Remote-User,Remote-Groups,Remote-Email,Remote-Name'
  nextcloud:
    container_name: 'nextcloud'
    image: 'linuxserver/nextcloud'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/nextcloud/config:/config'
      - '${PWD}/data/nextcloud/data:/data'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
    labels:
      traefik.enable: 'true'
      traefik.http.routers.nextcloud.rule: 'Host(`nextcloud.{{< sitevar name="domain" nojs="example.com" >}}`)'
      traefik.http.routers.nextcloud.entryPoints: 'https'
      traefik.http.routers.nextcloud.tls: 'true'
      traefik.http.routers.nextcloud.middlewares: 'authelia@docker'
  heimdall:
    container_name: 'heimdall'
    image: 'linuxserver/heimdall'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/heimdall/config:/config'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
    labels:
      traefik.enable: 'true'
      traefik.http.routers.heimdall.rule: 'Host(`heimdall.{{< sitevar name="domain" nojs="example.com" >}}`)'
      traefik.http.routers.heimdall.entryPoints: 'https'
      traefik.http.routers.heimdall.tls: 'true'
      traefik.http.routers.heimdall.middlewares: 'authelia-basic@docker'
...
```

### YAML

This example uses a `compose.yml` similar to the one above however it has two major differences:

1. A majority of the configuration is in YAML instead of the `labels` section of the `compose.yml` file.
2. It connects to **Authelia** over TLS with client certificates which ensures that [Traefik] is a proxy
   authorized to communicate with **Authelia**. This expects that the
   [Server TLS](../../configuration/miscellaneous/server.md#tls) section is configured correctly.
   - The client certificates can easily be disabled by commenting the `cert` and `key` options in the `http.middlewares`
     section for the `forwardAuth` middlewares and the `certificates` in the `http.serversTransports` section.
   - The TLS communication can be disabled by commenting the entire `tls` section in the `http.middlewares` section for
     all `forwardAuth` middlewares, adjusting the `authelia` router in the `http.routers` section to use the
     `authelia-net@docker` service, and commenting the `authelia` service in the `http.service` section.

```yaml {title="compose.yml"}
---
networks:
  net:
    driver: 'bridge'
services:
  traefik:
    container_name: 'traefik'
    image: 'traefik:v3.5'
    restart: 'unless-stopped'
    command:
      - '--api=true'
      - '--api.dashboard=true'
      - '--api.insecure=false'
      - '--pilot.dashboard=false'
      - '--global.sendAnonymousUsage=false'
      - '--global.checkNewVersion=false'
      - '--log=true'
      - '--log.level=DEBUG'
      - '--log.filepath=/config/traefik.log'
      - '--providers.docker=true'
      - '--providers.docker.exposedByDefault=false'
      - '--providers.file=true'
      - '--providers.file.watch=true'
      - '--providers.file.directory=/config/dynamic'
      - '--entryPoints.http=true'
      - '--entryPoints.http.address=:8080/tcp'
      - '--entryPoints.http.http.redirections.entryPoint.to=https'
      - '--entryPoints.http.http.redirections.entryPoint.scheme=https'
      - '--entryPoints.https=true'
      - '--entryPoints.https.address=:8443/tcp'
    networks:
      net: {}
    ports:
      - '80:8080'
      - '443:8443'
    volumes:
      - '/var/run/docker.sock:/var/run/docker.sock'
      - '${PWD}/data/traefik/config:/config'
      - '${PWD}/data/traefik/certificates:/certificates'
    labels:
      traefik.enable: 'true'
  authelia:
    container_name: '{{< sitevar name="host" nojs="authelia" >}}'
    image: 'authelia/authelia'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/authelia/config:/config'
      - '${PWD}/data/authelia/certificates:/certificates'
    environment:
      TZ: 'Australia/Melbourne'
    labels:
      traefik.enable: 'true'
  nextcloud:
    container_name: 'nextcloud'
    image: 'linuxserver/nextcloud'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/nextcloud/config:/config'
      - '${PWD}/data/nextcloud/data:/data'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
    labels:
      traefik.enable: 'true'
  heimdall:
    container_name: 'heimdall'
    image: 'linuxserver/heimdall'
    restart: 'unless-stopped'
    networks:
      net: {}
    volumes:
      - '${PWD}/data/heimdall/config:/config'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
    labels:
      traefik.enable: 'true'
  whoami:
    container_name: 'whoami'
    image: 'traefik/whoami:latest'
    restart: 'unless-stopped'
    networks:
      net: {}
    environment:
      TZ: 'Australia/Melbourne'
    labels:
      traefik.enable: 'true'
...
```

This file is part of the dynamic configuration and should have the path
`${PWD}/data/traefik/config/dynamic/traefik.yml`. Please see the [Traefik] service and the volume that mounts the
`${PWD}/data/traefik/config` in the docker compose above.

```yaml {title="traefik.yml"}
---
entryPoints:
  web:
    proxyProtocol:
      insecure: false
      trustedIPs: []
    forwardedHeaders:
      insecure: false
      trustedIPs: []
  websecure:
    proxyProtocol:
      insecure: false
      trustedIPs: []
    forwardedHeaders:
      insecure: false
      trustedIPs: []
tls:
  options:
    modern:
      minVersion: 'VersionTLS13'
    intermediate:
      minVersion: 'VersionTLS12'
      cipherSuites:
        - 'TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256'
        - 'TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256'
        - 'TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384'
        - 'TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384'
        - 'TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305'
        - 'TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305'
http:
  middlewares:
    authelia:
      forwardAuth:
        address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth'
        ## The following commented line is for configuring the Authelia URL in the proxy. We strongly suggest this is
        ## configured in the Session Cookies section of the Authelia configuration.
        # address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth?authelia_url=https%3A%2F%2F{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}%2F'
        trustForwardHeader: true
        maxResponseBodySize: 8192
        authResponseHeaders:
          - 'Remote-User'
          - 'Remote-Groups'
          - 'Remote-Email'
          - 'Remote-Name'
        tls:
          ca: '/certificates/ca.public.crt'
          cert: '/certificates/traefik.public.crt'
          key: '/certificates/traefik.private.pem'
    authelia-basic:
      forwardAuth:
        address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/verify?auth=basic'
        trustForwardHeader: true
        maxResponseBodySize: 8192
        authResponseHeaders:
          - 'Remote-User'
          - 'Remote-Groups'
          - 'Remote-Email'
          - 'Remote-Name'
        tls:
          ca: '/certificates/ca.public.crt'
          cert: '/certificates/traefik.public.crt'
          key: '/certificates/traefik.private.pem'
  routers:
    traefik:
      rule: 'Host(`traefik.{{< sitevar name="domain" nojs="example.com" >}}`)'
      entryPoints: 'websecure'
      service: 'api@internal'
      middlewares:
        - 'authelia@file'
      tls:
        options: 'modern@file'
        certResolver: 'default'
        domains:
          - main: '{{< sitevar name="domain" nojs="example.com" >}}'
            sans:
              - '*.{{< sitevar name="domain" nojs="example.com" >}}'
    whoami:
      rule: 'Host(`whoami.{{< sitevar name="domain" nojs="example.com" >}}`)'
      entryPoints: 'websecure'
      service: 'whoami-net@docker'
      middlewares:
        - 'authelia@file'
      tls:
        options: 'modern@file'
        certResolver: 'default'
        domains:
          - main: '{{< sitevar name="domain" nojs="example.com" >}}'
            sans:
              - '*.{{< sitevar name="domain" nojs="example.com" >}}'
    nextcloud:
      rule: 'Host(`nextcloud.{{< sitevar name="domain" nojs="example.com" >}}`)'
      entryPoints: 'websecure'
      service: 'nextcloud-net@docker'
      middlewares:
        - 'authelia@file'
      tls:
        options: 'modern@file'
        certResolver: 'default'
        domains:
          - main: '{{< sitevar name="domain" nojs="example.com" >}}'
            sans:
              - '*.{{< sitevar name="domain" nojs="example.com" >}}'
    heimdall:
      rule: 'Host(`heimdall.{{< sitevar name="domain" nojs="example.com" >}}`)'
      entryPoints: 'websecure'
      service: 'heimdall-net@docker'
      middlewares:
        - 'authelia-basic@file'
      tls:
        options: 'modern@file'
        certResolver: 'default'
        domains:
          - main: '{{< sitevar name="domain" nojs="example.com" >}}'
            sans:
              - '*.{{< sitevar name="domain" nojs="example.com" >}}'
    authelia:
      rule: 'Host(`{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}`)'
      entryPoints: 'websecure'
      service: 'authelia@file'
      tls:
        options: 'modern@file'
        certResolver: 'default'
        domains:
          - main: '{{< sitevar name="domain" nojs="example.com" >}}'
            sans:
              - '*.{{< sitevar name="domain" nojs="example.com" >}}'
  services:
    authelia:
      loadBalancer:
        servers:
          - url: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/'
        serversTransport: 'autheliaMutualTLS'
  serversTransports:
    autheliaMutualTLS:
      certificates:
        - certFile: '/certificates/traefik.public.crt'
          keyFile: '/certificates/traefik.private.pem'
      rootCAs:
        - '/certificates/ca.public.crt'
...
```

## Kubernetes

Authelia supports some of the [Traefik] based Kubernetes Ingress. See the
[Kubernetes Integration Guide](../kubernetes/traefik-ingress.md) for more information.

## Frequently Asked Questions

### Basic Authentication

Authelia provides the means to be able to authenticate your first factor via the [Proxy-Authorization] header, this
is compatible with [Traefik].

If you have a use-case which requires the use of the [Authorization] header/basic authentication login prompt you can
call Authelia's `/api/verify?auth=basic` endpoint to force a switch to the [Authorization] header.

### Middleware authelia@docker not found

If [Traefik] and **Authelia** are defined in different docker compose stacks you may experience an issue where [Traefik]
complains that: `middleware authelia@docker not found`.

This can be avoided a couple different ways:

1. Ensure **Authelia** container is up before [Traefik] is started:
   - Utilize the [depends_on](https://docs.docker.com/compose/compose-file/#depends_on) option
2. Define the **Authelia** middleware on your [Traefik] container. See the below example.

```yaml {title="compose.yml"}
traefik.http.middlewares.authelia.forwardAuth.address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth'
## The following commented line is for configuring the Authelia URL in the proxy. We strongly suggest this is
## configured in the Session Cookies section of the Authelia configuration.
# traefik.http.middlewares.authelia.forwardAuth.address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth?authelia_url=https%3A%2F%2F{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}%2F'
traefik.http.middlewares.authelia.forwardAuth.trustForwardHeader: 'true'
traefik.http.middlewares.authelia.forwardAuth.maxResponseBodySize: '8192'
traefik.http.middlewares.authelia.forwardAuth.authResponseHeaders: 'Remote-User,Remote-Groups,Remote-Email,Remote-Name'
```

## See Also

- [Traefik ForwardAuth Documentation](https://doc.traefik.io/traefik/middlewares/http/forwardauth/)
- [Traefik Forwarded Headers Documentation](https://doc.traefik.io/traefik/routing/entrypoints/#forwarded-headers)
- [Traefik Proxy Protocol Documentation](https://doc.traefik.io/traefik/routing/entrypoints/#proxyprotocol)
- [Forwarded Headers]

[docker compose]: https://docs.docker.com/compose/
[Traefik]: https://docs.traefik.io/
[Forwarded Headers]: forwarded-headers
[Authorization]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Authorization
[Proxy-Authorization]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Proxy-Authorization

---

<!-- source: integration/proxies/traefikv1.md -->

# Traefik v1

[Traefik] v1 is a reverse proxy formally supported by **Authelia**.

_**Important:** When using these guides, it's important to recognize that we cannot provide a guide for every possible
method of deploying a proxy. These guides show a suggested setup only, and you need to understand the proxy
configuration and customize it to your needs. To-that-end, we include links to the official proxy documentation
throughout this documentation and in the [See Also](#see-also) section._

{{< callout context="caution" title="Important Note" icon="outline/alert-triangle" >}}
Traefik formally has removed support for this version of Traefik. As such we no longer formally support it either. This
guide will remain at least for a time as a form of legacy support.
{{< /callout >}}

## Get started

It's **_strongly recommended_** that users setting up _Authelia_ for the first time take a look at our
[Get started](../prologue/get-started.md) guide. This takes you through various steps which are essential to
bootstrapping _Authelia_.

## Trusted Proxies and Integration Security

{{< callout context="danger" title="Security Note" icon="outline/alert-octagon" >}}
In addition to this section which is important to read, you should read the
[Validating Forwarded Authentication](../../reference/guides/validating-forwarded-authentication.md) reference guide
and perform the validation steps as part of your regular security validation routine when using this integration.
{{< /callout >}}

_**Important:** You should read the [Forwarded Headers] section and this section as part of any proxy configuration.
Especially if you have never read it before._

_**Important:** The included example is **NOT** meant for production use. It's used expressly as an example to showcase
how you can configure multiple IP ranges. You should customize this example to fit your specific architecture and needs.
You should only include the specific IP address ranges of the trusted proxies within your architecture and should not
trust entire subnets unless that subnet only has trusted proxies and no other services._

[Traefik] by default doesn't trust any other proxies requiring explicit configuration of which proxies are trusted
and removes potentially fabricated headers that are likely to lead to security issues, and it is difficult to configure
this incorrectly. This is an important security feature that is common with proxies with good security practices.

In the example we have four commented lines which configure `TrustedIPs` which show an example on adding the following
networks to the trusted proxy list in [Traefik]:

- 10.0.0.0/8
- 172.16.0.0/12
- 192.168.0.0/16
- fc00::/7

## Assumptions and Adaptation

This guide makes a few assumptions. These assumptions may require adaptation in more advanced and complex scenarios. We
can not reasonably have examples for every advanced configuration option that exists. Some of these values can
automatically be replaced with documentation variables.

{{< sitevar-preferences >}}

The following are the assumptions we make:

- Deployment Scenario:
  - Single Host
  - Authelia is deployed as a Container with the container name `{{< sitevar name="host" nojs="authelia" >}}` on port `{{< sitevar name="port" nojs="9091" >}}`
  - Proxy is deployed as a Container on a network shared with Authelia
- The above assumption means that Authelia should be accessible to the proxy on `{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}` and as such:
  - You will have to adapt all instances of the above URL to be `https://` if Authelia configuration has a TLS key and
    certificate defined
  - You will have to adapt all instances of `{{< sitevar name="host" nojs="authelia" >}}` in the URL if:
    - you're using a different container name
    - you deployed the proxy to a different location
  - You will have to adapt all instances of `{{< sitevar name="port" nojs="9091" >}}` in the URL if:
    - you have adjusted the default port in the configuration
  - You will have to adapt the entire URL if:
    - Authelia is on a different host to the proxy
- All services are part of the `{{< sitevar name="domain" nojs="example.com" >}}` domain:
  - This domain and the subdomains will have to be adapted in all examples to match your specific domains unless you're
    just testing or you want to use that specific domain

## Implementation

[Traefik] utilizes the [ForwardAuth](../../reference/guides/proxy-authorization.md#forwardauth) Authz implementation. The
associated [Metadata](../../reference/guides/proxy-authorization.md#forwardauth-metadata) should be considered required.

The examples below assume you are using the default
[Authz Endpoints Configuration](../../configuration/miscellaneous/server-endpoints-authz.md) or one similar to the
following minimal configuration:

```yaml {title="configuration.yml"}
server:
  endpoints:
    authz:
      forward-auth:
        implementation: 'ForwardAuth'
```

The examples below also assume you are using the modern
[Session Configuration](../../configuration/session/introduction.md) which includes the `domain`, `authelia_url`, and
`default_redirection_url` as a subkey of the `session.cookies` key as a list item. Below is an example of the modern
configuration as well as the legacy configuration for context.

{{< sessionTabs "Generate Random Password" >}}
{{< sessionTab "Modern" >}}

```yaml {title="configuration.yml"}
session:
  cookies:
    - domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
      authelia_url: 'https://{{</* sitevar name="subdomain-authelia" nojs="auth" */>}}.{{</* sitevar name="domain" nojs="example.com" */>}}'
      default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< sessionTab "Legacy" >}}

```yaml {title="configuration.yml"}
default_redirection_url: 'https://www.{{</* sitevar name="domain" nojs="example.com" */>}}'
session:
  domain: '{{</* sitevar name="domain" nojs="example.com" */>}}'
```

{{< /sessionTab >}}
{{< /sessionTabs >}}

## Configuration

Below you will find commented examples of the following docker deployment:

- [Traefik] 1.x
- Authelia portal
- Protected endpoint (Nextcloud)
- Protected endpoint with `Authorization` header for basic authentication (Heimdall)

The below configuration looks to provide examples of running [Traefik] v1 with labels to protect your endpoint
(Nextcloud in this case).

Please ensure that you also setup the respective [ACME](https://docs.traefik.io/v1.7/configuration/acme/) configuration
for your [Traefik] setup as this is not covered in the example below.

### Basic Authentication

Authelia provides the means to be able to authenticate your first factor via the `Proxy-Authorization` header.
Given that this is not compatible with [Traefik] 1.x you can call the **Authelia** `/api/verify` endpoint with the
`auth=basic` query parameter to force a switch to the `Authentication` header.

#### compose.yml

```yaml {title="compose.yml"}
networks:
  net:
    driver: 'bridge'
services:
  traefik:
    image: 'traefik:v1.7.34-alpine'
    container_name: 'traefik'
    volumes:
      - '/var/run/docker.sock:/var/run/docker.sock'
    networks:
      net: {}
    labels:
      traefik.frontend.rule: 'Host:traefik.{{< sitevar name="domain" nojs="example.com" >}}'
      traefik.port: '8081'
    ports:
      - '80:80'
      - '443:443'
      - '8081:8081'
    restart: 'unless-stopped'
    command:
      - '--api'
      - '--api.entrypoint=api'
      - '--docker'
      - '--defaultEntryPoints=https'
      - '--logLevel=DEBUG'
      - '--traefikLog=true'
      - '--traefikLog.filepath=/var/log/traefik.log'
      - '--entryPoints=Name:http Address::80'
      - '--entryPoints=Name:https Address::443 TLS'
      ## See the Forwarded Header Trust section. Comment the above two lines, then uncomment and customize the next two lines to configure the TrustedIPs.
      # - '--entryPoints=Name:http Address::80 ForwardedHeaders.TrustedIPs:10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7 ProxyProtocol.TrustedIPs:10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7'
      # - '--entryPoints=Name:https Address::443 TLS ForwardedHeaders.TrustedIPs:10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7 ProxyProtocol.TrustedIPs:10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7'
      - '--entryPoints=Name:api Address::8081'
  authelia:
    image: 'authelia/authelia'
    container_name: '{{< sitevar name="host" nojs="authelia" >}}'
    volumes:
      - '/path/to/authelia:/config'
    networks:
      net: {}
    labels:
      traefik.frontend.rule: 'Host:{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}'
    restart: 'unless-stopped'
    environment:
      TZ: 'Australia/Melbourne'
  nextcloud:
    image: 'linuxserver/nextcloud'
    container_name: 'nextcloud'
    volumes:
      - '/path/to/nextcloud/config:/config'
      - '/path/to/nextcloud/data:/data'
    networks:
      net: {}
    labels:
      traefik.frontend.rule: 'Host:nextcloud.{{< sitevar name="domain" nojs="example.com" >}}'
      traefik.frontend.auth.forward.address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth'
      ## The following commented line is for configuring the Authelia URL in the proxy. We strongly suggest this is
      ## configured in the Session Cookies section of the Authelia configuration.
      # traefik.frontend.auth.forward.address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth?authelia_url=https%3A%2F%2F{{< sitevar name="subdomain-authelia" nojs="auth" >}}.{{< sitevar name="domain" nojs="example.com" >}}%2F'
      traefik.frontend.auth.forward.trustForwardHeader: 'true'
      traefik.frontend.auth.forward.authResponseHeaders: 'Remote-User,Remote-Groups,Remote-Email,Remote-Name'
    restart: 'unless-stopped'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
  heimdall:
    image: 'linuxserver/heimdall'
    container_name: 'heimdall'
    volumes:
      - '/path/to/heimdall/config:/config'
    networks:
      net: {}
    labels:
      traefik.frontend.rule: 'Host:heimdall.{{< sitevar name="domain" nojs="example.com" >}}'
      traefik.frontend.auth.forward.address: '{{< sitevar name="tls" nojs="http" >}}://{{< sitevar name="host" nojs="authelia" >}}:{{< sitevar name="port" nojs="9091" >}}/api/authz/forward-auth/basic'
      traefik.frontend.auth.forward.trustForwardHeader: 'true'
      traefik.frontend.auth.forward.authResponseHeaders: 'Remote-User,Remote-Groups,Remote-Email,Remote-Name'
    restart: 'unless-stopped'
    environment:
      PUID: '1000'
      PGID: '1000'
      TZ: 'Australia/Melbourne'
```

## See Also

- [Traefik v1 Documentation](https://doc.traefik.io/traefik/v1.7/)
- [Traefik v1 All Available Options](https://doc.traefik.io/traefik/v1.7/configuration/entrypoints/#all-available-options)
- [Forwarded Headers]

[Traefik]: https://docs.traefik.io/v1.7/
[Forwarded Headers]: forwarded-headers

---

<!-- source: reference/guides/webauthn.md -->

# WebAuthn

## Recommended Configurations

When we introduced WebAuthn the configuration was incredibly basic. As time has progressed we've added a lot of
security and trust focused options so we can leverage the technology available more. This section contains various
recommended configurations.

### Passkeys

The following is a configuration that's compliant with NIST recommendations.

```yaml
# yaml-language-server: $schema=https://www.authelia.com/schemas/latest/json-schema/configuration.json
webauthn:
  enable_passkey_login: true
  attestation_conveyance_preference: 'direct'
  filtering:
    prohibit_backup_eligibility: true
  metadata:
    enabled: true
    validate_trust_anchor: true
    validate_entry: true
    validate_status: true
    validate_entry_permit_zero_aaguid: false
```

## Metadata Status

Some areas of the configuration allow filtering devices based on the metadata status. This serves as a list of these
status values.

|             Value              |                                                                                                                                                                                                                Description                                                                                                                                                                                                                |
| :----------------------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------: |
|      `NOT_FIDO_CERTIFIED`      |                                                                                                                                                                                                 This authenticator is not FIDO certified.                                                                                                                                                                                                 |
|        `FIDO_CERTIFIED`        |                                                                                                                                              This authenticator has passed FIDO functional certification. This certification scheme is phased out and will be replaced by FIDO_CERTIFIED_L1.                                                                                                                                              |
|      `FIDO_CERTIFIED_L1`       |                                                                                                                                                   The authenticator has passed FIDO Authenticator certification at level 1. This level is the more strict successor of FIDO_CERTIFIED.                                                                                                                                                    |
|    `FIDO_CERTIFIED_L1plus`     |                                                                                                                                                              The authenticator has passed FIDO Authenticator certification at level 1+. This level is the more than level 1.                                                                                                                                                              |
|      `FIDO_CERTIFIED_L2`       |                                                                                                                                                            The authenticator has passed FIDO Authenticator certification at level 2. This level is more strict than level 1+.                                                                                                                                                             |
|    `FIDO_CERTIFIED_L2plus`     |                                                                                                                                                            The authenticator has passed FIDO Authenticator certification at level 2+. This level is more strict than level 2.                                                                                                                                                             |
|      `FIDO_CERTIFIED_L3`       |                                                                                                                                                            The authenticator has passed FIDO Authenticator certification at level 3. This level is more strict than level 2+.                                                                                                                                                             |
|    `FIDO_CERTIFIED_L3plus`     |                                                                                                                                                            The authenticator has passed FIDO Authenticator certification at level 3+. This level is more strict than level 3.                                                                                                                                                             |
|   `USER_VERIFICATION_BYPASS`   |                                                                                                                  Security: Indicates that malware is able to bypass the user verification. This means that the authenticator could be used without the user’s consent and potentially even without the user’s knowledge.                                                                                                                  |
|  `ATTESTATION_KEY_COMPROMISE`  | Security: Indicates that an attestation key for this authenticator is known to be compromised. The relying party SHOULD check the certificate field and use it to identify the compromised authenticator batch. If the certificate field is not set, the relying party should reject all new registrations of the compromised authenticator. The Authenticator manufacturer should set the date to the date when compromise has occurred. |
|  `USER_KEY_REMOTE_COMPROMISE`  |                                                                 Security: This authenticator has identified weaknesses that allow registered keys to be compromised and should not be trusted. This would include both, e.g. weak entropy that causes predictable keys to be generated or side channels that allow keys or signatures to be forged, guessed or extracted.                                                                 |
| `USER_KEY_PHYSICAL_COMPROMISE` |                                                                 Security: This authenticator has identified weaknesses that allow registered keys to be compromised and should not be trusted. This would include both, e.g. weak entropy that causes predictable keys to be generated or side channels that allow keys or signatures to be forged, guessed or extracted.                                                                 |
|       `UPDATE_AVAILABLE`       |                                                                                                                                                                                        A software or firmware update is available for the device.                                                                                                                                                                                         |
|           `REVOKED`            |                                                                                 The FIDO Alliance has determined that this authenticator should not be trusted for any reason. For example if it is known to be a fraudulent product or contain a deliberate backdoor. Relying parties SHOULD reject any future registration of this authenticator model.                                                                                 |
|   `SELF_ASSERTION_SUBMITTED`   |                                                                                                                     The authenticator vendor has completed and submitted the self-certification checklist to the FIDO Alliance. If this completed checklist is publicly available, the URL will be specified in url.                                                                                                                      |
