---
# Attaches the drafts after it knows their ids.
type: tool_order
before: mcp__plugin_bolta-social-media_bolta__bulk-create-posts
after:
  tool: mcp__plugin_bolta-social-media_bolta__update-content-campaign
  input_match: '"post_ids"'
---
