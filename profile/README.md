<img src="https://raw.githubusercontent.com/D-Modem/brand/main/banner/suite.png" alt="D-Modem: an open V.92 softmodem suite" width="100%">
# D-Modem

[![maintained by Neo-Desktop](https://raw.githubusercontent.com/Neo-Desktop/Neo-Desktop/main/brand/neo-desktop-tag.svg)](https://github.com/Neo-Desktop)

D-Modem is an open V.92 softmodem. It connects dial-up modems, terminals and old computers to modern telephone systems through SIP and VoIP.

The D-Modem suite contains the modem, apps for desktop and mobile, open hardware, a telephone system, and services for modem callers. Its aim is to work with as many standards, external modems and hosts as possible.

For more information, go to the suite website, [d-modem.github.io](https://d-modem.github.io/). Most repositories also have their own website at `d-modem.github.io/<repository>`.

## The modem

| Repository | What it is |
| --- | --- |
| [D-Modem](https://github.com/D-Modem/D-Modem) | The V.92 softmodem in C++: dmodemd, libdmodem and the Asterisk, FreeSWITCH and ARI modules |
| [app](https://github.com/D-Modem/app) | The D-Modem app for Android and iOS: a dial-up modem on a SIP call |
| [dmodem-go](https://github.com/D-Modem/dmodem-go) | D-Modem written again in pure Go: V.92, V.90, V.34, V.32bis and fax. D-PBX uses it |
| [gui](https://github.com/D-Modem/gui) | The desktop app for Windows, macOS, Linux and Haiku, with the modem built in |
| [windows-driver](https://github.com/D-Modem/windows-driver) | A softmodem driver for Windows 95 to XP, with a usual COM port |
| [hardware](https://github.com/D-Modem/hardware) | pico-serial: RP2040 serial adapters and phone-line USB sticks |

## The telephone system

| Repository | What it is |
| --- | --- |
| [pbx](https://github.com/D-Modem/pbx) | D-PBX: a telephone system like Asterisk with FreePBX, for modems, fax, dial-up providers and bulletin boards |
| [dahdi-alpine](https://github.com/D-Modem/dahdi-alpine) | DAHDI drivers and tools for telephony cards (E1, T1, ISDN, analog), packaged for Alpine Linux |

## Services for callers

| Repository | What it is |
| --- | --- |
| [login](https://github.com/D-Modem/login) | dmodem-login: the login, menu and LDAP provider for dial-up callers |
| [bbs](https://github.com/D-Modem/bbs) | A bulletin board for telnet, SSH, TN3270, TN5250 and modem callers |
| [WebOne-go](https://github.com/D-Modem/WebOne-go) | An HTTP proxy that lets old web browsers open modern websites |
| [speaking-clock](https://github.com/D-Modem/speaking-clock) | A telephone speaking clock for Asterisk, FreePBX and FreeSWITCH |
| [acts-go](https://github.com/D-Modem/acts-go) | A server and a client for ACTS, the dial-up time service of NIST |

## Test tools

| Repository | What it is |
| --- | --- |
| [modem-emu](https://github.com/D-Modem/modem-emu) | Runs the original firmware of old modems in software, for interoperability tests |
| [courier-emu](https://github.com/D-Modem/courier-emu) | Runs the firmware of the USRobotics Courier modems, without the hardware |
| [firmware](https://github.com/D-Modem/firmware) | Firmware of old modems: chip reads and public update files, with checksums |
| [modem-test-runner](https://github.com/D-Modem/modem-test-runner) | Tests D-Modem against a physical modem on a different machine, and writes a report |

## Related libraries

| Repository | What it is |
| --- | --- |
| [go-ibmterm](https://github.com/D-Modem/go-ibmterm) | A Go library for TN3270 and TN5250 terminal servers, used by bbs |
| [retrossl](https://github.com/D-Modem/retrossl) | SSL 2.0, SSL 3.0 and TLS 1.0 for old clients, in Go |
| [re](https://github.com/D-Modem/re) | The D-Modem fork of libre from baresip: the SIP, RTP and async I/O library of D-Modem |

## The project

| Repository | What it is |
| --- | --- |
| [brand](https://github.com/D-Modem/brand) | Logos, colours, type, the naming guide and the shared website theme |
| [D-Modem.github.io](https://github.com/D-Modem/D-Modem.github.io) | The suite website |

## Licence

Most repositories use the AGPL-3.0-only licence, or a commercial licence from the D-Modem Authors. Some repositories use a different licence. Refer to the LICENSE file in each repository.
