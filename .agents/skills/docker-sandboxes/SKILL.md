---
name: docker-sandboxes
description: Operate Docker Sandboxes (`sbx`) correctly: install, launch and inspect agent microVMs, choose workspace isolation, configure credentials/network/ports, use kits and environment files, connect tools, automate jobs, and diagnose failures. Use whenever a task involves `sbx`, Docker Sandboxes, sandboxed coding agents, sandbox policy, or running Docker inside an agent sandbox.
---

# Docker Sandboxes (`sbx`)

Use `sbx`, not `docker sbx`. It runs coding agents in isolated microVMs with a
private filesystem, kernel, Docker daemon, and network; the host workspace and
host-side credential proxy are deliberate exceptions.

Prefer the current CLI help and linked Docker docs over memory when behavior is
version-sensitive. Kits, environment files, shared skills, and several policy
features are experimental.

## Contents

1. [Operating rules](#operating-rules)
2. [Install and verify](#install-and-verify)
3. [Create, attach, inspect, stop, remove](#create-attach-inspect-stop-remove)
4. [Workspace and Git isolation](#workspace-and-git-isolation)
5. [Execute, copy, and publish ports](#execute-copy-and-publish-ports)
6. [Agents and authentication](#agents-and-authentication)
7. [Secrets, SSH, and registries](#secrets-ssh-and-registries)
8. [Network policy](#network-policy)
9. [Environment files](#environment-files)
10. [Develop inside a sandbox](#develop-inside-a-sandbox)
11. [Customize with templates and kits](#customize-with-templates-and-kits)
12. [Share skills](#share-skills)
13. [MCP gateway](#mcp-gateway)
14. [Editor and app integrations](#editor-and-app-integrations)
15. [Automation and CI](#automation-and-ci)
16. [Security model](#security-model)
17. [Governance](#governance)
18. [Diagnose failures](#diagnose-failures)
19. [Upstream source map](#upstream-source-map)

## Operating rules

- Decide first whether edits should land directly on the host (`direct`), in a
  private in-sandbox clone (`--clone`), or in a host worktree.
- Name reusable sandboxes with `--name`; the workspace path is otherwise the
  identity used for reconnecting.
- Treat `sbx rm` as destructive: it deletes the VM, installed packages, images,
  configuration, history, and mountless workspace files.
- Do not put API keys in project files or set real provider keys inside the VM;
  use `sbx secret set` so the host proxy injects them.
- Expect default-deny or balanced networking to block new hosts; inspect policy
  before changing application code.
- `--kit` applies at sandbox creation; use `sbx kit add` for an existing
  sandbox, then expect a restart.
- Keep `sbxenv.yaml` outside every mounted workspace; it may contain host
  commands, credential sources, and other sensitive configuration.
- Verify exact flags with `sbx <command> --help` and the [CLI reference](https://docs.docker.com/reference/cli/sbx/).

## Install and verify

Use the [installation guide](https://docs.docker.com/ai/sandboxes/install/) for
supported host requirements and platform-specific installation.

```console
# macOS, Apple silicon
brew trust docker/tap
brew install docker/tap/sbx

# Ubuntu, sbx only
curl -fsSL https://get.docker.com | sudo REPO_ONLY=1 sh
sudo apt install docker-sbx

# Ubuntu, Docker Engine plus sbx
curl -fsSL https://get.docker.com | sudo SBX=1 sh

# Windows, current user
winget install -h Docker.sbx

# Linux: verify KVM
lsmod | grep kvm
sudo usermod -aG kvm "$USER"
newgrp kvm

# Authenticate and inspect the CLI
sbx login
sbx version
sbx --help
```

Linux needs supported Ubuntu, hardware virtualization, and KVM access; nested
virtualization is required inside a VM or VDI. Docker Desktop/Engine is not
required for the `sbx` host CLI.

## Create, attach, inspect, stop, remove

Use [Usage](https://docs.docker.com/ai/sandboxes/usage/) for the lifecycle and
[CLI reference](https://docs.docker.com/reference/cli/sbx/) for all flags.

```console
# Run an agent in the current directory
sbx run claude

# Run a chosen workspace and stable sandbox name
sbx run --name my-sandbox claude ~/my-project

# Create without attaching; attach later
sbx create --name my-sandbox claude ~/my-project
sbx run --name my-sandbox

# Create a mountless scratch sandbox
sbx create --name scratch claude
sbx run --name scratch

# List lifecycle state
sbx ls

# Pause, resume, remove
sbx stop my-sandbox
sbx run --name my-sandbox
sbx rm --force my-sandbox

# Preview and remove stopped sandboxes
sbx prune --dry-run
sbx prune --filter until=168h
```

`sbx run` attaches; `sbx create` creates and then stops when no session keeps it
alive. Re-running the same workspace reconnects to its existing sandbox.

## Workspace and Git isolation

See [Git workflows](https://docs.docker.com/ai/sandboxes/workflows/git/) before
asking an agent to edit a repository.

```console
# Direct mode: host tree is mounted read-write; default mode
sbx run claude ~/my-project

# Clone mode: agent edits a private in-sandbox clone
sbx run --clone --name isolated claude ~/my-project

# Extra read-only reference workspaces
sbx run claude ~/project-a ~/shared-libs:ro ~/docs:ro
```

Direct mode exposes changes immediately and leaves branch management to the
host. Clone mode is fixed at creation, requires a Git repository, and keeps
changes inside the sandbox until fetched or pushed.

```console
# Typical clone-mode handoff
git fetch sandbox-<name>
git log sandbox-<name>/feat/my-feature
git diff main..sandbox-<name>/feat/my-feature
git checkout -b feat/my-feature sandbox-<name>/feat/my-feature
```

Host worktree mode gives the agent direct file access without a usable `.git`
directory; commit and branch from the host.

## Execute, copy, and publish ports

Use [Usage](https://docs.docker.com/ai/sandboxes/usage/) when the agent needs a
shell, generated artifact transfer, or a browser-accessible service.

```console
# Run a command in the primary workspace
sbx exec my-sandbox -- npm test

# Interactive shell
sbx exec -it my-sandbox bash

# Copy host -> sandbox and sandbox -> host; sandbox path must be absolute
sbx cp ./config.json my-sandbox:/home/agent/workspace/
sbx cp my-sandbox:/home/agent/workspace/output.log ./

# Publish at creation
sbx run --name my-sandbox --publish 8080:3000 claude

# Publish on an existing sandbox; host port may be ephemeral
sbx ports my-sandbox --publish 3000
sbx ports my-sandbox
sbx ports my-sandbox --unpublish 8080:3000
```

The first workspace is primary and is the default `sbx exec` directory. Port
publishing is required because sandbox networking isolates services from the
host by default.

## Agents and authentication

See [supported agents](https://docs.docker.com/ai/sandboxes/agents/) and each
agent page for provider-specific setup.

```console
# Common built-in agents
sbx run claude
sbx run codex
sbx run copilot
sbx run cursor
sbx run devin
sbx run docker-agent
sbx run droid
sbx run gemini
sbx run kiro
sbx run opencode
sbx run shell

# Pass arguments to the agent, not to sbx
sbx run claude -- --continue
```

Use `shell` for manual setup, probes, and debugging without an agent binary.
Do not assume all agents use the same OAuth/API-key flow; consult the linked
agent page before provisioning credentials.

## Secrets, SSH, and registries

Use [credential management](https://docs.docker.com/ai/sandboxes/configuration/credentials/)
and [authentication workflows](https://docs.docker.com/ai/sandboxes/workflows/authentication/)
for host-side secret setup.

```console
# Store a built-in provider secret in the host credential store
sbx secret set anthropic
sbx secret set openai

# Import supported provider variables from the current shell
sbx secret import --dry-run
sbx secret import --all
sbx secret ls

# GitHub CLI token resolved on the host, injected by proxy
sbx secret set github --command 'gh auth token'

# Dynamic secret source
sbx secret set anthropic --ref 'op://Work/Anthropic/credential'
sbx secret set openai --ref 'arn:aws:secretsmanager:us-west-2:123456789012:secret:openai-api-key'

# Remove a secret
sbx secret rm anthropic

# Registry pull/push credential; Docker Hub reuses sbx login
gh auth token | sbx secret set --all-sandboxes --registry ghcr.io --password-stdin
```

The real service secret stays on the host when proxy management is active; the
agent receives a sentinel. Prefer service secrets over experimental custom
secrets. Never pass a literal secret on a command line.

```console
# SSH agent forwarding; private keys remain on host
ssh-add ~/.ssh/id_ed25519
ssh-add -L
sbx settings set ssh.agentSocketPath "$SSH_AUTH_SOCK"
sbx daemon restart
```

Third-party v2 kits may require approval in
`~/.config/sbx/credentials.yaml`; approve only the domains and mechanisms the
kit needs. Registry credentials use `--sandbox NAME` for least privilege or
`--all-sandboxes` when every sandbox must pull/push.

## Network policy

See [security defaults](https://docs.docker.com/ai/sandboxes/security/defaults/),
[governance concepts](https://docs.docker.com/ai/sandboxes/governance/concepts/),
and the [network access controls](https://docs.docker.com/ai/sandboxes/governance/access-controls/network/).

```console
# Inspect current rules and recent behavior
sbx policy ls
sbx policy log my-sandbox

# Allow or deny a specific host
sbx policy allow network registry.npmjs.org
sbx policy deny network tracker.example.com
sbx policy rm network registry.npmjs.org

# Reset local policy state; verify impact before using
sbx policy reset
```

When a request fails, identify the exact blocked host from `sbx policy log`,
allow the narrowest required host, and retry. Organization governance may
override local rules; a local allow cannot bypass an organization denial.

Use kit-level `permissions.network.allow`/`deny` for reusable capability
contracts, and keep credential-injection domains narrower than general network
allowlists.

## Environment files

Use [sandbox environment files](https://docs.docker.com/ai/sandboxes/configuration/environment-files/)
when a team needs repeatable workspaces, kits, tools, ports, secrets, MCP
servers, resources, and lifecycle commands.

```console
# Inspect, apply, execute, and destroy a project environment
sbx env plan
sbx env run
sbx env create --auto-approve
sbx env exec -- npm test
sbx env rm --force

# Override declared arguments
sbx env run --env-arg endpoint=https://api.example.com
sbx env run --env-args-file production.args
```

Minimal shape:

```yaml
schemaVersion: "1"
name: web-app
agent: claude
workspace: ./web-app
kits:
  - docker.io/sbx/playwright-kit:latest
env:
  NODE_ENV: test
ports:
  - sandbox: 3000
    host: 3000
```

Project files override user defaults in `~/.sbxenv.yaml`; later environment
files override earlier files. Host lifecycle commands require approval, and
`--auto-approve` applies only to that invocation.

## Develop inside a sandbox

Use [development workflows](https://docs.docker.com/ai/sandboxes/workflows/development/)
for services, host access, and Docker-in-sandbox behavior.

```console
# Inside the sandbox: this Docker daemon is private to the VM
docker info
docker compose up -d
docker compose ps
docker compose down
```

The agent can build images and run containers without touching the host Docker
daemon. Publish a sandbox service with `sbx ports`; use the documented host
service pattern rather than assuming sandbox `localhost` reaches the host.

For resource and host integration options, see:

- [GPU passthrough](https://docs.docker.com/ai/sandboxes/configuration/gpu-passthrough/)
- [Display and USB options](https://docs.docker.com/ai/sandboxes/configuration/environment-files/)
- [Registry mirrors](https://docs.docker.com/ai/sandboxes/configuration/registry-mirror/)
- [Upstream proxy](https://docs.docker.com/ai/sandboxes/configuration/upstream-proxy/)
- [Models](https://docs.docker.com/ai/sandboxes/configuration/models/)

## Customize with templates and kits

Use [customization](https://docs.docker.com/ai/sandboxes/customize/) to choose
between an image-level template and a runtime kit.

- **Template:** bake OS packages, language toolchains, and heavy dependencies
  into a reusable image.
- **Mixin kit:** add tools, files, credentials, network rules, or instructions
  to an existing agent.
- **Sandbox kit:** define a complete custom agent and its base image.

```console
# Validate and inspect a local kit
sbx kit validate ./my-kit/
sbx kit inspect ./my-kit/ --output json

# Apply a mixin to an existing sandbox; restarts it
sbx kit add my-sandbox ./my-kit/

# Create with one or more kits
sbx run --kit ./my-kit/ claude
sbx run --kit docker.io/sbx/playwright-kit:latest claude

# Package and publish/pull a kit
sbx kit pack ./my-kit/ -o my-kit.zip
sbx kit push ./my-kit/ docker.io/example/my-kit:1.0
sbx kit pull docker.io/example/my-kit:1.0
```

The kit reference may be a local directory/ZIP, OCI artifact, or `git+` URL.
Pin remote kits by immutable Git commit or OCI digest for reproducibility. Read
the [kit reference](https://docs.docker.com/ai/sandboxes/customize/kit-reference/)
before writing v2 `spec.yaml`; kit behavior is experimental.

Example v2 skeleton:

```yaml
schemaVersion: "2"
kind: mixin
name: project-tools
permissions:
  network:
    allow: [registry.npmjs.org]
setup:
  install:
    - command: npm install
      description: Install project dependencies
```

For complete recipes see [kit examples](https://docs.docker.com/ai/sandboxes/customize/kit-examples/),
[kits](https://docs.docker.com/ai/sandboxes/customize/kits/), and
[build an agent](https://docs.docker.com/ai/sandboxes/customize/build-an-agent/).

## Share skills

Use [agent skills workflows](https://docs.docker.com/ai/sandboxes/workflows/agent-skills/)
to import host skills into the persistent shared store.

```console
sbx skills ls
sbx skills import --dry-run
sbx skills import
sbx skills import --force
```

Control exposure per sandbox with `--skills=off|readonly|readwrite` on create or
run, or the corresponding `sandboxOptions.skills` in `sbxenv.yaml`. A sandbox
does not automatically see arbitrary host-level agent configuration; project
skills must be mounted/copied or shared through the supported skills mechanism.

## MCP gateway

Use the [MCP gateway](https://docs.docker.com/ai/sandboxes/mcp-gateway/) when an
agent needs MCP servers while keeping server access and credentials governed by
the host gateway.

```console
# Register and inspect a remote MCP server
sbx mcp add notion --url https://mcp.notion.com/mcp
sbx mcp ls
sbx mcp inspect notion

# Expose selected servers at sandbox creation (static mode)
sbx run claude --name mcp-demo --static-mcp notion

# Attach a registered server to a running sandbox
sbx mcp load notion --sandbox mcp-demo

# Remove a registration
sbx mcp rm notion
```

Environment files can declare `mcp.servers`; registrations are host-global and
may survive `sbx env rm`. Treat MCP server installation, OAuth, custom headers,
and policy as privileged host configuration.

## Editor and app integrations

Use [integrations](https://docs.docker.com/ai/sandboxes/integrations/) when the
UI stays on the host but code/processes run in a sandbox.

```console
# One-time SSH integration setup
sbx setup ssh

# Connect to an existing sandbox
ssh my-sandbox.sbx
```

Official integration pages cover VS Code, Cursor, Claude Desktop, ChatGPT, and
T3 Code. The `.sbx` SSH target starts the daemon/sandbox as needed; keep the
credential-isolation implications in mind for external apps.

## Automation and CI

Use [automation workflows](https://docs.docker.com/ai/sandboxes/workflows/automation/)
for headless authentication and non-interactive lifecycle control.

```console
# Inspect CLI options for the installed version
sbx login --help
sbx create --help
sbx run --help

# Typical unattended lifecycle; provide credentials through the host store
sbx create --name ci-sandbox --clone claude .
sbx exec ci-sandbox -- npm test
status=$?
sbx rm --force ci-sandbox
exit "$status"
```

Prefer a committed `sbxenv.yaml` plus `sbx env create --auto-approve` and
`sbx env exec` when the job has several resources. Ensure the runner supports
the required virtualization and host-side secret resolver; never put literal
keys in CI arguments or environment files committed to Git.

## Security model

Read [architecture](https://docs.docker.com/ai/sandboxes/architecture/),
[isolation](https://docs.docker.com/ai/sandboxes/security/isolation/), and
[security defaults](https://docs.docker.com/ai/sandboxes/security/defaults/)
before making isolation claims.

- Each sandbox has its own microVM/kernel, filesystem, Docker daemon, and
  network namespace.
- The explicitly mounted workspace is the main host-data exception; direct
  mode is not a host filesystem sandbox.
- Clone mode protects the host working tree from agent edits, but the agent can
  still modify its in-sandbox clone and any additional writable workspace.
- The host proxy enforces network policy and can inject credentials without
  placing real secrets in the VM.
- `sbx cp`, published ports, SSH, forwarded agents, MCP, and extra workspaces
  are intentional bridges and must be treated as trust-boundary changes.
- Removing a sandbox deletes its VM state; host workspaces and shared skills are
  separate and persist.

## Governance

Governance is an administrator concern; local agents should not claim to bypass
it. See [governance concepts](https://docs.docker.com/ai/sandboxes/governance/concepts/),
[access controls](https://docs.docker.com/ai/sandboxes/governance/access-controls/),
[monitoring and enforcement](https://docs.docker.com/ai/sandboxes/governance/monitor-and-enforce/),
and [audit](https://docs.docker.com/ai/sandboxes/governance/audit/).

Relevant controls include organization/local filesystem rules, network rules,
MCP policy, sign-in enforcement, monitoring, audit export, and governance API
reference. If local policy behavior conflicts with organization policy, report
the effective denial and policy log rather than widening local access blindly.

## Diagnose failures

Use [troubleshooting](https://docs.docker.com/ai/sandboxes/troubleshooting/) and
the [FAQ](https://docs.docker.com/ai/sandboxes/faq/) after collecting concrete
state.

```console
# Gather baseline state
sbx diagnose
sbx version
sbx ls
sbx policy ls
sbx policy log <sandbox>

# Check daemon and command-specific syntax
sbx daemon --help
sbx daemon status
sbx <failing-command> --help

# Enter the VM and inspect the actual runtime
sbx exec -it <sandbox> bash
docker info
env | sort
```

Triage in this order:

1. Run `sbx diagnose`, then confirm the CLI version, host prerequisites, and sandbox status.
2. Determine whether the failure is host-side, agent-side, or inside the VM.
3. For downloads/API calls, inspect `sbx policy log` and allow the exact host.
4. For credentials, verify `sbx secret ls`, service name, scope, binding, and
   endpoint; do not paste the secret into the VM.
5. For missing files, check workspace mode, absolute paths, `sbx cp`, and
   whether the file was created in a disposable mountless VM.
6. For kit/environment changes, validate/plan first; remember create-time
   settings may require removal and recreation.
7. Reproduce with a named `shell` sandbox and a minimal workspace before
   changing policy broadly.

## Upstream source map

This skill was distilled from Docker’s official Sandboxes documentation tree.
Use these pages as the source of truth for details intentionally omitted here.

### Core

- [Sandboxes overview](https://docs.docker.com/ai/sandboxes/)
- [Install](https://docs.docker.com/ai/sandboxes/install/)
- [Get started](https://docs.docker.com/ai/sandboxes/get-started/)
- [Usage](https://docs.docker.com/ai/sandboxes/usage/)
- [Architecture](https://docs.docker.com/ai/sandboxes/architecture/)
- [FAQ](https://docs.docker.com/ai/sandboxes/faq/)
- [Troubleshooting](https://docs.docker.com/ai/sandboxes/troubleshooting/)
- [Release notes](https://docs.docker.com/ai/sandboxes/release-notes/)
- [CLI reference](https://docs.docker.com/reference/cli/sbx/)

### Agents

- [Agents index](https://docs.docker.com/ai/sandboxes/agents/)
- [Claude Code](https://docs.docker.com/ai/sandboxes/agents/claude-code/)
- [Codex](https://docs.docker.com/ai/sandboxes/agents/codex/)
- [Copilot](https://docs.docker.com/ai/sandboxes/agents/copilot/)
- [Cursor](https://docs.docker.com/ai/sandboxes/agents/cursor/)
- [Devin](https://docs.docker.com/ai/sandboxes/agents/devin/)
- [Docker Agent](https://docs.docker.com/ai/sandboxes/agents/docker-agent/)
- [Droid](https://docs.docker.com/ai/sandboxes/agents/droid/)
- [Gemini](https://docs.docker.com/ai/sandboxes/agents/gemini/)
- [Kiro](https://docs.docker.com/ai/sandboxes/agents/kiro/)
- [OpenCode](https://docs.docker.com/ai/sandboxes/agents/opencode/)
- [Shell](https://docs.docker.com/ai/sandboxes/agents/shell/)

### Configuration and workflows

- [Configuration index](https://docs.docker.com/ai/sandboxes/configuration/)
- [Credentials](https://docs.docker.com/ai/sandboxes/configuration/credentials/)
- [Environment files](https://docs.docker.com/ai/sandboxes/configuration/environment-files/)
- [GPU passthrough](https://docs.docker.com/ai/sandboxes/configuration/gpu-passthrough/)
- [Models](https://docs.docker.com/ai/sandboxes/configuration/models/)
- [Registry mirror](https://docs.docker.com/ai/sandboxes/configuration/registry-mirror/)
- [Upstream proxy](https://docs.docker.com/ai/sandboxes/configuration/upstream-proxy/)
- [Workflow index](https://docs.docker.com/ai/sandboxes/workflows/)
- [Git](https://docs.docker.com/ai/sandboxes/workflows/git/)
- [Development](https://docs.docker.com/ai/sandboxes/workflows/development/)
- [Authentication](https://docs.docker.com/ai/sandboxes/workflows/authentication/)
- [Agent skills](https://docs.docker.com/ai/sandboxes/workflows/agent-skills/)
- [Automation](https://docs.docker.com/ai/sandboxes/workflows/automation/)

### Customization and integrations

- [Customization index](https://docs.docker.com/ai/sandboxes/customize/)
- [Templates](https://docs.docker.com/ai/sandboxes/customize/templates/)
- [Kits](https://docs.docker.com/ai/sandboxes/customize/kits/)
- [Kit reference](https://docs.docker.com/ai/sandboxes/customize/kit-reference/)
- [Kit examples](https://docs.docker.com/ai/sandboxes/customize/kit-examples/)
- [Build an agent kit](https://docs.docker.com/ai/sandboxes/customize/build-an-agent/)
- [MCP gateway](https://docs.docker.com/ai/sandboxes/mcp-gateway/)
- [Integrations index](https://docs.docker.com/ai/sandboxes/integrations/)
- [VS Code](https://docs.docker.com/ai/sandboxes/integrations/vscode/)
- [Cursor](https://docs.docker.com/ai/sandboxes/integrations/cursor/)
- [Claude Desktop](https://docs.docker.com/ai/sandboxes/integrations/claude-desktop/)
- [ChatGPT](https://docs.docker.com/ai/sandboxes/integrations/chatgpt/)
- [T3 Code](https://docs.docker.com/ai/sandboxes/integrations/t3-code/)

### Security and governance

- [Security index](https://docs.docker.com/ai/sandboxes/security/)
- [Isolation](https://docs.docker.com/ai/sandboxes/security/isolation/)
- [Defaults](https://docs.docker.com/ai/sandboxes/security/defaults/)
- [Governance index](https://docs.docker.com/ai/sandboxes/governance/)
- [Governance concepts](https://docs.docker.com/ai/sandboxes/governance/concepts/)
- [Access controls](https://docs.docker.com/ai/sandboxes/governance/access-controls/)
- [Local controls](https://docs.docker.com/ai/sandboxes/governance/access-controls/local/)
- [Organization controls](https://docs.docker.com/ai/sandboxes/governance/access-controls/organization/)
- [Filesystem controls](https://docs.docker.com/ai/sandboxes/governance/access-controls/filesystem/)
- [Network controls](https://docs.docker.com/ai/sandboxes/governance/access-controls/network/)
- [MCP controls](https://docs.docker.com/ai/sandboxes/governance/access-controls/mcp/)
- [Monitoring and enforcement](https://docs.docker.com/ai/sandboxes/governance/monitor-and-enforce/)
- [Sign-in enforcement](https://docs.docker.com/ai/sandboxes/governance/monitor-and-enforce/sign-in-enforcement/)
- [Audit](https://docs.docker.com/ai/sandboxes/governance/audit/)
- [Audit configuration](https://docs.docker.com/ai/sandboxes/governance/audit/configure/)
- [Audit local view](https://docs.docker.com/ai/sandboxes/governance/audit/local/)
- [Audit record reference](https://docs.docker.com/ai/sandboxes/governance/audit/record-reference/)
- [Audit SIEM](https://docs.docker.com/ai/sandboxes/governance/audit/siem/)
- [Audit view/export](https://docs.docker.com/ai/sandboxes/governance/audit/view-export/)
- [Governance API](https://docs.docker.com/ai/sandboxes/governance/reference/api/)
- [MCP policy reference](https://docs.docker.com/ai/sandboxes/governance/reference/mcp-policy/)
