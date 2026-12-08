# CaptainDNS MCP server

[![CaptainDNS MCP connector – tool definition quality and endpoint health on Glama](https://glama.ai/mcp/connectors/com.captaindns/mcp/badges/score.svg)](https://glama.ai/mcp/connectors/com.captaindns/mcp)
[![MCP Registry: com.captaindns/mcp](https://img.shields.io/badge/MCP_Registry-com.captaindns%2Fmcp-blue)](https://registry.modelcontextprotocol.io/v0.1/servers?search=com.captaindns/mcp)

CaptainDNS runs a public, hosted MCP server that lets Claude, ChatGPT, Cursor and other AI assistants call 37 DNS, email authentication (SPF, DKIM, DMARC) and web security checks. Add one URL to your client, then ask your question in plain language.

**Server URL:** `https://mcp.captaindns.com/mcp` (Streamable HTTP)

- Free to use.
- No account, no API key.
- Each result links to the full report on captaindns.com.

This repository describes the hosted server for MCP directories and clients. It contains no server source code: the server runs at the URL above.

## Install

The server is the same in every client: `https://mcp.captaindns.com/mcp`. Ready-made configuration files are in [`configs/`](configs).

### Claude (custom connector)

1. In Claude (web or desktop app), open **Customize > Connectors**, click **+ Add**, then **Add custom connector**.
2. Paste the server URL, then click **Continue**.
3. Keep the name CaptainDNS, choose **No sign-in**, then click **Add**. On Team and Enterprise plans, an owner adds the connector first in **Organization settings > Connectors**, then each member clicks **Connect** in **Customize > Connectors**.

```text
https://mcp.captaindns.com/mcp
```

### Claude Code

1. In a terminal, run the command below. Add `--scope user` to use the server in every project.
2. Start Claude Code and run `/mcp` to check that `captaindns` is connected.
3. Or install the CaptainDNS plugin instead: it adds the same server and skills that guide Claude through the checks.

Command ([`configs/claude-code.sh`](configs/claude-code.sh)):

```bash
claude mcp add --transport http captaindns https://mcp.captaindns.com/mcp
```

Plugin, Claude Code 2.1.275 or later ([`configs/claude-code-plugin.txt`](configs/claude-code-plugin.txt)):

```text
/plugin install captaindns --marketplace ledocdoc/captaindns-claude-plugin
```

### ChatGPT

1. Open [ChatGPT Plugins](https://chatgpt.com/plugins), select **+**, then **Add custom MCP server**.
2. Enter a name, paste the server URL under **Connection** and choose **No authentication**.
3. Confirm the risk warning, select **Create as a plugin**, then install the plugin. In a new chat, type `@` and pick CaptainDNS. On a workspace plan, your admin's permissions apply.

```text
https://mcp.captaindns.com/mcp
```

### Cursor

1. Open `~/.cursor/mcp.json` to use the server in all your projects, or `.cursor/mcp.json` in a single project.
2. Add the `captaindns` entry below under `mcpServers`.
3. Save the file, then ask the agent your question.

`mcp.json` ([`configs/cursor.mcp.json`](configs/cursor.mcp.json)):

```json
{
  "mcpServers": {
    "captaindns": {
      "url": "https://mcp.captaindns.com/mcp"
    }
  }
}
```

### VS Code

1. Run **MCP: Add Server** from the Command Palette, choose **HTTP**, paste the server URL and name it `captaindns`.
2. Choose **Global > Copilot Global** to use it in all your workspaces. To share it with a project, add the entry below to `.mcp.json` at the workspace root instead.
3. Approve the requests that appear, then ask Copilot your question.

`.mcp.json` ([`configs/vscode.mcp.json`](configs/vscode.mcp.json)):

```json
{
  "mcpServers": {
    "captaindns": {
      "type": "http",
      "url": "https://mcp.captaindns.com/mcp"
    }
  }
}
```

### Windsurf

1. In Cascade, open the MCP menu and choose **Open MCP config file**.
2. Add the `captaindns` entry below under `mcpServers`. Windsurf reads the URL from the `serverUrl` key.
3. Save the file, press the MCP refresh button, then ask Cascade your question.

`mcp_config.json` ([`configs/windsurf.mcp_config.json`](configs/windsurf.mcp_config.json)):

```json
{
  "mcpServers": {
    "captaindns": {
      "serverUrl": "https://mcp.captaindns.com/mcp"
    }
  }
}
```

Any other MCP client that can connect to a remote server over HTTP works with the same URL.

## What you can ask

Ask in plain language: the assistant picks the tool and answers from its result.

| Question | Tool called |
| --- | --- |
| Is my domain set up to land in the inbox? | `deliverability_score` |
| Check the DMARC setup of my domain | `email_record_lookup` |
| Is my DNS propagated? | `dns_propagation` |
| Flatten my SPF record | `spf_flatten` |
| Is this IP blocklisted? | `ip_blacklist_check` |

## Tools

37 read-only tools, grouped by family. Tools marked *(medium)* or *(heavy)* count toward the tighter limits described below.

### DNS

- `dns_lookup`: Resolves one record type for a name through a validating resolver: answers, TTLs, response code and flags.
- `dns_propagation` *(heavy)*: Queries a record on a set of public resolvers and reports whether their answers agree, with a consistency score and the TTLs seen.
- `dnssec_check`: Validates the DNSSEC chain of trust from the root (DS, DNSKEY, RRSIG per zone), with diagnostics and a score.
- `domain_dns_check` *(heavy)*: Audits the authoritative DNS setup: name servers and glue against the parent zone, SOA, DNSSEC, IPv4/IPv6 reachability and open recursion.
- `reverse_dns`: Looks up the PTR record of an IP address and checks forward-confirmed reverse DNS (FCrDNS).
- `dns_change_plan` *(medium)*: Compares the published records with the value you want and returns the DNS changes to make, with a message for your DNS administrator.

### Email authentication

- `email_domain_audit` *(heavy)*: Audits SPF, DKIM, DMARC, MTA-STS, TLS-RPT and BIMI: ready to send or not, a score, findings and their causes.
- `email_record_lookup`: Reads and analyzes the SPF, DKIM, DMARC, BIMI, MTA-STS, TLS-RPT or DANE record a domain publishes.
- `dkim_selector_discovery` *(heavy)*: Probes common DKIM selectors and evaluates each key found (type, size, flags).
- `dmarcbis_check`: Finds the DMARC policy that applies with the DMARCbis tree walk, checks external report destinations and proposes a DMARCbis record.
- `validate_record`: Checks the syntax of an SPF, DKIM, DMARC, BIMI, DANE, MTA-STS or TLS-RPT record you paste, without reading DNS.
- `spf_flatten` *(medium)*: Resolves SPF includes into IP ranges to stay under 10 DNS lookups, and flags providers whose ranges change often.

### Record generators

- `generate_spf` *(medium)*: Builds an SPF record from sending services, IP ranges and includes, with its DNS lookup count.
- `generate_dmarc`: Builds a DMARC record from a policy, report addresses and alignment modes, and compares it with the published one.
- `generate_dkim`: Builds a DKIM record for a selector, from a new RSA or Ed25519 key pair or from an existing public key.
- `generate_bimi`: Builds a BIMI record from a logo URL and an optional certificate URL.
- `generate_mta_sts`: Builds the MTA-STS record and policy file, and checks the MX patterns against the published MX records.
- `generate_tlsrpt`: Builds the TLS-RPT record (_smtp._tls) from report destinations and compares it with the published one.
- `generate_dane` *(medium)*: Builds a TLSA record for a mail server (port 25, 465 or 587) from a PEM certificate or the certificate the server presents.
- `dmarcbis_migrate`: Rewrites a DMARC record for DMARCbis and explains each change, such as deprecated and new tags.

### Deliverability and reports

- `deliverability_score` *(heavy)*: Full email security scan (MX, SPF, DKIM, DMARC, BIMI, MTA-STS, TLS-RPT, DANE, CAA, DNS security): score out of 100, grade and recommendations.
- `smtp_check` *(heavy)*: Connects to the MX servers on port 25: banner, EHLO capabilities, STARTTLS and TLS details, open-relay test and response time.
- `ip_blacklist_check` *(heavy)*: Checks an IPv4 or IPv6 address against public DNS blocklists, with a delisting link for each listing.
- `domain_blacklist_check` *(heavy)*: Checks a domain against public domain blocklists (Spamhaus DBL, SURBL, URIBL and others), with delisting links.
- `analyze_email_headers`: Analyzes raw email headers: SPF, DKIM, DMARC and ARC results, alignment, relay path with delays and TLS, signs of spoofing.
- `analyze_dmarc_report`: Summarizes a DMARC aggregate (RUA) XML report: sending sources, volumes, pass rates and alignment failures.
- `analyze_tlsrpt_report`: Summarizes an SMTP TLS report (RFC 8460): policies, successful and failed sessions, failure types.

### Web, TLS and certificates

- `ssl_certificate_check`: Connects over TLS: protocol and cipher, certificate details, chain completeness, trust, hostname match and a verdict.
- `hsts_check` *(medium)*: Grades the HSTS header (max-age, includeSubDomains, preload) and reports preload list status and eligibility.
- `http_headers_check` *(medium)*: Grades the HTTP security headers of a URL (CSP, HSTS, X-Frame-Options and others), with the redirect chain and timings.
- `redirect_check` *(heavy)*: Follows the redirect chain of up to 10 URLs: status code, type, Location and timing of each hop, with loop detection.
- `page_crawl_check` *(heavy)*: Fetches a page as Googlebot: status, size against the 2 MB limit, robots.txt, X-Robots-Tag, canonical, HTML analysis and crawl-budget factors.
- `csr_parse` *(medium)*: Decodes a PEM certificate signing request: subject, SANs, key, signature and known weak keys (ROCA, Debian).
- `vmc_parse`: Analyzes a BIMI VMC or CMC certificate (PEM or URL): compliance findings, chain, validity dates, mark type and embedded logo.
- `bimi_logo_lookup`: Downloads a BIMI logo and checks it against the SVG Tiny Portable/Secure requirements, with HTTP delivery details.

### Registration data

- `domain_whois`: Registration data of a domain from RDAP (WHOIS fallback): registrar, dates, status codes, transfer lock, name servers.
- `ip_whois` *(heavy)*: Registration data of an IP address from RDAP and WHOIS: network range, organization, ASN, country and abuse contact.

## Limits and privacy

- **Usage limits.** Anonymous use is limited per connection or, failing that, per network address (the address of a hosted assistant such as Claude or ChatGPT is shared by its users): every 10 minutes, 30 calls, of which at most 8 medium or heavy checks and at most 4 heavy ones.
- **What is sent.** Each call sends CaptainDNS the domains, IP addresses, URLs, records, headers or reports you ask the assistant to check.
- **Private keys.** Never paste a private key or another secret in a conversation: a key shared that way should be treated as compromised and replaced. To check a live certificate, give its host name instead.
- **Retention.** Calls are logged for up to 30 days to prevent abuse, then deleted automatically, except for an incident or a legal obligation.

The [privacy policy](https://www.captaindns.com/en/privacy-policy) describes how CaptainDNS handles personal data.

## Links

- [CaptainDNS MCP server page](https://www.captaindns.com/en/mcp): install steps, examples with real tool output, FAQ.
- [Official MCP Registry entry](https://registry.modelcontextprotocol.io/v0.1/servers?search=com.captaindns/mcp) (`com.captaindns/mcp`), described by [`server.json`](server.json).
- [CaptainDNS plugin for Claude](https://github.com/ledocdoc/captaindns-claude-plugin): the same server plus skills, open source.

## License

MIT, see [LICENSE](LICENSE).
