# PlanetScale Claude Plugin

Plugin for installing the [PlanetScale MCP server](https://planetscale.com/docs/connect/mcp), [Database Skills](https://db-skills.com/), and PlanetScale skills into Claude Code.

## Prerequisites

- Claude Code with plugin support
- A PlanetScale account for authenticated MCP features

## Install from GitHub

In Claude Code, add this GitHub repository as a marketplace, then install the plugin:

```text
/plugin marketplace add planetscale/claude-plugin
/plugin install planetscale@planetscale
```

### Verify it loaded

In Claude Code, run `/mcp` to see the `planetscale` MCP server.

If it does not appear immediately after install, fully restart Claude Code and check `/mcp` again. Plugin-provided MCP server changes are applied on restart.

## Skills Source and Sync

Skills are **vendored** into this repository so Claude plugin installs work on a plain checkout (no `git submodule update --init`). Upstream remains the source of truth:

- [`planetscale/database-skills`](https://github.com/planetscale/database-skills) → `database-skills/skills` (plus LICENSE/README)
- [`planetscale/skills`](https://github.com/planetscale/skills) → `planetscale-skills`

Pinned upstream SHAs are recorded in [`.skills-versions.json`](.skills-versions.json).

For a local preview, use the [shared builder](https://github.com/planetscale/skills/blob/main/.github/plugin-sync.md) in a disposable checkout.

### Local testing

To test this plugin from your local working copy (before branching/PR):

```bash
claude --plugin-dir .
```

1. Run `/mcp` to verify the `planetscale` MCP server is loaded (will require authentication).
2. Run `/skills` to verify the database and PlanetScale skills are loaded.

### Weekly updates

The [shared workflow](https://github.com/planetscale/skills/actions/workflows/sync-plugins.yml) checks both upstream repositories every Monday at 09:00 UTC. It opens or refreshes one PR containing the updated skills, MCP configuration, changelog and patch version when something changes. Make skill edits upstream.

The new version becomes available from this repository when the PR merges.

### Alternative (development only)

You can also use this direct local plugin load command:

```bash
claude --plugin-dir .
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development setup and pull request guidance.

## License

This project is licensed under the [Apache License 2.0](LICENSE).
