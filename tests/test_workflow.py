#!/usr/bin/env python3
"""Unit tests for workflow.py directory selection, dry-run, and CLI help."""

from __future__ import annotations

import io
import sys
import unittest
from contextlib import redirect_stdout
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

import workflow  # noqa: E402


class WorkflowCliTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.catalog = workflow.load_catalog(ROOT / "workflow.toml", ROOT)

    def test_help_lists_required_commands(self) -> None:
        parser = workflow.build_parser()
        help_text = parser.format_help()
        for command in ("build", "codemd", "release", "nanopb", "proto", "utils", "docs"):
            self.assertIn(command, help_text)
        self.assertIn("--dry-run", help_text)
        self.assertIn("--keep-going", help_text)

        buffer = io.StringIO()
        with redirect_stdout(buffer):
            code = workflow.main(["build", "--dry-run", "01_blinker"])
        self.assertEqual(code, 0)
        self.assertIn("=== build 01_blinker", buffer.getvalue())

    def test_default_build_list_includes_toolkit_and_nanopb_apps(self) -> None:
        names = workflow.default_names(self.catalog, "build")
        self.assertEqual(names[0], "00_common")
        self.assertEqual(names[1], "00_toolkit")
        self.assertIn("08_blog", names)
        self.assertIn("11_sdcard", names)
        self.assertNotIn("14_audio", names)
        self.assertNotIn("attic/12_spiproj", names)

    def test_resolve_directory_names(self) -> None:
        self.assertEqual(
            workflow.resolve_names(self.catalog, ["01_blinker", "Prj/08_blog"]),
            ["01_blinker", "08_blog"],
        )
        self.assertEqual(
            workflow.resolve_names(self.catalog, ["98_Utils/03_logger"]),
            ["98_Utils/03_logger"],
        )

    def test_unknown_directory_raises(self) -> None:
        with self.assertRaises(workflow.WorkflowError):
            workflow.resolve_names(self.catalog, ["does_not_exist"])

    def test_build_expands_toolkit_and_nanopb_deps(self) -> None:
        names = workflow.selected_names(
            self.catalog,
            "build",
            ["11_sdcard"],
            workflow.Options(),
        )
        self.assertEqual(names[0], "00_common")
        self.assertEqual(names[1], "00_toolkit")
        self.assertIn("10_light", names)
        self.assertEqual(names[-1], "11_sdcard")
        self.assertLess(names.index("10_light"), names.index("11_sdcard"))

    def test_skip_deps_keeps_requested_order(self) -> None:
        names = workflow.selected_names(
            self.catalog,
            "build",
            ["08_blog", "01_blinker"],
            workflow.Options(skip_deps=True),
        )
        self.assertEqual(names, ["08_blog", "01_blinker"])

    def test_nanopb_selection_filters_to_proto_projects(self) -> None:
        names = workflow.selected_names(
            self.catalog,
            "nanopb",
            ["11_sdcard"],
            workflow.Options(),
        )
        self.assertEqual(names, ["10_light"])

    def test_utils_include_std_and_nanopb_sources(self) -> None:
        names = workflow.selected_names(
            self.catalog,
            "utils",
            ["98_Utils/08_blog"],
            workflow.Options(),
        )
        self.assertIn("00_common", names)
        self.assertIn("00_std", names)
        self.assertLess(names.index("00_common"), names.index("00_std"))
        self.assertNotIn("08_blog", names)
        self.assertEqual(names[-1], "98_Utils/08_blog")

    def test_dry_run_build_prints_alr_and_nanopb(self) -> None:
        buffer = io.StringIO()
        with redirect_stdout(buffer):
            code = workflow.main(["--dry-run", "build", "08_blog"])
        output = buffer.getvalue()
        self.assertEqual(code, 0)
        self.assertIn("=== build 00_common", output)
        self.assertIn("=== build 00_toolkit", output)
        self.assertIn("=== build 08_blog", output)
        self.assertIn("alr -n build", output)
        self.assertIn("--nanopb_out=", output)
        self.assertIn("blog.proto", output)
        self.assertIn("updtime.proto", output)

    def test_dry_run_codemd_and_release(self) -> None:
        buffer = io.StringIO()
        with redirect_stdout(buffer):
            code = workflow.main(["--dry-run", "codemd", "01_blinker"])
        self.assertEqual(code, 0)
        self.assertIn("codemd -D.codemd", buffer.getvalue())

        buffer = io.StringIO()
        with redirect_stdout(buffer):
            code = workflow.main(["--dry-run", "release", "01_blinker"])
        output = buffer.getvalue()
        self.assertEqual(code, 0)
        self.assertIn("=== build 01_blinker", output)
        self.assertIn("arm-eabi-objcopy", output)
        self.assertIn("collect release artifacts", output)

    def test_env_exports_nanopbdir(self) -> None:
        buffer = io.StringIO()
        with redirect_stdout(buffer):
            code = workflow.main(["env"])
        self.assertEqual(code, 0)
        self.assertIn("NANOPBDIR=", buffer.getvalue())
        self.assertIn("TOOLKIT=", buffer.getvalue())
        self.assertIn("COMMON=", buffer.getvalue())

    def test_committed_nanopb_outputs_are_present(self) -> None:
        for name in ("00_common", "08_blog", "09_i2c", "10_light"):
            self.assertTrue(workflow.nanopb_outputs_present(self.catalog.get(name)))

    def test_list_command(self) -> None:
        buffer = io.StringIO()
        with redirect_stdout(buffer):
            code = workflow.main(["list", "00_toolkit", "08_blog"])
        output = buffer.getvalue()
        self.assertEqual(code, 0)
        self.assertIn("00_toolkit", output)
        self.assertIn("nanopb", output)

    def test_proto_command_is_independent_and_selects_common(self) -> None:
        names = workflow.selected_names(
            self.catalog,
            "proto",
            [],
            workflow.Options(),
        )
        self.assertEqual(names, ["00_common"])
        self.assertEqual(
            workflow.resolve_names(self.catalog, ["updtime"]),
            ["00_common"],
        )

        buffer = io.StringIO()
        with redirect_stdout(buffer):
            code = workflow.main(["--dry-run", "proto"])
        output = buffer.getvalue()
        self.assertEqual(code, 0)
        self.assertIn("=== proto 00_common", output)
        self.assertIn("updtime.proto", output)
        self.assertIn("--nanopb_out=", output)
        self.assertNotIn("alr -n build", output)

    def test_common_tree_has_no_gpr(self) -> None:
        common = ROOT / "Prj" / "00_common"
        self.assertTrue((common / "src" / "hex.ads").is_file())
        self.assertTrue((common / "src" / "hex.adb").is_file())
        self.assertTrue((common / "proto" / "updtime.proto").is_file())
        self.assertFalse(any(common.glob("*.gpr")))
        self.assertFalse((ROOT / "Prj" / "00_toolkit" / "src" / "hex.ads").exists())
        self.assertFalse((ROOT / "Prj" / "00_std" / "src" / "hex.ads").exists())


if __name__ == "__main__":
    unittest.main()
