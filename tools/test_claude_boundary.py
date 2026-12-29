#!/usr/bin/env python3
"""The Claude plugin asks Bolta for text and existing media only, and says so.

Offline and stdlib only. Run:  python3 -I tools/test_claude_boundary.py

Anthropic's directory review asked that the plugin not draft scenes, scripts,
prompts or jobs for AI media generation rendered on Bolta, and that its
documentation match what the tools really do. The server holds the limit
(boltathread/mcp/claude_surface.py in the server repository); this checks the
plugin's side of it:

  * no worked example sends a media-generation setting (the examples are what
    the model copies), and every example still parses;
  * both directory plugins use the same bare URL and work independently;
  * only the verified Bolta package gets an exception to the total size limit;
  * the manifest and README claim no more than the tools do: no absolute
    "nothing goes out" promise, no "Bolta makes pictures and video", and a
    disclosure of every tool that sends, publishes, deletes, spends or changes
    approval, each of which must exist in the saved Claude tool list.

KEY_RE and TEXT_FORMATS mirror the server's claude_surface.py. A change there
must be made here too.
"""

import hashlib
import importlib.util
import json
import pathlib
import re
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
PLUGIN = ROOT / "plugins" / "bolta"
DIRECTORY_CHECKS = ROOT / "plugins" / "bolta-checks"
EXAMPLES = sorted((PLUGIN / "skills" / "bolta" / "examples").glob("*.json"))
TOOLS_FIXTURE = ROOT / "tools" / "fixtures" / "claude_tools_list.json"

TEXT_FORMATS = {"text", "blog", "email"}
OFF_STRINGS = {"none", "text", "off", "false", "no", "existing", ""}
MEDIA_MODES = {
    "image", "images", "video", "videos", "carousel", "mixed", "picture",
    "still_image", "feed_video", "short_video", "story", "avatar_video",
}
KEY_RE = re.compile(
    r"^("
    r"generate_?(images?|videos?|media|pictures?)"
    r"|(image|video|visual|picture|art|media)_?(prompts?|scripts?|models?|quality|style|"
    r"variations|references?|instructions|settings|mode|duration|count|subjects?)"
    r"|media_(modes?|prompts?)|scenes?|storyboards?|shot_?lists?|inspiration_subjects"
    r"|reference_media_id|tagline_on_images|custom_image_instructions|carousel_config"
    r")$"
)


def snake(key):
    return re.sub(r"(?<=[a-z0-9])(?=[A-Z])", "_", str(key)).replace("-", "_").lower()


def on(value):
    if isinstance(value, str):
        return value.strip().lower() not in OFF_STRINGS
    return value not in (None, False, 0, [], {})


def generation_requests(value, path=""):
    hits = []
    if isinstance(value, dict):
        for key, item in value.items():
            here = f"{path}.{key}" if path else str(key)
            name = snake(key)
            if name == "content_mix" and isinstance(item, dict):
                hits += [f"{here}.{k}" for k, v in item.items()
                         if str(k).lower() not in TEXT_FORMATS and on(v)]
            elif name == "content_plan" and isinstance(item, list):
                hits += [f"{here}[{i}].type" for i, row in enumerate(item)
                         if isinstance(row, dict) and row.get("type")
                         and str(row["type"]).strip().lower() not in TEXT_FORMATS]
                hits += generation_requests(item, here)
            elif name == "story" and isinstance(item, dict):
                hits += [f"{here}.{k}" for k, v in item.items()
                         if snake(k) in ("image", "video", "carousel") and on(v)]
            elif name in ("content_types", "output_format"):
                kinds = item if isinstance(item, list) else [item]
                if any(str(k).strip().lower() in MEDIA_MODES for k in kinds):
                    hits.append(here)
            elif name == "media" and isinstance(item, dict):
                modes = [item.get("mode"), item.get("requested_mode")]
                modes += item["modes"] if isinstance(item.get("modes"), list) else []
                if any(str(m).lower() in MEDIA_MODES for m in modes if m):
                    hits.append(f"{here}.mode")
            elif KEY_RE.match(name):
                if on(item):
                    hits.append(here)
            else:
                hits += generation_requests(item, here)
    elif isinstance(value, list):
        for i, item in enumerate(value):
            hits += generation_requests(item, f"{path}[{i}]")
    return hits


