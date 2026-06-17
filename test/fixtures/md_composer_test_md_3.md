---
title: "Composer Fixture Three - Apps System Manual"
slug: "composer-fixture-three-apps-manual"
fixture_id: "md_composer_test_md_3"
source_manual: "_my_docs/apps/apps_manual_v2.md"
fixture_kind: "markdown"
status: "published"
category: "apps"
tags:
  - md-composer
  - apps
  - fixtures
  - comprehensive
composer_fixture:
  source: "apps_manual_v2"
  includes_images: true
  includes_mermaid: true
  includes_tables: true
  includes_inline_elements: true
  includes_liquid: true
  includes_math: true
  expected_primary_heading: "trunk2twig Apps System Manual v2"
---

# trunk2twig Apps System Manual v2

Badge::-Apps Manual.primary(role:badge)
Icon::-boxes(role:icon)
Directive::-fixture-source(role:directive target:apps-manual-v2 source:"_my_docs/apps/apps_manual_v2.md")
Tooltip::-Composer fixture based on the apps manual(role:tooltip)

![Apps system overview](https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=1400&q=80 "Networked application modules")

> **Version**: 2.2 | **Last Updated**: 2026-02-23
> **Audience**: System administrators, tenant owners, team leads, and developers

This manual covers the trunk2twig Apps system -- the hierarchical application management framework that controls what features are available to tenants, teams, and individual users. It includes detailed documentation for app types, the Taxonomy system, MD Docs, Games, Plans & Products, and the full permissions model.

---

## Table of Contents

