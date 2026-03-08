# NoxOS — Your Server. Your Cloud.

> Open Source &middot; Self-Hosted &middot; Your data, your apps, your rules.

NoxOS is an open-source personal cloud OS you run on your own hardware. No subscriptions. No lock-in. Full control.

**10 core services &nbsp;|&nbsp; 100% open source &nbsp;|&nbsp; 0 subscriptions &nbsp;|&nbsp; ∞ your control**

---

## Core Repositories

| Repository | Description |
|---|---|
| [NoxOS-Core](https://github.com/Nox-OS/NoxOS-Core) | Main platform and system integration |
| [NoxOS-UI](https://github.com/Nox-OS/NoxOS-UI) | Web dashboard for managing apps, storage, and users |
| [NoxOS-AppManagement](https://github.com/Nox-OS/NoxOS-AppManagement) | App lifecycle management — install, start, stop, update |
| [NoxOS-AppStore](https://github.com/Nox-OS/NoxOS-AppStore) | Community app catalog (Docker Compose definitions) |
| [NoxOS-Gateway](https://github.com/Nox-OS/NoxOS-Gateway) | Dynamic API gateway and service routing |
| [NoxOS-UserService](https://github.com/Nox-OS/NoxOS-UserService) | User authentication and profile management |
| [NoxOS-MessageBus](https://github.com/Nox-OS/NoxOS-MessageBus) | Real-time event and action messaging across services |
| [NoxOS-LocalStorage](https://github.com/Nox-OS/NoxOS-LocalStorage) | Disk and local storage management |
| [NoxOS-CLI](https://github.com/Nox-OS/NoxOS-CLI) | CLI for development, testing, and diagnostics |

## Install

On a fresh Debian, Ubuntu, or Raspberry Pi OS system:

```sh
wget -qO- https://raw.githubusercontent.com/Nox-OS/get/main/install.sh | sudo bash
```

## Architecture

NoxOS is a collection of lightweight Go microservices behind a shared API gateway, communicating over a message bus, with a Vue.js web UI and Docker Compose-based app management.

## Contributing

Issues and pull requests are welcome in every repository.

- Organization: [github.com/Nox-OS](https://github.com/Nox-OS)
- Website: [nox-os.github.io/public-page](https://nox-os.github.io/public-page)
- Discussions: [github.com/Nox-OS/NoxOS-Core/discussions](https://github.com/Nox-OS/NoxOS-Core/discussions)