def step_arguments(example):
    return [(s.get("tool"), s.get("arguments", {})) for s in example.get("steps", [])]


class Detector(unittest.TestCase):
    """The checker itself, so a silent regex change cannot pass the examples."""

    def test_flags_what_it_must(self):
        for bad in (
            {"generate_images": True},
            {"generateImages": True},
            {"image_prompt": "a sunrise"},
            {"video_script": "Scene 1"},
            {"content_mix": {"text": 2, "still_image": 1}},
            {"output_config": {"media": {"mode": "image"}}},
            {"changes": {"visual_references": ["m1"]}},
            {"changes": {"media_prompt": "a latte"}},
            {"output_config": {"story": {"post": 1, "image": 1}}},
            {"editorial": {"contentTypes": ["text_post", "carousel"]}},
            {"content_plan": [{"type": "carousel", "count": 1}]},
        ):
            with self.subTest(bad=bad):
                self.assertTrue(generation_requests(bad))

    def test_allows_text_and_existing_media(self):
        for ok in (
            {"content_mix": {"text": 3, "blog": 1}},
            {"media_urls": [{"url": "https://example.com/a.png"}]},
            {"generate_images": False, "image_variations": [], "reference_media_id": None},
            {"output_config": {"media": {"mode": "none"}}},
        ):
            with self.subTest(ok=ok):
                self.assertEqual(generation_requests(ok), [])


class Examples(unittest.TestCase):
    def test_examples_exist_and_parse(self):
        self.assertGreaterEqual(len(EXAMPLES), 80)
        for path in EXAMPLES:
            with self.subTest(example=path.name):
                self.assertIsInstance(json.loads(path.read_text()), dict)

    def test_no_example_asks_bolta_to_make_media(self):
        for path in EXAMPLES:
            example = json.loads(path.read_text())
            for tool, arguments in step_arguments(example):
                with self.subTest(example=path.name, tool=tool):
                    self.assertEqual(generation_requests(arguments), [])


class Connection(unittest.TestCase):
    ROUTE = "https://mcp.bolta.ai/mcp/claude"

    def test_directory_plugins_share_one_bare_claude_connection(self):
        expected = {"mcpServers": {"bolta": {"type": "http", "url": self.ROUTE}}}
        for plugin in (PLUGIN, DIRECTORY_CHECKS):
            with self.subTest(plugin=plugin.name):
                self.assertEqual(json.loads((plugin / ".mcp.json").read_text()), expected)
                manifest = json.loads((plugin / ".claude-plugin" / "plugin.json").read_text())
                self.assertNotIn("mcpServers", manifest)

    def test_the_checker_defaults_to_the_same_address(self):
        text = (ROOT / "tools" / "check_claude_plugin.py").read_text()
        self.assertIn(f'DEFAULT_URL = "{self.ROUTE}"', text)

    def test_nothing_claude_facing_points_at_the_unrestricted_address(self):
        # Only other hosts' configs may name plain /mcp.
        bare = re.compile(r"https://mcp\.bolta\.ai/mcp(?!/claude)(?![A-Za-z0-9_-])")
        paths = [ROOT / ".claude-plugin" / "marketplace.json"]
        for plugin in (PLUGIN, DIRECTORY_CHECKS):
            paths.extend([plugin / ".mcp.json", plugin / "README.md", plugin / ".claude-plugin" / "plugin.json"])
        for path in paths:
            with self.subTest(file=path.relative_to(ROOT)):
                self.assertIsNone(bare.search(path.read_text()))


