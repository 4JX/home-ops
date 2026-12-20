---
title: Authentication and SSO
created: 2026-12-21
tags: [authentication, sso, gitops]
aliases: [notes/auth-and-sso]
---

On choosing the backend that would power authentication in the cluster and the considerations made along the way.

## authentik

[authentik](https://goauthentik.io/) is an identity provider that manages users, groups and access to applications. It lets you build sign-in flows out of individual steps, such as prompting for a password or checking a second factor.

It can provide single sign-on over OpenID Connect or SAML, act as an LDAP server and handle authentication through a reverse proxy for apps without built-in SSO support.

This is what I had experience with coming from [nixos-lab](https://github.com/4JX/nixos-lab/tree/570dcd64a730a8e60f9d65d9185e19f207b4acbc/home-server/containers/authentik). Despite it's powerful set of features most of the configuration needs to be done through the UI and at times it felt unintuitive with how much it was trying to do at once.

## TinyAuth + Pocket ID

[TinyAuth](https://github.com/tinyauthapp/tinyauth) and [Pocket ID](https://github.com/pocket-id/pocket-id) are two authentication solutions that have seen a lot of growth in recent times and are often paired together.

TinyAuth provides the standard suite of features you'd expect for authentication and authorization, while PocketID's main appeal is it's passkeys first approach.

Between the two, they covered just about everything the cluster needed without much of the extra complexity of authentik. Though for this cluster both password and passkey based authentication were wanted, so the main drawback was having to configure and maintain two separate applications for sign-in.

> [!info] Revising PocketID
> Pocket ID looks a bit more polished since 3.0. With the help of the [operator](https://github.com/aclerici38/pocket-id-operator) it could eventually substitute Authelia, but it's passkey only focus leaves it out for now.

## Kanidm + Kaniop

[Kanidm](https://github.com/kanidm/kanidm) combines a directory of users and groups with single sign-on for applications. [Kaniop](https://github.com/pando85/kaniop) is a Kubernetes operator that lets you manage Kanidm instances, users and groups through Kubernetes resources.

Both were less familiar territory. There were also fewer examples to go by in the home lab repositories I came across, so this option didn't get much further than an initial look.

## Authelia

[Authelia](https://www.authelia.com/) is an authentication and access control service that handles both OIDC and forward auth. It can look up users and groups in an LDAP directory such as [LLDAP](https://github.com/lldap/lldap), a lightweight directory server with a web UI.

The cluster uses Authelia for authentication and LLDAP for the user directory. Authelia is well established, has extensive documentation and supports passwords, two-factor authentication and passkeys. Both OIDC clients and forward auth policies can be configured in YAML.

LLDAP is used to store users and groups, leaving sign-in and access policies to Authelia. That makes it relatively easy to port the list of users and groups if the cluster ever moves away to another solution.

One minor inconvenience is that adding an OIDC client involves changes in two places. For example, [WireGuard Portal](https://github.com/4JX/home-ops/blob/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/apps/vpn/wg-portal/app/config/config.yaml#L22-L37) maps the groups it gets from Authelia to its own `user_groups` field and grants admin access to members of `wg_portal_admin`.

```yaml
field_map:
  user_identifier: preferred_username
  user_groups: groups
admin_mapping:
  admin_group_regex: ^wg_portal_admin$
```

The policy that decides who can sign in to the portal lives in [Authelia's configuration](https://github.com/4JX/home-ops/blob/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/apps/security/authelia/app/config/configuration.yml#L93-L111). It limits access to the `wg-portal` client to members of `wg_portal_user` or `wg_portal_admin`.

This is not a major issue as everything still lives in Git, but something like Pocket ID with the operator or Kanidm might fit better long term.
