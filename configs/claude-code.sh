#!/bin/sh
# Add the CaptainDNS MCP server to Claude Code.
# Add --scope user to use the server in every project.
claude mcp add --transport http captaindns https://mcp.captaindns.com/mcp
