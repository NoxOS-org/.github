# NoxOS

NoxOS is a self-hosted personal cloud platform, forked and adapted from CasaOS.

## Core Repositories

- [NoxOS-Core](https://github.com/Nox-OS/NoxOS-Core): Main platform and system integration.
- [NoxOS-UI](https://github.com/Nox-OS/NoxOS-UI): Web interface for managing apps and system features.
- [NoxOS-AppManagement](https://github.com/Nox-OS/NoxOS-AppManagement): App lifecycle management (install, start, stop, update).
- [NoxOS-AppStore](https://github.com/Nox-OS/NoxOS-AppStore): App store definitions and catalog.
- [NoxOS-Gateway](https://github.com/Nox-OS/NoxOS-Gateway): API gateway and service routing.
- [NoxOS-UserService](https://github.com/Nox-OS/NoxOS-UserService): User authentication and profile services.
- [NoxOS-MessageBus](https://github.com/Nox-OS/NoxOS-MessageBus): Event and action messaging across services.
- [NoxOS-LocalStorage](https://github.com/Nox-OS/NoxOS-LocalStorage): Storage and disk management services.
- [NoxOS-CLI](https://github.com/Nox-OS/NoxOS-CLI): CLI tooling for development, testing, and diagnostics.

## Project Direction

- Rename and align all CasaOS components under the NoxOS namespace.
- Keep compatibility and stability while introducing NoxOS-specific improvements.
- Build an open, community-friendly self-hosted ecosystem.

## Contributing

Issues and pull requests are welcome in each repository.

- Organization: [github.com/Nox-OS](https://github.com/Nox-OS)
- Discussions/Issues: open them in the relevant repository.

## Installer Workflow

This repo includes `.github/workflows/build-installer.yml` to generate a production installer from the latest releases of:

- NoxOS
- NoxOS-Gateway
- NoxOS-UserService
- NoxOS-LocalStorage
- NoxOS-MessageBus
- NoxOS-AppManagement

Set repository secret `GET_REPO_TOKEN` (PAT with repo write access to `Nox-OS/get`), then run the workflow manually.
It publishes `install.sh`, `update.sh`, and `uninstall.sh` into the `Nox-OS/get` target branch.