### Part 1: Concepts & Architecture
Directive::-toc-part-1(role:directive target:concepts action:include)
- [1.1 What Are Apps?](#11-what-are-apps)
- [1.2 App Types (Critical)](#12-app-types-critical)
- [1.3 App Hierarchy: Root Apps & Sub-Apps](#13-app-hierarchy-root-apps--sub-apps)
- [1.4 App Attachments (Utility-to-Content Linking)](#14-app-attachments-utility-to-content-linking)
- [1.5 The Four-Layer Access Control Model](#15-the-four-layer-access-control-model)

### Part 2: Admin Guide
Directive::-toc-part-2(role:directive target:admin action:include)
- [2.1 Managing Apps (Superuser)](#21-managing-apps-superuser)
- [2.2 Tenant Apps: Enabling & Configuring Apps](#22-tenant-apps-enabling--configuring-apps)
- [2.3 Team Access Rules](#23-team-access-rules)
- [2.4 Permission Levels](#24-permission-levels)
- [2.5 Membership Permissions (Per-User)](#25-membership-permissions-per-user)
- [2.6 Common Scenarios](#26-common-scenarios)

### Part 3: App Deep Dives
Directive::-toc-part-3(role:directive target:deep-dives action:include)
- [3.1 Content Apps (Pages, Posts, Media)](#31-content-apps-pages-posts-media)
- [3.2 MD Docs (Markdown Documents)](#32-md-docs-markdown-documents)
- [3.3 Games (Interactive)](#33-games-interactive)
- [3.4 Taxonomy (Categories, Tags, Labels)](#34-taxonomy-categories-tags-labels)
- [3.5 Plans & Products (System)](#35-plans--products-system)

### Part 4: Developer Guide
Directive::-toc-part-4(role:directive target:developer-guide action:include)
- [4.1 Registering a New App](#41-registering-a-new-app)
- [4.2 Registering Sub-Apps](#42-registering-sub-apps)
- [4.3 Registering Utility Apps & Attachments](#43-registering-utility-apps--attachments)
- [4.4 Controller Integration](#44-controller-integration)
- [4.5 Policy Integration](#45-policy-integration)
- [4.6 Key Files Reference](#46-key-files-reference)

### Appendices
Directive::-toc-appendices(role:directive target:appendices action:include)
- [A: Current App Registry](#appendix-a-current-app-registry)
- [B: TenantApp Settings Reference](#appendix-b-tenantapp-settings-reference)
- [C: Filter Expression Quick Reference (MD Docs)](#appendix-c-filter-expression-quick-reference-md-docs)

---

# Part 1: Concepts & Architecture

## 1.1 What Are Apps?

Directive::-concept-intro(role:directive target:apps action:take)
Status::-Published.success(role:status)
{{ tenant.name | default: "Fixture Tenant" }} uses this document to exercise Markdown, Liquid, and composer extraction against a long-form operational manual.

An **App** is a feature module in trunk2twig. Apps are the building blocks of the platform -- each one provides a distinct capability (blogging, media management, games, taxonomy, etc.). The app system provides:

- **Feature toggling** -- Enable or disable any feature per tenant
- **Hierarchical organization** -- Apps can contain sub-apps (e.g., Games contains Tetris)
- **Granular permissions** -- Control access at the tenant, team, and individual user level
- **Cross-app services** -- Utility apps like Taxonomy can serve multiple content apps

**Key principle**: App records are **global** (shared across all tenants). What changes per tenant is whether the app is *enabled* and how it is *configured* -- that's handled by TenantApp records.

## 1.2 App Types (Critical)

Every app **must** have a type. The type determines how the app behaves in the system, what relationships it can have, and how it appears in the UI. Getting the type wrong will cause incorrect behaviour.

### The Four App Types

Directive::-app-type-matrix(role:directive target:table action:include)

| Type | Purpose | Examples | Key Behaviour |
|------|---------|----------|---------------|
| **`content`** | User-generated content that lives within a tenant | Pages, Posts, Media, MD Docs, Docs | Tenanted data, supports categories/tags/labels via Taxonomy attachments, content policies apply |
| **`interactive`** | Browser-based experiences with scoring/engagement | Games, Tetris, Simon Says | Global definitions (not tenanted), scores are tenanted, supports team leaderboards |
| **`utility`** | Shared services that enhance other apps | Taxonomy, Categories, Tags, Labels | **Cannot function standalone** -- must be attached to content/interactive apps via AppAttachment. Utility apps serve other apps. |
| **`system`** | Core platform features for tenant management | Plans, Products, Subscriptions, Invitations | Backend/admin features, may auto-provision resources (e.g., Plans create Teams) |

### Why App Type Matters

Directive::-type-warning(role:directive target:validation action:keep)

**The app type is not just a label -- it controls real system behaviour:**

1. **Utility apps require attachments**: A utility app (like Categories) does nothing by itself. It must be attached to at least one content or interactive app via `AppAttachment`. Without attachments, the utility app has no content to categorize. The system validates that only utility-type apps can be the `utility_app` side of an attachment, and utility apps **cannot** be the target of an attachment.

2. **Content apps receive utility services**: Only content, interactive, and system apps can be the `target_app` in an AppAttachment. This means you can attach Categories to Pages but you cannot attach Categories to Tags (both are utility).

3. **Interactive apps have special global/tenant split**: The Game model itself is not tenanted (game definitions are global), but Scores are tenanted. This split only makes sense for the `interactive` type.

4. **System apps may auto-provision resources**: Plans (system type) automatically create a Team when a Plan is created. This team provisioning behaviour is specific to system apps.

5. **Navigation and UI rendering**: The admin sidebar groups and displays apps differently based on type. Utility apps appear in their own section with information about which apps they serve.

6. **Policy evaluation**: Content apps use `ContentPolicyBase` which includes author-based ownership checks and team content scoping. Other types use different policy patterns.

**Setting the wrong type** (e.g., marking a content app as `utility`) will cause:
- Missing taxonomy integration (no categories/tags/labels available)
- Incorrect admin UI grouping
- Validation failures on AppAttachments
- Broken navigation

## 1.3 App Hierarchy: Root Apps & Sub-Apps

Directive::-hierarchy-section(role:directive target:app-tree action:take)

Apps support a **two-level hierarchy**: root apps and child apps (sub-apps).

```
Root App (parent_id: nil)
  |-- Sub-App 1 (parent_id: root_app.id)
  |-- Sub-App 2 (parent_id: root_app.id)
```

### Current Hierarchies

```
games (interactive, root)
  |-- tetris (interactive, sub-app)
  |-- simon_says (interactive, sub-app)

taxonomy (utility, root)
  |-- categories (utility, sub-app)
  |-- tags (utility, sub-app)
  |-- labels (utility, sub-app)
```

```mermaid
flowchart TD
  apps[Global App Registry]
  games[games: interactive]
  tetris[tetris: interactive]
  simon[simon_says: interactive]
  taxonomy[taxonomy: utility]
  categories[categories: utility]
  tags[tags: utility]
  labels[labels: utility]
  apps --> games
  games --> tetris
  games --> simon
  apps --> taxonomy
  taxonomy --> categories
  taxonomy --> tags
  taxonomy --> labels
```

### Hierarchy Rules

- Maximum depth is **2 levels** (root + one level of children). No deeper nesting.
- Sub-apps **inherit team access rules** from their parent unless explicitly overridden.
- Sub-apps have their own TenantApp records and can be independently enabled/disabled.
- A sub-app's type should match or be compatible with its parent's type.

#### Composer Fixture Hierarchy Edge Case

Directive::-hierarchy-edge-case(role:directive target:heading-depth action:include)
The real application only supports root apps and one child level, but this fixture intentionally includes deeper Markdown headings so section extraction can prove it does not confuse document structure with application hierarchy.

##### Deep Hierarchy Leaf

This H5 section is a parser fixture, not a supported app nesting model. It should remain inside the `1.3` section when composer operations request the surrounding H2 or H3 section.

## 1.4 App Attachments (Utility-to-Content Linking)

AppAttachments define **which utility apps serve which content apps**. This is how the Taxonomy system (categories, tags, labels) knows which content types it should appear on.

### How It Works

```
AppAttachment record:
  utility_app_id  -->  Categories (utility)
  target_app_id   -->  Posts (content)
  enabled: true
  position: 1
```

This means: "The Categories utility is available for the Posts content app."

### Current Attachment Map

| Utility App | Serves These Apps |
|-------------|-------------------|
| **Categories** | Pages, Posts, MD Docs, Docs, Media |
| **Tags** | Pages, Posts, MD Docs, Docs, Media, Games |
| **Labels** | Pages, Posts, MD Docs, Media |

### Validation Rules

- The `utility_app` **must** have `app_type: 'utility'`
- The `target_app` **must NOT** have `app_type: 'utility'` (you cannot attach a utility to another utility)
- Each utility-target pair is unique (one attachment per combination)

## 1.5 The Four-Layer Access Control Model

Directive::-access-model(role:directive target:permissions action:include)

Access to any app is evaluated through four sequential layers. Each layer can grant, deny, or defer to the next layer.

```
Layer 1: TenantApp (Is this app enabled for the tenant?)
    |
    v
Layer 1.5: Team Restricted Mode (Does this app require explicit team grants?)
    |
    v
Layer 2: Team-Wide TeamAccess (Does the team have a rule for this app?)
    |
    v
Layer 3: User-Specific TeamAccess (Does this specific user have an override?)
    |
    v
Layer 4: Membership Permissions (What does the user's role/permissions allow?)
```

```mermaid
stateDiagram-v2
  [*] --> TenantApp
  TenantApp --> Denied: disabled
  TenantApp --> TeamRestricted: enabled
  TeamRestricted --> Denied: restricted and no team grant
  TeamRestricted --> TeamAccess: open or granted
  TeamAccess --> UserOverride
  UserOverride --> MembershipPermissions
  MembershipPermissions --> Allowed: permission true
  MembershipPermissions --> Denied: permission false
```

Inline math fixture: `$effective_access = tenant_app_enabled * team_access * membership_permission$`.

$$
risk_score = (blocked_rules \times 3) + (paused_rules \times 1) - (explicit_grants \times 2)
$$

### Layer Summary

| Layer | What It Controls | Who Configures | Bypass |
|-------|-----------------|----------------|--------|
| **1: TenantApp** | Is the app available at all for this tenant? | Superuser / Owner | Superusers always bypass |
| **1.5: Team Restricted** | Must teams have explicit access grants? | Superuser / Owner / Admin | Superusers always bypass |
| **2: Team-Wide** | Default access level for everyone on a team | Admin / Team Lead | Team Leads get "Full" automatically |
| **3: User-Specific** | Override for a specific user within a team | Admin / Team Lead | - |
| **4: Membership** | Per-user action-level permissions | Admin | Admins/Owners have broad defaults |

### Role Hierarchy

| Role | Scope | Capabilities |
|------|-------|-------------|
| **Superuser** | Global | Bypasses ALL access checks. Can see and manage everything across all tenants. |
| **Owner** | Tenant | Can manage their tenant, create child tenants, manage all apps. Bypasses Layer 1 checks. |
| **Admin** | Tenant | Can manage users, memberships, team access rules. Bypasses Layer 1 checks. |
| **Member** | Tenant | Standard user. Access determined by Layers 1-4. |
| **Team Lead** | Team | Automatically gets "Full" access to any non-blocked app within their team. |
| **Team Member** | Team | Access determined by team rules (Layers 2-3) or membership permissions (Layer 4). |

---

# Part 2: Admin Guide

## 2.1 Managing Apps (Superuser)

> **Who can do this**: Superusers only

### Viewing All Apps

Directive::-admin-viewing-apps(role:directive target:admin-apps action:include)

Navigate to `/admin/apps` to see all registered apps. The list shows:
- **Display Name** and **Key** (unique identifier used in code)
- **Icon** and **Position** (sort order)
- **App Type** (content, interactive, utility, system)
- **Parent App** (for sub-apps)
- **Status** indicators: Active, Has Admin UI, Enabled by Default

### Creating a New App

Directive::-admin-create-app(role:directive target:app-form action:include)

1. Navigate to `/admin/apps/new`
2. Fill in the fields:

| Field | Description | Required |
|-------|-------------|----------|
| **Name** | Internal name (lowercase, underscored) | Yes |
| **Display Name** | Human-readable name shown in UI | Yes |
| **Parent App** | Select a parent for sub-apps, or "None (Root App)" for root apps | No |
| **Key** | Unique identifier -- see Key Rules below | Yes |
| **Description** | Brief description of the app's purpose | No |
| **App Type** | One of: content, interactive, utility, system -- **choose carefully** | Yes |
| **Icon** | Icon type (`lucide`) and icon name (e.g., `file-text`) | No |
| **Position** | Sort order (lower number = appears first) | No |
| **Has Admin UI** | Show this app in the admin sidebar | No |
| **Enabled by Default** | Auto-enable for newly created tenants | No |
| **Active** | Whether the app is currently usable system-wide | No |

### Key Rules

Directive::-key-rules(role:directive target:app-key action:validate)

- **Root apps**: The key **must** match the controller name used in `infer_app_from_controller`. Valid root keys: `pages`, `posts`, `media`, `md_docs`, `games`, `docs`, `plans`, `products`, `subscriptions`, `invitations`, `taxonomy`.
- **Sub-apps**: The key must be unique and match the feature identifier. For game sub-apps, use the Game model's `key` field (e.g., `tetris`, `simon_says`). For taxonomy sub-apps, use `categories`, `tags`, `labels`.
- When you select a Parent App in the form, the Key field offers suggested keys based on the parent.

### Editing Utility Apps

Directive::-utility-editing(role:directive target:utility-apps action:include)

When editing a **utility-type** app, the form shows a "Serves these apps" section with checkboxes for all root content apps. Check the apps that this utility should serve. This creates/removes AppAttachment records.

### Deactivating vs Deleting

Directive::-deactivation-delete-policy(role:directive target:lifecycle action:warn)

- **Deactivating** (setting `active: false`): The app remains in the registry but becomes unavailable. Existing TenantApp and TeamAccess records are preserved. Reactivating restores everything.
- **Deleting**: Permanently removes the app and cascades to all TenantApp records. Use with caution.

## 2.2 Tenant Apps: Enabling & Configuring Apps

> **Who can do this**: Superusers, Owners

### What Is a TenantApp?

A TenantApp record represents the relationship between a **tenant** (organization) and an **app**. It controls:
1. Whether the app is **enabled** for that tenant
2. **Settings** specific to how that tenant uses the app
3. Whether the app is **team-restricted** (requires explicit team grants)
4. **Content partitioning** via `custom_slug_prefix` (multiple instances of the same app type)
5. **Display label** override via `custom_label` (shown in admin sidebar and breadcrumbs)

### Enabling/Disabling Apps

Navigate to `/admin/tenant_apps` to see all tenant-app relationships. Click **Edit** on any record to toggle the **Enabled** checkbox.

**Important**: Both root apps and sub-apps have their own TenantApp records. Disabling a sub-app (e.g., Tetris) only affects that sub-app -- the parent (Games) and siblings (Simon Says) remain enabled.

### Three Access Modes

Each TenantApp has two key settings that combine to create three modes:

| Enabled | Team Restricted | Mode | Behaviour |
|---------|-----------------|------|-----------|
| **false** | (any) | **Off** | App completely unavailable. Nobody can access it. |
| **true** | **false** (default) | **Open** | App available to all tenant members. Teams can still block access via rules. |
| **true** | **true** | **Team Restricted** | App requires an explicit TeamAccess grant. Users without a team-level rule are denied. |

**Open mode** (default): Everyone can access the app unless a team explicitly blocks it.

**Team Restricted mode**: The app is opt-in at the team level. Only teams with an explicit TeamAccess rule (any level except Blocked) can access it.

### TenantApp Settings

Each TenantApp can be customized with settings stored as JSON:

| Setting | Type | Description |
|---------|------|-------------|
| `custom_label` | String | Override the app's display name for this tenant |
| `icon_override` | String | Use a different icon for this tenant |
| `position_override` | Integer | Custom sort position in the sidebar |
| `max_items` | Integer | Limit total number of items |
| `custom_slug_prefix` | String | URL prefix override (e.g., `/blog` instead of `/posts`) |
| `allow_comments` | Boolean | Enable comment threads on content |
| `require_moderation` | Boolean | Comments require admin approval |
| `enable_notifications` | Boolean | Send notifications for content events |
| `team_scopable` | Boolean | Enable team-scoped content filtering |
| `require_login` | Boolean | Force login for public-facing pages |
| `team_restricted` | Boolean | Require explicit team grants (see above) |

### App-Specific Settings

Some apps define additional settings. When editing a TenantApp, if the app has a custom settings partial, it will appear below the common settings.

**Plans app settings:**
- `page_layout`: "cards", "list", or "comparison"
- `page_columns`: "auto", "1", "2", "3", or "4"
- `page_title`: Custom heading (default: "Plans & Pricing")
- `page_subtitle`: Subtitle text
- `show_comparison`: Show feature comparison table
- `show_prices`: Display pricing information
- `cta_label`: Call-to-action button text (default: "Get Started")
- `cta_url`: CTA destination URL

**Taxonomy app settings:**
- `default_view`: "cards" or "table"
- `default_kind`: "all", "category", "tag", or "label"
- `enable_categories`: Show categories section
- `enable_tags`: Show tags section
- `enable_labels`: Show labels section
- `max_depth`: Maximum nesting depth for categories (1-4, default: 4)
- `allow_custom`: Allow users to create custom taxonomy items beyond system presets

### Content Partitioning (Custom Slug Prefixes)

A tenant can create **multiple TenantApp records** for the same app (e.g., two TenantApps both linked to the `pages` App), each with a different `custom_slug_prefix` and `custom_label`. This enables content partitioning -- splitting a single content type into multiple "sub-sites" or named collections.

**Example**: A tenant wants two separate page collections:
- Default pages at `/about`, `/contact` (no prefix)
- "Pages 1" at `/pages1/intro`, `/pages1/faq` (prefixed)

**How it works:**

1. **TenantApp A** for `pages`: no `custom_slug_prefix` → content served at default routes (`/slug`)
2. **TenantApp B** for `pages`: `custom_slug_prefix: "pages1"`, `custom_label: "Pages 1"` → content served at `/pages1/slug`

**Database**: Each Page/Post has a `tenant_app_id` column (via `TenantAppScopable` concern). Content assigned to a prefixed TenantApp is served at `/:prefix/:slug`.

**Admin sidebar**: Uses `accessible_tenant_apps` (not `accessible_apps`), so both "Pages" and "Pages 1" appear as separate sidebar entries with their `display_label`. Clicking a sidebar entry sets `session[:admin_tenant_app_id]`, and `authorized_scope` filters content to that TenantApp's records.

**Frontend routing**: A `ContentPrefixConstraint` route constraint matches `/:prefix` and `/:prefix/:slug` when the prefix is a valid `custom_slug_prefix` for the current tenant. These routes are placed **before** the catch-all page route. The `ContentController` resolves the TenantApp from the prefix and serves content accordingly.

**Canonical redirects**: If a Page/Post belongs to a prefixed TenantApp but is accessed via the default route (e.g., `/slug`), the frontend controller issues a 301 redirect to `/:prefix/:slug`.

**Default route filtering**: The `for_default_routes` scope on Page/Post excludes content assigned to prefixed TenantApps, so the default `/pages` and `/posts` routes only show non-prefixed content.

**Reserved prefixes** (`TenantApp::RESERVED_PREFIXES`): `admin`, `rails`, `pages`, `posts`, `games`, `docs`, `lookbook`, `auth`, `invitations`, `mddocs`, `plans`, `dashboard`, `up` -- these cannot be used as custom slug prefixes.

**Validation**: Custom slug prefixes must be lowercase alphanumeric with hyphens only, not a reserved prefix, and unique within the tenant.

**Key files:**

| File | Purpose |
|------|---------|
| `app/models/tenant_app.rb` | `display_label`, `normalized_slug_prefix`, `find_by_slug_prefix`, `slug_prefixes_for`, `RESERVED_PREFIXES`, validation |
| `app/models/concerns/tenant_app_scopable.rb` | `belongs_to :tenant_app`, `for_default_routes` scope, `public_url_path` |
| `app/controllers/content_controller.rb` | Frontend controller for prefixed routes |
| `app/constraints/content_prefix_constraint.rb` | Route constraint matching valid prefixes |
| `app/controllers/admin/base_controller.rb` | `accessible_tenant_apps`, `current_tenant_app`, `set_current_tenant_app` |
| `app/controllers/concerns/authorized.rb` | `tenant_app_id` filtering in `authorized_scope` |
| `app/views/layouts/admin.html.erb` | Sidebar iterates `accessible_tenant_apps` with `display_label` |

## 2.3 Team Access Rules

> **Who can do this**: Admins, Team Leads

Team Access Rules provide granular control over what apps a team can use and at what permission level.

### Accessing Team Settings

- **Admin path**: `/admin/teams/:slug` (scroll to "App Access Rules")
- **Frontend path**: `/teams/:slug/settings` (for team leads)

### Adding an Access Rule

1. In the "Add App Access Rule" section, select:
   - **App**: Choose from the dropdown (shows parent and sub-apps hierarchically, e.g., "Games > Tetris")
   - **Permission Level**: Blocked, Viewer, Participant, Contributor, Editor, Full, or Default (fallback)
   - **Scope**: Team-wide (all members) or a specific user
2. Click "Add Rule"

### Rule Precedence

Rules are evaluated most-specific-first:

1. **User-specific override** (Layer 3) -- A rule targeting a specific user for a specific app
2. **Team-wide default** (Layer 2) -- A rule targeting the entire team for an app
3. **Parent app inheritance** -- If no rule exists for a sub-app, the system checks the parent app
4. **Membership permissions fallback** (Layer 4) -- If no team rules exist at all

### Sub-App Inheritance

When a team has no explicit access rule for a sub-app, the sub-app inherits the rule from its parent app:

- Setting **Games = Blocked** blocks Tetris and Simon Says
- Setting **Games = Participant** gives Participant access to both games
- Setting **Tetris = Blocked** blocks only Tetris; Simon Says still inherits from Games
- Setting **Tetris = Full** (user: Alice) gives Alice Full access to Tetris, regardless of the team-wide Games rule

### Active vs Paused Rules

Each team access rule has an independent **Active/Paused** toggle:

- **Active** (green): The rule is in effect
- **Paused** (yellow): The rule is temporarily suspended -- the system acts as if the rule doesn't exist and falls through to the next layer

This is useful for temporarily lifting a restriction without deleting the rule.

## 2.4 Permission Levels

| Level | Actions Allowed | Typical Use Case |
|-------|-----------------|------------------|
| **Blocked** | None | Completely block an app for this team/user |
| **Viewer** | view | Read-only access to content |
| **Participant** | view, participate | Can view and interact (play games, submit scores) |
| **Contributor** | view, create | Can view existing content and create new content |
| **Editor** | view, create, update | Can view, create, and edit content |
| **Full** | view, create, update, destroy, publish, moderate, admin | Complete access to everything |
| **Default (fallback)** | (uses membership permissions) | No team restriction; defers to individual permissions |

### Special Behaviours

- **Team Leads** automatically get **Full** access to any non-blocked app. This cannot be overridden by a lower permission level -- only "Blocked" stops a team lead.
- **Superusers** bypass all access checks entirely.
- **Admins and Owners** bypass TenantApp checks (Layer 1) but respect team-level checks.

### "Blocked" vs Paused vs No Rule

| State | Meaning |
|-------|---------|
| **Blocked** | Explicitly denies access. The app is inaccessible. |
| **Paused** | Rule temporarily suspended. Equivalent to "no rule". |
| **No rule** | Falls through to parent inheritance, then membership permissions. |

## 2.5 Membership Permissions (Per-User)

> **Who can configure**: Admins

When no team access rules apply (or they resolve to "fallback"), the system uses the user's **Membership permissions** -- a per-user, per-app, per-action permission structure.

### Permission Structure

Permissions are stored as JSON on the Membership record:

```json
{
  "posts": { "view": true, "create": true, "update": true, "publish": true },
  "pages": { "view": true, "create": true },
  "media": { "view": true }
}
```

Each key is an app key, and each value is an object of action permissions.

### Member Types (Presets)

Tenants can define named permission presets called "member types":

| Member Type | Permissions |
|-------------|-------------|
| **Viewer** | Folders: view |
| **Editor** | Posts/Pages: view, create, update, publish. Folders: view, create, update |
| **Moderator** | Posts/Pages: view, moderate, admin. Folders: view, create, update |
| **Content Manager** | All actions across all content apps |

Tenants can customize these presets via their tenant settings (`Tenant.settings["member_types"]`).

### Applying a Preset

When creating or editing a membership, select a member type to apply its permission preset. Individual permissions can then be adjusted as needed.

## 2.6 Common Scenarios

### Scenario 1: School with Classroom Teams (Team Restricted)

Directive::-scenario-school-restricted(role:directive target:team-restricted action:take)

A school (tenant) wants games to be opt-in per classroom -- no classroom can access games unless explicitly granted.

1. Enable the Games app for the school tenant
2. Check **Team Restricted** on the Games TenantApp
3. For Classroom A: Add rule `Games = Participant` (all games accessible)
4. For Classroom B: Add rule `Games = Participant` + `Tetris = Blocked` (only Simon Says)
5. Classroom C has no rule: **games are denied** (because team_restricted is on)

### Scenario 2: School with Classroom Teams (Open Mode)

Directive::-scenario-school-open(role:directive target:open-mode action:take)

Same school, but games should be open by default with specific blocks.

1. Enable the Games app (team_restricted OFF -- default)
2. All classrooms can access all games by default
3. For Classroom C: Add rule `Games = Blocked`
4. For Classroom B: Add rule `Tetris = Blocked` (only Tetris blocked)

### Scenario 3: Content Teams with Different Roles

Directive::-scenario-content-teams(role:directive target:team-roles action:include)

An organization has Editorial and Marketing teams:

1. Enable Pages, Posts, Media apps for the tenant
2. Editorial team: `Posts = Editor`, `Pages = Editor`, `Media = Contributor`
3. Marketing team: `Posts = Viewer`, `Pages = Contributor`, `Media = Full`

### Scenario 4: Restricting a Specific User

Directive::-scenario-specific-user(role:directive target:user-override action:replace)

Alice should not have access to the Media Library while other team members retain access:

1. In the team settings, add rule: App = Media, Permission Level = Blocked, Scope = Alice
2. All other team members keep their team-wide Media access

### Scenario 5: Enabling Taxonomy for Specific Content Types

Directive::-scenario-taxonomy-targets(role:directive target:taxonomy-attachments action:include)

A tenant wants categories for Posts and Pages but not for Media:

1. Ensure Taxonomy app is enabled for the tenant
2. In `/admin/apps`, edit the Categories app
3. In "Serves these apps", check Posts and Pages, uncheck Media
4. The category picker will only appear on Post and Page forms

---

# Part 3: App Deep Dives

## 3.1 Content Apps (Pages, Posts, Media)

Content apps are the core user-generated content modules. They share common patterns:

### Common Features

- **Tenanted**: All content is scoped to the owning tenant
- **Team-scopable**: Content can optionally be associated with a team
- **Categorizable**: Can have categories, tags, and labels (via Taxonomy attachments)
- **Folderable**: Can be organized into folders
- **Author tracking**: Each item has an author (the creating user)
- **Status management**: Draft, published, archived states (via `Publishable` concern)
- **Slug generation**: URL-friendly identifiers via FriendlyId
- **SEO metadata**: Meta title, description, keywords, canonical URL, Open Graph fields
- **Custom code**: Per-record custom CSS and JavaScript injection
- **Advanced options**: Template selection, featured flag, noindex/nofollow directives
- **Block-based composition**: Content is composed of reusable blocks via the Block System (see below)

### Block System & Context-Driven Blocks (COMPLETE)

Content apps (Pages, Posts, Forms, Menus) use a shared block-based composition system. Each blockable model has three regions (`content_above`, `content`, `content_below`) storing blocks as JSON.

**Context-Driven Blocks** — implemented 2026-02-23 — replaces the old per-block `ALLOWED_CONTEXTS` constants with a centralized `ContextRegistry`. This determines which blocks are available in each app + region combination.

| Component | File | Purpose |
|-----------|------|---------|
| **ContextRegistry** | `lib/blocks/context_registry.rb` | Central registry: `register`, `find`, `all`, `apps`, `regions_for`, `reset!`, `load_all!` |
| **Context definitions** | `lib/blocks/contexts/*.rb` (7 files) | Per-app block availability: pages, posts, forms, menu_footer, menu_header, menu_sidebar_left, menu_sidebar_right |
| **BlockRegistry** | `lib/blocks/block_registry.rb` | `for_context(app_key, region)` resolves blocks via ContextRegistry |
| **Block categories** | `lib/blocks/base_block.rb` | `block_category` derived from module namespace (e.g., `Blocks::Content::HeroBlock` -> `:content`) |

**Block Picker UX**: The "Add Block" button opens a fixed-size searchable panel (centered above the button) with auto-focus, escape-to-close, and click-outside dismissal. Only one picker can be open at a time across all regions.

**Inspector Auto-Sync**: Expanding a block accordion automatically opens the RHS inspector sidebar and switches to the "Block" tab. Collapsing switches back to the app-specific tab (e.g., "Form", "Page").

**Detailed docs**: `_my_docs/apps/blocks/context_driven_blocks_plan.md`, `_my_docs/apps/blocks/context_driven_blocks_implementation.md`

### Publishable Concern (Shared by Pages & Posts)

Pages and Posts include the `Publishable` concern (`app/models/concerns/publishable.rb`) which provides:

**Status enum**: `draft` (0), `published` (1), `archived` (2) — default: `draft`

**Visibility enum**: `tenant_only` (0), `parent_visible` (1), `public_visible` (2) — default: `tenant_only`

**Lifecycle methods**:
| Method | Behaviour |
|--------|-----------|
| `publish!` | Sets status to `published` and `published_at` to current time |
| `unpublish!` | Reverts status to `draft` |
| `archive!` | Sets status to `archived` |

**Scopes**: `published`, `drafts`, `archived`, `publicly_visible`

**Authorization**: All three lifecycle actions (publish, unpublish, archive) are gated by the `publish?` policy method in `ContentPolicyBase`. The `"publish"` membership permission key controls access to all three status transitions.

### Admin Interface (Pages & Posts)

Both Pages and Posts share the same polished admin interface pattern (matching MD Docs):

**Admin index features** (`/admin/pages`, `/admin/posts`):

| Feature | Description |
|---------|-------------|
| **View toggle** | Switch between card grid and sortable table views (default: cards) |
| **Search** | Debounced search on title and slug (`auto-submit` Stimulus controller) |
| **Status filter** | Dropdown: Draft, Published, Archived |
| **Visibility filter** | Dropdown: Tenant Only, Parent Visible, Public Visible |
| **Tenant filter** | Dropdown with tenant icons (for multi-tenant admin views) |
| **Sorting** | Clickable column headers (table view): Title, Tenant, Author, Status, Visibility, Published At, Updated At, Created At |
| **Pagination** | Configurable per-page (5, 10, 20, 50, 100); default 20. Uses `PaginationComponent` |
| **Quick actions** | Publish, Unpublish (revert to draft), Archive buttons per record |
| **Empty state** | Contextual message with clear-filters or create-new buttons |

**Quick publish/unpublish/archive actions**: Available directly from the index view (both card and table layouts). Each action is a POST request to a member route, authorized by the `publish?` policy. Actions redirect back to the originating page with a flash notice.

**Routes** (within `namespace :admin`):
```
resources :pages do
  member { post :publish; post :unpublish; post :archive }
  collection { get :check_slug }
end
resources :posts do
  member { post :publish; post :unpublish; post :archive }
  collection { get :check_slug }
end
```

**Controller pattern**: Custom member actions (publish, unpublish, archive) manually load the record via `Model.unscoped.friendly.find(params[:id])` because the `Authorized` concern's `RESOURCE_ACTIONS` only auto-loads for show/edit/update/destroy.

**Show page**: Displays full record details including content preview (rendered with tenant theme), SEO metadata, Open Graph data, and advanced settings. "Back to [label]" button uses the `current_tenant_app` display label dynamically.

### Pages

- **Type**: Content
- **Key**: `pages`
- **Default enabled**: Yes
- **Use case**: Static pages (About, Contact, FAQ, etc.)
- **Supports**: Rich text (Trix editor), MD Doc content source, categorization
- **Admin path**: `/admin/pages`
- **Policy**: `PagePolicy` (inherits `ContentPolicyBase`)

### Posts (Blog)

- **Type**: Content
- **Key**: `posts`
- **Default enabled**: Yes
- **Use case**: Blog posts, articles, news items
- **Supports**: Rich text (Trix editor), MD Doc content source, categorization, published_at scheduling
- **Admin path**: `/admin/posts`
- **Policy**: `PostPolicy` (inherits `ContentPolicyBase`)

### Media Library

- **Type**: Content
- **Key**: `media`
- **Default enabled**: Yes
- **Use case**: Image and file management
- **Supports**: Active Storage attachments, image variants (thumb 150x150, medium 800x600, large 1600x1200), categorization
- **Special**: Media assets can be referenced from MD Docs via `./assets/filename` syntax

## 3.2 MD Docs (Markdown Documents)

MD Docs is a powerful markdown document system with Liquid templating, Nokogiri-based content filtering, and a four-stage rendering pipeline.

### Overview

Directive::-md-doc-overview(role:directive target:md-docs action:include)
Icon::-file-text(role:icon)

- **Type**: Content
- **Key**: `md_docs`
- **Default enabled**: No (must be explicitly enabled per tenant)
- **Admin path**: `/admin/md_docs`

### Key Capabilities

Directive::-md-doc-capabilities(role:directive target:capabilities action:take)

- **Markdown authoring** with EasyMDE WYSIWYG editor
- **Liquid variable templating** (dynamic content insertion)
- **YAML frontmatter** for metadata
- **CSS-based content filtering** (extract specific elements from a document)
- **Multi-filter chaining** (jQuery-style filter operations)
- **Cross-tenant sharing** (share documents with other tenants)
- **Team scoping** (restrict documents to specific teams)
- **Content source integration** (use MD Docs as content for Pages, Posts, Plans, Products)

### Document Fields

Directive::-md-doc-fields(role:directive target:field-table action:include)

| Field | Description |
|-------|-------------|
| **Title** | Document title (required) |
| **Content** | Markdown content body (required) |
| **Slug** | URL-friendly identifier (auto-generated from title) |
| **Status** | Draft, Published, or Archived |
| **Visibility** | Owner Only, Tenant Members, or Shared |
| **Filter** | CSS selector or filter expression for content extraction |
| **Filter Mode** | How to apply the filter: single or multi |
| **Mode** | Output mode: all, first:N, last:N, range:N..M, etc. |
| **Variables** | JSON object of document-specific variable overrides |
| **Paragraph Newlines** | Treat each line as a paragraph (useful for poetry/lyrics) |

### The Four-Stage Rendering Pipeline

Directive::-md-doc-rendering-pipeline(role:directive target:pipeline action:include)

MD Docs content passes through four rendering stages:

| Stage | Liquid | Filter | Description |
|-------|--------|--------|-------------|
| **1. Raw** | No | No | Source markdown with `{{ variables }}` visible |
| **2. Liquid** | Yes | No | Variables resolved, filter not applied |
| **3. Filter-Only** | No | Yes | Filter applied, variables still visible |
| **4. Final** | Yes | Yes | Complete rendering: variables resolved AND filter applied |

The admin preview shows all four stages with tabs for Markdown, HTML, and AST views.

```mermaid
flowchart LR
  raw[Raw Markdown]
  liquid[Liquid Resolution]
  markdown[Markdown to HTML]
  filter[Nokogiri Filter]
  inline[Inline Element Processing]
  final[Final Output]
  raw --> liquid
  liquid --> markdown
  markdown --> filter
  filter --> inline
  inline --> final
```

![Markdown editor preview](https://images.unsplash.com/photo-1515879218367-8466d910aaa4?auto=format&fit=crop&w=1400&q=80 "Markdown and code preview")

### Liquid Variables

Directive::-liquid-variables(role:directive target:variables action:include)

MD Docs support Liquid templating for dynamic content. Variables are resolved from four sources (lowest to highest priority):

1. **System variables**: `system.currentDate`, `system.currentTime`, etc.
2. **Database variables**: `user.name`, `tenant.name`, `team.name`, `membership.role`
3. **Document variables**: JSON `variables` field on the MD Doc record
4. **Frontmatter**: YAML frontmatter at the top of the document (highest priority)

**Example markdown with variables:**
```markdown
---
product_name: "Widget Pro"
version: "2.0"
---

# {{ product_name }} v{{ version }}

Welcome, {{ user.name }}! You're viewing this from {{ tenant.name }}.

Last updated: {{ system.currentDate }}
```

### Content Filtering

Directive::-content-filtering(role:directive target:filters action:include)

The filter system lets you extract specific elements from a document using CSS-like selectors and boolean logic.

#### Basic Filter Syntax

Directive::-basic-filter-syntax(role:directive target:filter-table action:include)

| Filter | Selects |
|--------|---------|
| `h2` | All h2 headings |
| `p` | All paragraphs |
| `h2 OR h3` | All h2 and h3 headings |
| `p AND has_links` | Paragraphs that contain links |
| `NOT blockquote` | Everything except blockquotes |
| `ul OR ol` | All lists (ordered and unordered) |
| `code_block` | All code blocks |
| `mermaid` | Mermaid diagram blocks |

#### Content-Aware Filters

| Filter | Description |
|--------|-------------|
| `contains:"API"` | Elements containing the text "API" |
| `min_length:100` | Elements with 100+ characters |
| `max_length:50` | Elements with 50 or fewer characters |
| `starts_with:"Note"` | Elements starting with "Note" |
| `has_links` | Elements containing `<a>` tags |
| `has_images` | Elements containing `<img>` tags |
| `has_code` | Elements containing code blocks |
| `empty` | Empty elements |

#### Hierarchical Filters

| Filter | Description |
|--------|-------------|
| `h2 WITHIN first:3` | h2s within the first 3 sections |
| `p UNDER h2` | Paragraphs directly following h2 headings |
| `h2 INCLUDING (first:p)` | h2s plus the first paragraph after each |

#### Mode Syntax (Applied to Filtered Elements)

| Mode | Description |
|------|-------------|
| `all` | Return all matches (default) |
| `first:3` | First 3 elements |
| `last:2` | Last 2 elements |
| `position:2` or `[2]` | Specific position (supports negative: `[-1]` = last) |
| `range:2..5` | Elements 2 through 5 (supports negative: `range:2..-2`) |
| `every:3` | Every 3rd element |
| `odd` / `even` | Odd or even positions |
| `skip:2` | Skip first 2 |
| `random:3` | 3 random elements |

#### Multi-Filter Mode (jQuery-Style Chaining)

For complex filtering, use multi-filter mode with sequential operations:

```
Start: h2 (all)
  .add: p (all)
  .filter: has_links (all)
  .find: a (first:1)
```

This means: "Start with all h2s, add all paragraphs, keep only those with links, then find the first link in each."

Available operations: `start`, `.add`, `.filter`, `.find`, `.not`, `.children`, `.parent`, `.siblings`, `.append`

### Filter Library

The filter library provides quick access to reusable filters:

- **Recent**: Last 5 filters used on the current document
- **Quick Filters**: System presets available to all tenant members
- **My Filters**: User's personal saved filters
- **Team Filters**: Filters shared with the user's teams

Filters can be saved, categorized, shared, and imported/exported as JSON.

### Sharing & Visibility

| Visibility | Who Can See |
|------------|-------------|
| **Owner Only** | Only the document author |
| **Tenant Members** | All members of the owning tenant |
| **Shared** | Specific tenants and teams via explicit share grants |

Documents can be shared:
- With other **tenants** (the entire tenant can view)
- With specific **teams** (only team members can view)

### MD Doc as Content Source

Other models can reference an MD Doc as their content source:

- **Pages**: Use an MD Doc as page content with optional filter/mode overrides
- **Posts**: Use an MD Doc as post content
- **Plans**: Show an MD Doc as plan description/details
- **Products**: Show an MD Doc as product description

This enables a "write once, display many ways" pattern -- one MD Doc can power multiple pages with different filter configurations.

**Authorization modes for content sources:**
- `route_only` (default): The consumer's own auth is sufficient
- `standard`: Both the consumer's auth AND the MdDocPolicy must pass

### Cross-Tenant Features

- **Cross-tenant sharing**: Share documents with other tenants
- **Cross-tenant media**: MD Docs can reference media assets from different tenants using `./assets/filename` syntax. The system resolves assets by searching: owning tenant, viewing tenant, then globally shared media.

## 3.3 Games (Interactive)

The Games system provides browser-based interactive experiences with scoring and team-based leaderboards.

### Overview

- **Type**: Interactive (root), Interactive (sub-apps)
- **Root key**: `games`
- **Default enabled**: No (must be explicitly enabled per tenant)
- **Admin path**: `/admin/games`
- **Public path**: `/games`

### Architecture: Global Games, Tenanted Scores

**Game records are global** -- the same Tetris and Simon Says definitions exist across all tenants. This means:
- Adding a new game makes it available to all tenants (once enabled)
- Game configuration (name, description, icon) is system-wide
- Superusers manage game records; tenant admins cannot edit game definitions

**Score records are tenanted** -- each tenant has its own leaderboards. This means:
- Tenant A's leaderboard is separate from Tenant B's
- Scores are tied to a user, tenant, and optionally a team
- Team-based leaderboards show scores within a specific team

### Available Games

| Game | Key | Description |
|------|-----|-------------|
| **Tetris** | `tetris` | Classic falling blocks puzzle. Full Tetris Guideline implementation with SRS rotation, wall kicks, hold piece, T-spins, combos, and progressive difficulty. |
| **Simon Says** | `simon_says` | Memory sequence game with colored pads and sounds. Sequence grows each round. |

### Leaderboards

Each game displays three leaderboard views:

1. **Team Leaderboard** ("My Team"): Top 10 scores within the user's currently selected team
2. **Tenant Leaderboard** ("Overall"): Top 10 scores across the entire tenant, showing team names
3. **Personal Scores** ("My Scores"): The user's own top 10 scores

Leaderboards update dynamically via Turbo Frames.

### Scoring

When a user finishes a game:
1. The score is submitted via AJAX to `/games/:game_key/scores`
2. The system records: score value, level reached, game-specific metadata, user, tenant, and team
3. The response includes: rank (overall), team rank, and whether it's a personal best
4. Leaderboard automatically refreshes

**Tetris scoring** follows the official Tetris Guideline:
- Single: 100 pts, Double: 300 pts, Triple: 500 pts, Tetris: 800 pts
- T-Spin bonuses: Mini (100/200/400), Full (400/800/1200/1600)
- Back-to-Back bonus for consecutive difficult clears
- Combo system for consecutive line clears
- Level multiplier increases with difficulty

### Access Control

Games use the full four-layer access model:

1. **Layer 1**: Games app must be enabled via TenantApp
2. **Layer 1.5**: If team_restricted, requires explicit TeamAccess grant
3. **Layers 2-3**: Team-wide and user-specific rules apply, with sub-app inheritance (a rule on "Games" applies to Tetris and Simon Says unless overridden)
4. **Layer 4**: Membership permissions fallback

**Public access**: The games index (`/games`) and individual game pages are publicly viewable (unauthenticated users can see games). However, **saving scores requires authentication**.

### Admin Management

Navigate to `/admin/games` to:
- View all games with score counts
- Enable/disable individual games (set `active` flag)
- Reorder games (change `position`)
- Change game icons
- View top 50 scores per game with user and tenant details

### Adding New Games

To add a new game to the system:
1. Create a Game seed record in `db/seeds/games.rb`
2. Create an App seed record in `db/seeds/apps.rb` with `parent_key: 'games'` and `app_type: 'interactive'`
3. Create the game view partial at `app/views/games/_my_game.html.erb`
4. Create the Stimulus controller at `app/javascript/controllers/my_game_controller.js`
5. Run seeds: `bin/rails db:seed`

## 3.4 Taxonomy (Categories, Tags, Labels)

The Taxonomy system provides a unified categorization framework that serves multiple content apps.

### Overview

- **Type**: Utility (root and sub-apps)
- **Root key**: `taxonomy`
- **Sub-apps**: `categories`, `tags`, `labels`
- **Default enabled**: Yes
- **Admin path**: `/admin/categories` (manages all three kinds)

### The Three Kinds

| Kind | Hierarchy | Colour | Typical Use |
|------|-----------|--------|-------------|
| **Categories** | Hierarchical (up to 4 levels deep) | No | Broad content classification: "Blog", "Docs", "Navigation", "E-Commerce" |
| **Tags** | Flat (no hierarchy) | No | Descriptive keywords: "Featured", "Tutorial", "API", "Reference" |
| **Labels** | Flat (no hierarchy) | Yes (hex colour) | Status indicators: "Urgent" (red), "Review" (yellow), "Approved" (green), "Deprecated" (grey) |

### How Taxonomy Serves Content Apps

Taxonomy is a **utility app** -- it cannot function on its own. It must be attached to content apps via AppAttachments:

```
Taxonomy (root utility app)
  |-- Categories (sub-app) --serves--> Pages, Posts, MD Docs, Docs, Media
  |-- Tags (sub-app)       --serves--> Pages, Posts, MD Docs, Docs, Media, Games
  |-- Labels (sub-app)     --serves--> Pages, Posts, MD Docs, Media
```

When editing a Post, the form shows category, tag, and label pickers **only** for the taxonomy sub-apps that are attached to the Posts app.

### App Scoping

Each category/tag/label can be restricted to specific apps via the **App Scopes** field:

- A category with `app_scopes: ["posts", "md_docs"]` only appears when editing Posts and MD Docs
- A tag with no app_scopes (empty/null) is **universal** -- it appears for all content apps

This enables fine-grained control: "Blog" category only on Posts, "Code" category only on MD Docs, while "Featured" tag appears everywhere.

### Category Hierarchy

Categories support up to 4 levels of nesting (configurable per tenant via TenantApp `max_depth` setting):

```
E-Commerce (root category)
  |-- Physical Products
  |    |-- Electronics
  |    |-- Apparel
  |-- Digital Products
       |-- Software
       |-- E-Books
```

Tags and labels are always flat (no hierarchy allowed).

### System Presets

The system ships with 17 preset taxonomy items that are seeded for every tenant:

**Categories (7):**
| Name | App Scopes | Icon |
|------|-----------|------|
| Blog | posts, md_docs | newspaper |
| Docs | md_docs, docs | book-open |
| Navigation | pages, md_docs | navigation |
| E-Commerce | products, plans | shopping-cart |
| Code | md_docs | code |
| Media | media, md_docs | image |
| Custom | (universal) | folder |

**Tags (6):**
| Name | App Scopes | Icon |
|------|-----------|------|
| Featured | (universal) | star |
| Draft | (universal) | pencil |
| Archive | (universal) | archive |
| Tutorial | md_docs, posts | graduation-cap |
| Reference | md_docs, docs | bookmark |
| API | md_docs | plug |

**Labels (4):**
| Name | Colour | Hex Code |
|------|--------|----------|
| Urgent | Red | #ef4444 |
| Review | Yellow | #eab308 |
| Approved | Green | #22c55e |
| Deprecated | Grey | #6b7280 |

System presets are marked as `system_preset: true` and **cannot be deleted**. Tenants can create additional custom taxonomy items if `allow_custom` is enabled in their TenantApp settings.

### Managing Taxonomy Items

Navigate to `/admin/categories` to manage all taxonomy items. The interface provides:

- **Search**: Filter by name, slug, or description
- **Kind filter**: Show all, or filter to categories/tags/labels only
- **App scope filter**: Show only items for a specific app
- **Type filter**: System presets vs custom items
- **View toggle**: Card grid or table layout

**Creating a new item:**
1. Click "New" dropdown and select Category, Tag, or Label
2. Fill in: Name (required), Description, Icon, Colour (labels only)
3. Set App Scopes (which content apps can use this item)
4. For categories: optionally select a Parent Category for hierarchy
5. Save

**Editing:**
- Navigate to the item's show page, click Edit
- System presets can be edited but not deleted

### Using Taxonomy in Content Forms

When creating or editing content (Posts, Pages, MD Docs, etc.), the form includes:

- **Category picker**: Dropdown (single-select) or checkbox tree (multi-select) showing hierarchical categories with indentation
- **Tag picker**: Multi-select badge checkboxes with icons
- **Label picker**: Multi-select coloured badge checkboxes

Only taxonomy items scoped to the current app appear in the pickers.

### Tenant Configuration

Per-tenant Taxonomy settings (via TenantApp):

| Setting | Options | Default | Description |
|---------|---------|---------|-------------|
| `default_view` | cards, table | cards | Default admin listing view |
| `default_kind` | all, category, tag, label | all | Default filter tab |
| `enable_categories` | boolean | true | Show categories section |
| `enable_tags` | boolean | true | Show tags section |
| `enable_labels` | boolean | true | Show labels section |
| `max_depth` | 1-4 | 4 | Maximum category nesting depth |
| `allow_custom` | boolean | true | Allow creating custom items beyond system presets |

## 3.5 Plans & Products (System)

Plans and Products provide subscription tier management and public pricing pages.

### Overview

- **Type**: System
- **Keys**: `plans`, `products`
- **Default enabled**: No (must be explicitly enabled)
- **Admin path**: `/admin/plans`, `/admin/products`
- **Public path**: `/plans` (public pricing page)

### Products

Products group related plans under a product line:

| Field | Description |
|-------|-------------|
| **Key** | Unique identifier within tenant |
| **Name** | Display name |
| **Product Type** | subscription, service, digital, physical |
| **Description** | Product details |
| **Icon** | Visual identifier |
| **Selling Points** | JSON array of feature bullet points |
| **MD Doc** | Optional markdown content source |

### Plans

Plans represent subscription tiers within a product:

| Field | Description |
|-------|-------------|
| **Key** | Unique identifier within tenant |
| **Name** | Display name (e.g., "Starter", "Pro", "Enterprise") |
| **Product** | Optional parent product grouping |
| **Price** | Price in cents (0 = free) |
| **Billing Period** | monthly, yearly, one_time, lifetime |
| **Limits** | JSON limits: max_teams, max_pages, max_posts, max_md_docs, max_media_mb, max_child_tenants |
| **Features** | JSON features: allowed apps, products, boolean flags |
| **MD Doc** | Optional markdown content source for plan details |
| **Active** | Whether the plan is publicly visible |

### Auto-Provisioned Plan Teams

When a Plan is created, the system automatically provisions a **Team** with `team_type: "plan"` and `plan_managed: true`. This team is used to scope content delivery to plan subscribers. The team is automatically destroyed when the plan is deleted.

### MD Doc Content Integration

Both Plans and Products can reference an MD Doc as their content source:

1. Select an MD Doc from the dropdown
2. Optionally set a filter and mode to extract specific content
3. Choose an auth mode:
   - `route_only` (default): Consumer's own auth is sufficient
   - `standard`: Both consumer auth AND MdDocPolicy must pass
4. The plan/product show page renders the filtered MD Doc content

This enables rich, dynamic plan descriptions written in Markdown.

### Public Pricing Page

The `/plans` page displays plans grouped by product with tenant-customizable layout:

- **Layout options**: Cards (grid), List, or Comparison table
- **Column options**: Auto, 1, 2, 3, or 4 columns
- **Custom titles and subtitles**
- **Show/hide pricing and comparison tables**
- **Custom CTA button text and URL**

These options are configured via TenantApp settings for the Plans app.

---

# Part 4: Developer Guide

## 4.1 Registering a New App

### Step 1: Add to Seeds

**File**: `db/seeds/apps.rb`

Add an entry to the `APPS` array:

```ruby
{
  key: 'my_feature',           # Must match controller name
  name: 'my_feature',
  display_name: 'My Feature',
  description: 'Description of the feature',
  icon_type: 'lucide',
  icon_name: 'sparkles',       # Any valid Lucide icon name
  position: 12,                # Sort order in sidebar
  has_admin_ui: true,           # Show in admin sidebar?
  enabled_by_default: false,    # Auto-enable for new tenants?
  active: true,
  app_type: 'content'           # CRITICAL: choose the correct type
}
```

### Step 2: Enable for Tenants

**File**: `db/seeds/tenant_apps.rb`

Add the app to tenant enablement:

```ruby
my_feature_app = App.find_by(key: 'my_feature')
all_apps << my_feature_app if my_feature_app
```

### Step 3: Register in Controller Mapping

**File**: `app/controllers/application_controller.rb`

Add to `infer_app_from_controller`:

```ruby
def infer_app_from_controller
  {
    # ... existing mappings ...
    'my_features' => 'my_feature'  # controller_name => app_key
  }[controller_name]
end
```

### Step 4: Create Controller

```ruby
class MyFeaturesController < ApplicationController
  include Authorized

  authorized_resource MyModel, app: 'my_feature', public: [:index, :show]

  def index
    authorize MyModel
    @records = authorized_scope
  end
end
```

For admin controllers:

```ruby
module Admin
  class MyFeaturesController < BaseController
    include Authorized

    authorized_resource MyModel, app: 'my_feature', admin: true, find_by: :id

    def index
      authorize MyModel
      @records = authorized_scope
    end
  end
end
```

### Step 5: Create Pundit Policy

**File**: `app/policies/my_model_policy.rb`

```ruby
class MyModelPolicy < ApplicationPolicy
  def index?
    return true if superuser?
    app_enabled? && team_app_enabled?
  end

  def create?
    return true if superuser?
    return false unless app_enabled? && team_app_enabled?
    admin? || app_permission?("create")
  end
end
```

For content models, inherit from `ContentPolicyBase` instead.

### Step 6: Run Seeds

```bash
source rails-dev.sh
dcexec "bin/rails db:seed"
```

## 4.2 Registering Sub-Apps

### Step 1: Add to Seeds with parent_key

```ruby
{
  key: 'my_sub_feature',
  name: 'my_sub_feature',
  display_name: 'My Sub-Feature',
  description: 'A feature within My Feature',
  icon_type: 'lucide',
  icon_name: 'puzzle',
  position: 1,
  has_admin_ui: false,          # Sub-apps typically don't need sidebar entries
  enabled_by_default: true,
  active: true,
  app_type: 'content',          # Should match or be compatible with parent
  parent_key: 'my_feature'     # Links to parent app's key
}
```

The seed file handles parent linking in a second pass automatically.

### Step 2: Enable for Tenants

Add to `db/seeds/tenant_apps.rb` just like a root app.

### Step 3: Controller Integration

Sub-apps do **not** need their own `infer_app_from_controller` mapping. The parent controller handles both TenantApp enablement and TeamAccess checks for sub-apps.

**Pattern for sub-app access checks in the parent controller:**

```ruby
def authorize_sub_app_access
  return if Current.user&.superuser?

  # Layer 1: TenantApp enablement for sub-app
  if Current.tenant && !Current.tenant.app_enabled?(@sub_item.key)
    redirect_to parent_path, alert: "#{@sub_item.display_name} is not available."
    return
  end

  # Layers 2-3: Team-level gating
  sub_app = App.find_by(key: @sub_item.key)
  return unless sub_app && Current.team && Current.user

  result = TeamAccessResolver.new(
    user: Current.user, team: Current.team,
    app: sub_app, tenant: Current.tenant
  ).resolve

  if result == :denied
    redirect_to parent_path, alert: "Access denied."
  elsif result == :fallback && Current.tenant&.app_team_restricted?(@sub_item.key)
    redirect_to parent_path, alert: "Not available for your team."
  end
end
```

## 4.3 Registering Utility Apps & Attachments

### Step 1: Create the Utility App

In `db/seeds/apps.rb`, create the app with `app_type: 'utility'`:

```ruby
{
  key: 'my_utility',
  name: 'my_utility',
  display_name: 'My Utility',
  app_type: 'utility',          # MUST be utility
  # ... other fields
}
```

### Step 2: Define Attachments

In `db/seeds/app_attachments.rb`, define which content apps this utility serves:

```ruby
ATTACHMENTS = [
  # ... existing attachments ...
  { utility_key: 'my_utility', target_key: 'pages', position: 4 },
  { utility_key: 'my_utility', target_key: 'posts', position: 4 },
]
```

### Step 3: Include Concern in Target Models

If the utility provides a polymorphic relationship (like Categorizable), include the concern in the target models:

```ruby
class Post < ApplicationRecord
  include MyUtilizable  # Your utility concern
end
```

### Step 4: Run Seeds

```bash
dcexec "bin/rails db:seed"
```

## 4.4 Controller Integration

### The Authorized Concern

The `Authorized` concern (`app/controllers/concerns/authorized.rb`) provides declarative authorization setup:

```ruby
authorized_resource Model,
  app: 'app_key',      # App gating key (nil = no app gating)
  admin: false,         # true for admin controllers
  public: [:actions],   # Actions allowing unauthenticated access
  find_by: :friendly,   # :friendly (slug) or :id for resource loading
  skip_load: false      # Skip auto-loading resource
```

| Option Combo | Effect |
|-------------|--------|
| `admin: true, app: 'key'` | Requires admin role + app permission |
| `admin: true` (no app) | Requires admin role only |
| `app: 'key'` (no admin) | Includes AppAccess, defines app_key method |
| `public: [:index, :show]` | Allows unauthenticated access for listed actions |

### The AppAccess Concern

Lower-level concern (`app/controllers/concerns/app_access.rb`) that checks TenantApp enablement and TeamAccess rules. Automatically included by `Authorized` when `app:` is provided.

Manual usage (if not using `Authorized`):

```ruby
class MyController < ApplicationController
  include AppAccess
  def app_key = 'my_feature'
end
```

### Helper Methods

```ruby
authorized_scope            # Policy-scoped or admin-scoped query
authorized_scope(MyModel)   # Override model
authorized_params            # Permitted params from policy
```

## 4.5 Policy Integration

### ApplicationPolicy Base

All policies inherit from `ApplicationPolicy` which provides:

```ruby
# Key helper methods:
superuser?                    # Current user is superuser
admin?                        # Current user is admin or above
member?                       # Current user is a tenant member
app_enabled?                  # App is enabled for tenant
team_app_enabled?             # App is not blocked at team level
app_permission?(action)       # Check action permission through all layers
```

### ContentPolicyBase

For content resources, inherit from `ContentPolicyBase` which adds:

- Author-based ownership checks (authors can edit their own content)
- Team-scoped content visibility
- Public visibility checks
- Team lead elevation for team content

### TeamAccessResolver

The core service (`app/services/team_access_resolver.rb`) for evaluating team-level permissions:

```ruby
resolver = TeamAccessResolver.new(
  user: Current.user,
  team: Current.team,
  app: app_or_key,
  tenant: Current.tenant
)

result = resolver.resolve
# Returns: :denied, :fallback, or "viewer"/"participant"/"contributor"/"editor"/"full"

resolver.action_permitted?(:view)   # true/false/nil
resolver.app_enabled?               # true if resolve != :denied
```

## 4.6 Key Files Reference

| File | Purpose |
|------|---------|
| **Models** | |
| `app/models/app.rb` | App model with hierarchy, types, scopes |
| `app/models/tenant_app.rb` | Per-tenant enablement and JSON settings |
| `app/models/app_attachment.rb` | Utility-to-content app linking |
| `app/models/team_access.rb` | Team-level permission rules (polymorphic) |
| `app/models/membership.rb` | User-tenant relationship, roles, permissions JSON |
| `app/models/team_membership.rb` | User-team relationship, team roles |
| `app/models/user_context.rb` | Permission context struct for Pundit |
| `app/models/category.rb` | Taxonomy: categories, tags, labels |
| `app/models/categorization.rb` | Polymorphic category assignments |
| `app/models/game.rb` | Game definitions (global) |
| `app/models/score.rb` | Game scores (tenanted, polymorphic) |
| `app/models/md_doc.rb` | Markdown documents with filtering |
| `app/models/md_doc_filter.rb` | Reusable filter definitions |
| `app/models/plan.rb` | Subscription plans with limits/features |
| `app/models/product.rb` | Product lines grouping plans |
| **Concerns** | |
| `app/models/concerns/publishable.rb` | Publishing workflow: status/visibility enums, publish!/unpublish!/archive! |
| `app/models/concerns/tenant_app_scopable.rb` | TenantApp content partitioning: tenant_app association, for_default_routes scope, public_url_path |
| `app/models/concerns/categorizable.rb` | Mixin for categorizable models |
| `app/models/concerns/md_doc_content_source.rb` | Mixin for MD Doc referencing |
| `app/models/concerns/scoreable.rb` | Mixin for scoreable models |
| `app/models/concerns/tenanted.rb` | Automatic tenant scoping |
| **Controllers** | |
| `app/controllers/application_controller.rb` | `infer_app_from_controller` mapping |
| `app/controllers/concerns/authorized.rb` | Declarative authorization macro |
| `app/controllers/concerns/app_access.rb` | Frontend app gating concern |
| `app/controllers/admin/apps_controller.rb` | Admin CRUD for App records |
| `app/controllers/admin/tenant_apps_controller.rb` | TenantApp management |
| `app/controllers/admin/categories_controller.rb` | Taxonomy admin |
| `app/controllers/content_controller.rb` | Frontend controller for custom slug prefix routes |
| `app/constraints/content_prefix_constraint.rb` | Route constraint matching custom slug prefixes |
| `app/controllers/admin/md_docs_controller.rb` | MD Docs admin |
| `app/controllers/admin/md_doc_filters_controller.rb` | Filter management |
| `app/controllers/admin/games_controller.rb` | Games admin |
| `app/controllers/admin/plans_controller.rb` | Plans admin |
| `app/controllers/games_controller.rb` | Public games with leaderboards |
| `app/controllers/plans_controller.rb` | Public pricing page |
| **Services** | |
| `app/services/team_access_resolver.rb` | Four-layer permission evaluation |
| **Policies** | |
| `app/policies/application_policy.rb` | Base policy with permission logic |
| `app/policies/content_policy_base.rb` | Content-specific policies |
| `app/policies/app_policy.rb` | App CRUD (superuser only) |
| `app/policies/tenant_app_policy.rb` | TenantApp management |
| `app/policies/category_policy.rb` | Category CRUD with preset protection |
| `app/policies/game_policy.rb` | Game access with team gating |
| `app/policies/md_doc_filter_policy.rb` | Filter CRUD |
| **Seeds** | |
| `db/seeds/apps.rb` | App definitions (APPS array) |
| `db/seeds/tenant_apps.rb` | Tenant enablement |
| `db/seeds/app_attachments.rb` | Utility-to-content attachments |
| `db/seeds/categories.rb` | System preset taxonomy items |
| `db/seeds/games.rb` | Game definitions |
| `db/seeds/md_doc_filters.rb` | System preset filters |

---

# Appendices

## Appendix A: Current App Registry

### Root Apps

| Key | Display Name | Type | Admin UI | Default Enabled | Description |
|-----|-------------|------|----------|-----------------|-------------|
| `pages` | Pages | content | Yes | Yes | Static pages (About, Contact, etc.) |
| `posts` | Blog | content | Yes | Yes | Blog posts and articles |
| `media` | Media Library | content | Yes | Yes | Image and file management |
| `md_docs` | Markdown Documents | content | Yes | No | Markdown docs with Liquid + filtering |
| `games` | Games | interactive | Yes | No | Browser-based games with leaderboards |
| `docs` | Docs | content | No | Yes | Documentation system |
| `plans` | Plans | system | Yes | No | Subscription tier management |
| `products` | Products | system | Yes | No | Product line management |
| `subscriptions` | Subscriptions | system | Yes | No | Subscription records |
| `invitations` | Invitations | system | No | No | User invitation system |
| `taxonomy` | Taxonomy | utility | Yes | Yes | Categorization framework |

### Sub-Apps

| Key | Display Name | Parent | Type | Description |
|-----|-------------|--------|------|-------------|
| `tetris` | Tetris | Games | interactive | Classic falling blocks puzzle |
| `simon_says` | Simon Says | Games | interactive | Memory sequence game |
| `categories` | Categories | Taxonomy | utility | Hierarchical categorization (up to 4 levels) |
| `tags` | Tags | Taxonomy | utility | Flat descriptive keywords |
| `labels` | Labels | Taxonomy | utility | Flat coloured status indicators |

## Appendix B: TenantApp Settings Reference

### Common Settings (All Apps)

| Setting | Type | Default | Description |
|---------|------|---------|-------------|
| `custom_label` | String | nil | Override display name |
| `icon_override` | String | nil | Override icon |
| `position_override` | Integer | nil | Override sort position |
| `max_items` | Integer | nil | Limit total items |
| `custom_slug_prefix` | String | nil | URL prefix override |
| `allow_comments` | Boolean | false | Enable comments |
| `require_moderation` | Boolean | false | Comments need approval |
| `enable_notifications` | Boolean | false | Event notifications |
| `team_scopable` | Boolean | false | Team-scoped content |
| `require_login` | Boolean | false | Force login for public pages |
| `team_restricted` | Boolean | false | Require explicit team grants |

### Plans-Specific Settings

| Setting | Type | Default | Description |
|---------|------|---------|-------------|
| `page_layout` | String | "cards" | "cards", "list", or "comparison" |
| `page_columns` | String | "auto" | "auto", "1", "2", "3", or "4" |
| `page_title` | String | "Plans & Pricing" | Page heading |
| `page_subtitle` | String | "Choose the plan..." | Page subheading |
| `show_comparison` | Boolean | true | Show feature comparison table |
| `show_prices` | Boolean | true | Display pricing |
| `cta_label` | String | "Get Started" | CTA button text |
| `cta_url` | String | "#" | CTA destination URL |

### Taxonomy-Specific Settings

| Setting | Type | Default | Description |
|---------|------|---------|-------------|
| `default_view` | String | "cards" | "cards" or "table" |
| `default_kind` | String | "all" | "all", "category", "tag", or "label" |
| `enable_categories` | Boolean | true | Show categories section |
| `enable_tags` | Boolean | true | Show tags section |
| `enable_labels` | Boolean | true | Show labels section |
| `max_depth` | Integer | 4 | Maximum category nesting (1-4) |
| `allow_custom` | Boolean | true | Allow custom taxonomy items |

## Appendix C: Filter Expression Quick Reference (MD Docs)

### Element Selectors

| Selector | Matches |
|----------|---------|
| `h1` - `h6` | Heading levels |
| `h2-h6` | Range of headings |
| `p` | Paragraphs |
| `ul`, `ol`, `li` | Lists and list items |
| `code_block` | Code blocks |
| `blockquote` | Blockquotes |
| `mermaid` | Mermaid diagram blocks |
| `first_paragraph` | First paragraph in document |
| `a`, `img` | Links, images |
| `.class`, `#id` | CSS class/ID selectors |

### Boolean Operators

| Operator | Description |
|----------|-------------|
| `AND` | Intersection |
| `OR` | Union |
| `NOT` | Exclusion |
| `XOR` | Exclusive or |
| `WITH` | Include related |
| `THEN` | Following element |

### Hierarchical Operators

| Operator | Description |
|----------|-------------|
| `WITHIN` | Elements within sections bounded by heading |
| `UNDER` | Elements directly following a heading |
| `>` | Chain: element > next matching |
| `INCLUDING` | Element plus specific children |

### Content Filters

| Filter | Description |
|--------|-------------|
| `contains:"text"` | Text content match |
| `min_length:N` | Minimum character count |
| `max_length:N` | Maximum character count |
| `word_count:N` | Approximate word count (+-20%) |
| `starts_with:"text"` | Text prefix match |
| `ends_with:"text"` | Text suffix match |
| `matches:/regex/` | Regular expression match |
| `has_links` | Contains links |
| `has_images` | Contains images |
| `has_code` | Contains code |
| `has_numbers` | Contains digits |
| `empty` / `not_empty` | Empty/non-empty |

### Mode Expressions

| Mode | Description |
|------|-------------|
| `all` | All matches (default) |
| `first:N` | First N elements |
| `last:N` | Last N elements |
| `position:N` / `[N]` | Specific position (negative supported) |
| `range:S..E` | Range (negative endpoints supported) |
| `every:N` | Every Nth element |
| `odd` / `even` | Odd/even positions |
| `skip:N` / `skip_last:N` | Skip from start/end |
| `top:N%` / `bottom:N%` / `middle:N%` | Percentage-based |
| `random:N` | N random elements |
| `except:N` | All except position N |
| `PER section` | Apply mode per document section |

### Multi-Filter Operations

| Operation | Description |
|-----------|-------------|
| `start` | Initial element set |
| `.add` | Add elements to set |
| `.filter` | Keep only matching elements |
| `.find` | Find within matched elements |
| `.not` | Exclude matching elements |
| `.children` | Get child elements |
| `.parent` | Get parent elements |
| `.siblings` | Get sibling elements |
| `.append` | Append elements to set |

---

*This manual documents the trunk2twig Apps system as of 2026-02-23. For developer-specific implementation details, see also: `docs/authorisation.md` and `docs/auth_auth_subagent.md`.*

---

## Composer Fixture Addendum

Directive::-fixture-addendum(role:directive target:edge-cases action:include)
Badge::-Edge Cases.warning(role:badge)
Alert::-Fixture-only material follows(role:alert)

This addendum is intentionally not part of the source manual. It exists so `md_composer_test_md_3.md` can exercise richer Markdown Composer cases while preserving the Apps Manual as the primary body.

### Fixture Source Provenance

Directive::-source-provenance(role:directive target:source-manual action:take)

| Source | Fixture Role | Expected Composer Behaviour |
|--------|--------------|------------------------------|
| `_my_docs/apps/apps_manual_v2.md` | Primary body | Preserve long-form sections, code fences, tables, and appendices |
| Fixture frontmatter | Metadata | Parse as document metadata, not visible rendered prose |
| Fixture addendum | Edge coverage | Available for targeted select/where/include/take tests |

#### Source Integrity Notes

Directive::-source-integrity(role:directive target:manual-copy action:include)
The manual body includes repeated heading labels such as `Overview`, many tables, plain fenced code blocks, JSON code blocks, and appendices. Composer queries should use heading ancestry or section boundaries when duplicate headings exist.

##### Duplicate Heading Leaf

This H5 leaf deliberately sits below an H4 under an H3 so heading-depth extraction can be tested without relying on the production app hierarchy.

### Fixture Inline Element Matrix

Directive::-inline-element-matrix(role:directive target:inline-elements action:include)

| Inline Element | Example | Extraction Use |
|----------------|---------|----------------|
| Badge | Badge::-Apps Manual.primary(role:badge) | Find badge rows and keep surrounding paragraph |
| Status | Status::-Published.success(role:status) | Check status-like inline element parsing |
| Tooltip | Tooltip::-Source manual fixture(role:tooltip) | Ensure tooltip payloads survive transforms |
| Progress | Progress::-72(role:progress max:100) | Exercise numeric attributes |
| Kbd | Kbd::-cmd+k(role:kbd) | Exercise compact inline tokens |

### Fixture Mermaid State Machine

Directive::-fixture-state-machine(role:directive target:mermaid-state action:include)

```mermaid
stateDiagram-v2
  [*] --> Draft
  Draft --> Composed: take
  Draft --> Composed: include
  Composed --> Reviewed: validate
  Reviewed --> Published: approve
  Reviewed --> Draft: request_changes
  Published --> Archived: archive
  Archived --> [*]
```

### Fixture Mermaid Sequence

Directive::-fixture-sequence(role:directive target:mermaid-sequence action:include)

```mermaid
sequenceDiagram
  participant Source as Source MD
  participant Composer as Markdown Composer
  participant Buffer as Composition Buffer
  participant Output as Output Document
  Source->>Composer: select heading_2_section
  Composer->>Composer: where title contains "MD Docs"
  Composer->>Buffer: include matched nodes
  Buffer->>Output: emit markdown
```

### Fixture Math Cases

Directive::-math-cases(role:directive target:math action:include)

Inline math should survive targeted extraction: `$coverage = sections + tables + diagrams + inline_elements$`.

$$
fixture\_score =
\frac{heading\_cases + table\_cases + image\_cases + diagram\_cases}{expected\_cases}
$$

#### Math Edge Notes

Directive::-math-edge-notes(role:directive target:math-edge action:keep)
The composer does not need to evaluate math. It should preserve math delimiters and the fenced block boundaries around nearby diagrams.

##### Math Leaf With Text

This leaf gives tests a small H5 section with both prose and math: `$1 + 1 = 2$`.

### Fixture Image Gallery

Directive::-image-gallery(role:directive target:images action:include)

![Admin dashboard workflow](https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=1400&q=80 "Dashboard workflow")

![Content taxonomy cards](https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=1400&q=80 "Content organization")

| Image | Alt Text Target | Composer Test |
|-------|-----------------|---------------|
| Apps system overview | Networked application modules | `img where alt:contains("Apps")` |
| Markdown editor preview | Markdown and code preview | `img where title:contains("Markdown")` |
| Admin dashboard workflow | Dashboard workflow | Include image plus following paragraph |

### Fixture Composer Operation Rows

Directive::-operation-rows(role:directive target:composer-ops action:include)

| Operation | Source Selector | Where Clause | Include | Take | Expected Result |
|-----------|-----------------|--------------|---------|------|-----------------|
| Select MD Docs | `heading_2_section` | `title:contains("MD Docs")` | `heading_3_section` | `all` | MD Docs section with overview and pipeline rows |
| Select Scenarios | `heading_3_section` | `title:contains("Scenario")` | `paragraph, ordered_list` | `first:3` | First three common scenarios |
| Select Diagrams | `code_block` | `language:mermaid` | `previous_heading` | `all` | Mermaid diagrams with headings |
| Select Images | `img` | `alt:contains("workflow")` | `parent_section` | `first:1` | Image plus surrounding fixture gallery section |
| Out of Range | `heading_5_section` | `title:contains("Does Not Exist")` | `all` | `position:99` | Empty result with diagnostic metadata |

### Fixture Error Targets

Directive::-error-targets(role:directive target:error-cases action:include)

| Case | Expression | Expected Diagnostic |
|------|------------|---------------------|
| Unknown selector | `widget_panel` | Unknown selector |
| Invalid range | `heading_2_section take range:9..2` | Invalid range |
| Empty match | `heading_3_section where title:contains("No Such Heading")` | No matches |
| Invalid include | `paragraph include imaginary_child` | Unsupported include target |

#### Error Target Details

Directive::-error-target-details(role:directive target:error-details action:include)
Error rows should be useful for tests without causing the fixture itself to be invalid Markdown.

##### Out Of Range Leaf

This H5 section gives tests a real leaf immediately after error rows, so out-of-range operations can distinguish "no match" from "next nearby section".