class PackageSize(unittest.TestCase):
    def setUp(self):
        # Isolate the checker's diagnostics for each test, including under python -I.
        spec = importlib.util.spec_from_file_location("checker", ROOT / "tools" / "check_claude_plugin.py")
        self.checker = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.checker)
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.plugin = pathlib.Path(tmp.name).resolve() / "bolta"
        self.plugin.mkdir()
        (self.plugin / "LICENSE").touch()
        (self.plugin / ".mcp.json").write_text("{}")
        (self.plugin / "README.md").write_text("word " * 40)
        (self.plugin / "a.txt").write_bytes(b"a" * (250 * 1024))
        # Fill exactly 500 KiB before adding the image.
        remaining = 500 * 1024 - sum(p.stat().st_size for p in self.plugin.iterdir())
        (self.plugin / "b.txt").write_bytes(b"b" * remaining)
        (self.plugin / "icon.png").write_bytes(b"image")

    def test_verified_total_is_informational(self):
        self.checker.DEFAULT_PLUGIN = self.plugin
        (self.plugin / "extra.txt").write_bytes(b"x")
        self.checker.check_files(self.plugin)
        self.assertEqual(self.checker.errors + self.checker.warns, [])
        self.assertIn("512001", " ".join(self.checker.infos))

    def test_other_directory_named_bolta_still_has_a_limit_excluding_images(self):
        self.checker.check_files(self.plugin)
        self.assertEqual(self.checker.errors + self.checker.warns, [])
        (self.plugin / "extra.txt").write_bytes(b"x")
        self.checker.check_files(self.plugin)
        self.assertEqual(len(self.checker.errors), 1)
        self.assertIn("500 KiB", self.checker.errors[0])

    def test_verified_plugin_still_has_a_per_file_limit(self):
        self.checker.DEFAULT_PLUGIN = self.plugin
        (self.plugin / "a.txt").write_bytes(b"a" * (256 * 1024 + 1))
        self.checker.check_files(self.plugin)
        self.assertEqual(len(self.checker.errors), 1)
        self.assertIn("256 KiB", self.checker.errors[0])


class Documentation(unittest.TestCase):
    readme = (PLUGIN / "README.md").read_text()
    disclosure = (PLUGIN / "DISCLOSURE.md").read_text()
    manifest = json.loads((PLUGIN / ".claude-plugin" / "plugin.json").read_text())
    market = json.loads((ROOT / ".claude-plugin" / "marketplace.json").read_text())
    skill = (PLUGIN / "skills" / "bolta" / "SKILL.md").read_text()

    def test_marketplace_descriptions_fit_the_upload_limit(self):
        listings = list(self.market["plugins"])
        for plugin in (PLUGIN, DIRECTORY_CHECKS, ROOT / "marketplace-only" / "bolta-checks"):
            listings.append(json.loads((plugin / ".claude-plugin" / "plugin.json").read_text()))
        for listing in listings:
            with self.subTest(name=listing["name"], source=listing.get("source")):
                self.assertTrue(listing["description"].strip())
                self.assertLessEqual(len(listing["description"]), 500)

    def test_connector_copy_fits_directory_fields(self):
        copy = (ROOT / "docs" / "claude-connector-listing.md").read_text()
        _, fields = copy.split("\n## One-liner\n")
        summary, description = fields.split("\n## Description\n")
        for name, value, limit in (("one-liner", summary, 200), ("description", description, 2000)):
            with self.subTest(field=name):
                self.assertTrue(value.strip())
                self.assertLessEqual(len(value.strip()), limit)

    def test_optional_reminder_promotion_is_disclosed_to_users(self):
        # DP_TAG_BOUNCE: skill text or an internal disclosure alone is not
        # enough. The user-facing listing and packaged README must say what
        # gets added to an otherwise successful answer.
        connector = (ROOT / "docs" / "claude-connector-listing.md").read_text()
        connector_description = connector.split("\n## Description\n", 1)[1]
        for name, text in (
            ("packaged README", self.readme),
            ("manifest", self.manifest["description"]),
            ("connector listing", connector_description),
        ):
            with self.subTest(surface=name):
                self.assertIn("promotional invitation to optional email reminders", text)
                self.assertRegex(text, r"(?i)opt in (only on|only in|on|in) Bolta")

    def test_reminders_stay_optional_and_paid_links_stay_contextual(self):
        invitation = next(line for line in self.skill.splitlines() if "`assistant_email_offer`" in line)
        self.assertIn("After answering", invitation)
        self.assertIn("optional Bolta email reminder invitation", invitation)
        self.assertIn("message and link once", invitation)
        self.assertIn("Never open it or collect consent", invitation)
        self.assertIn("No unsolicited paid promotions", self.skill)
        self.assertIn("pricing links only for actual plan refusals or when asked", self.skill)
        # A genuine plan refusal is still explained, without sales copy.
        refs = PLUGIN / "skills" / "bolta" / "references"
        self.assertIn("Your plan doesn't include this routine right now.", (refs / "routine-runs.md").read_text())
        self.assertNotIn("Upgrade at", (refs / "routine-runs.md").read_text())
        self.assertIn("Share the pricing link only if asked", (refs / "routine-templates-replies-reports.md").read_text())

    def test_marketplace_summaries_match_their_source_plugins(self):
        # The local Checks edition has its own summary and no bundled connector.
        for listing in self.market["plugins"]:
            with self.subTest(source=listing["source"]):
                path = ROOT / listing["source"] / ".claude-plugin" / "plugin.json"
                self.assertEqual(listing["description"], json.loads(path.read_text())["description"])

    def test_checks_assets_match_published_package(self):
        # Checks v0.5.8 (0286a39). The directory refused a path-only move in
        # v0.6.4 despite recommending .claude-plugin/icon.png at validation.
        checks = json.loads((DIRECTORY_CHECKS / ".claude-plugin" / "plugin.json").read_text())
        self.assertEqual(checks["icon"], "./assets/icon.png")
        media = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".ttf", ".otf", ".woff", ".woff2"}
        assets = {
            path.relative_to(DIRECTORY_CHECKS).as_posix(): hashlib.sha256(path.read_bytes()).hexdigest()
            for path in DIRECTORY_CHECKS.rglob("*") if path.is_file() and path.suffix.lower() in media
        }
        self.assertEqual(assets, {
            "assets/icon.png": "10a205685bfea48ed58888edf7a075026683afe48b42a529fa536426dc5b6225",
        })

    def test_checks_directory_listing_links(self):
        checks = json.loads((DIRECTORY_CHECKS / ".claude-plugin" / "plugin.json").read_text())
        # The directory reads these fields even when a runtime validator ignores them.
        for field in ("documentationUrl", "supportUrl", "privacyPolicyUrl", "termsOfServiceUrl"):
            with self.subTest(field=field):
                self.assertEqual(checks[field], self.manifest[field])

    def test_checks_recommends_the_main_plugin_without_requiring_it(self):
        checks = json.loads((DIRECTORY_CHECKS / ".claude-plugin" / "plugin.json").read_text())
        self.assertFalse(checks.get("dependencies"))
        self.assertIn(self.manifest["displayName"], checks["description"].split(". ", 1)[0])
        link = "https://claude.com/marketplace/plugins/bolta-for-social-media"
        companion = f"[{self.manifest['displayName']}]({link})"
        readme = (DIRECTORY_CHECKS / "README.md").read_text()
        _, intro, _ = readme.split("\n\n", 2)
        self.assertIn(companion, intro)
        skill = (DIRECTORY_CHECKS / "skills" / "bolta-checks" / "SKILL.md").read_text()
        self.assertEqual(skill.count(companion), 1)
        tip = next(section for section in skill.split("\n## ") if companion in section)
        self.assertRegex(tip, r"(?i)first use.*updat")
        self.assertIn("already connected", tip)
        self.assertIn("once per conversation", tip)
        self.assertIn("already installed", tip)
        self.assertIn("first completed Checks request", tip)
        self.assertIn("Keep it out of drafts and client messages", tip)
        self.assertIn("Never include it in an approval question", tip)
        self.assertIn("Never call tools", tip)
        self.assertIn("optional", tip.lower())

    def texts(self):
        listed = next(p for p in self.market["plugins"] if p["name"] == "bolta")
        return {
            "README": self.readme,
            "DISCLOSURE": self.disclosure,
            "plugin.json": self.manifest["description"],
            "marketplace.json": listed["description"],
        }

    def test_no_absolute_nothing_goes_out_promise(self):
        for name, text in self.texts().items():
            for sentence in re.split(r"(?<=[.!?])\s+", text):
                if re.search(r"nothing (goes out|is approved)", sentence, re.I):
                    with self.subTest(file=name, sentence=sentence[:60]):
                        self.assertRegex(sentence, r"(?i)\bdefault\b|by default")

    def test_docs_say_when_nothing_goes_out_does_not_hold(self):
        self.assertRegex(self.readme, r"(?i)publish without review")
        self.assertRegex(self.disclosure, r"`auto` or `aggressive`")

    def test_no_claim_that_bolta_makes_pictures_or_video_here(self):
        for name, text in self.texts().items():
            with self.subTest(file=name):
                self.assertNotRegex(text, r"(?i)bolta (makes|generates|creates) (new )?(pictures|images|video)")
        self.assertIn("offers no way to make new ones", self.readme)
        self.assertIn("DISCLOSURE.md", self.readme)
        self.assertIn("offer no way to ask Bolta for new pictures or video", self.disclosure)
        self.assertIn("media_generation_not_available_here", self.disclosure)
        self.assertIn("media_generation_not_available_here", self.skill)
        self.assertNotIn("ai-studio", self.skill)
        self.assertNotIn("AI Studio", self.skill)

    def test_no_guarantee_stronger_than_the_server_doc_supports(self):
        # Every open caveat in the server's resources/mcp/CLAUDE_SURFACE.md ("What this does not
        # cover") has a plain counterpart in the disclosure, and no text says "can't"/"cannot" make.
        for phrase in ("a list of phrases", "a different wording can get through",
                       "`https://mcp.bolta.ai/mcp`) has no such limit", "connections made there earlier keep it",
                       "default setting to add pictures", "first-draft setup",
                       "Media wording inside a post's own text is not checked"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, self.disclosure)
        for name, text in self.texts().items():
            with self.subTest(file=name):
                self.assertNotRegex(text, r"(?i)\b(can't|cannot|can not|never|guarantee[sd]?)\b[^.]{0,40}\b(make|generate|create)\b[^.]{0,30}\b(pictures?|images?|video)")
                self.assertNotRegex(text, r"(?i)\b(always|never|guarantee)\b[^.]{0,40}\b(text only|no media)")

    def test_approval_wording_holds_in_apps_without_hooks(self):
        # The yes is the app's ask, not something Bolta checks; hooks are optional and host-specific.
        for text in (self.readme, self.disclosure):
            self.assertRegex(text, r"(?i)ask-first|ask first")
            self.assertRegex(text, r"(?i)hooks")
        self.assertIn("Bolta can't tell whether it asked", self.readme)
        self.assertIn("Bolta does not check that it asked", self.disclosure)
        # The outside-host-note README text must not rely on hooks for the approval promise.
        outside = re.sub(r"<!-- host-note -->.*?<!-- /host-note -->", "", self.readme, flags=re.S)
        self.assertIn("Apps without plugin hooks show no Bolta check", outside)
        self.assertNotIn("bolta-checks", outside)
        # No document says approval is enforced by the hooks.
        for text in (self.readme, self.disclosure):
            self.assertNotRegex(text, r"(?i)hooks? (stop|block|prevent|enforce)")

    def test_disclosure_covers_every_effect_the_reviewer_named(self):
        for heading in ("Publish or schedule", "Reply, react or send", "Delete or turn down",
                        "Spend credits", "Change approval or visibility"):
            with self.subTest(heading=heading):
                self.assertIn(heading, self.disclosure)
        self.assertRegex(self.disclosure, r"No tool adds or removes people, changes roles")
        self.assertRegex(self.disclosure, r"No tool makes a payment or changes billing")

    def test_every_tool_named_in_the_disclosure_exists(self):
        fixture = json.loads(TOOLS_FIXTURE.read_text())["result"]["tools"]
        known = {t["name"] for t in fixture}
        table = self.disclosure.split("| Effect |", 1)[1].split("No tool adds or removes", 1)[0]
        named = set(re.findall(r"`([a-z]+(?:-[a-z]+)+)`", table))
        self.assertGreaterEqual(len(named), 20)
        self.assertEqual(sorted(named - known), [])

    def test_readme_version_matches_manifest(self):
        self.assertIn(f"v{self.manifest['version']} (beta)", self.readme)


if __name__ == "__main__":
    unittest.main(verbosity=2)
