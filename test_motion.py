"""motion quick check: the CLI and beats.py parse, and `motion --help` runs. The full render smoke is test/smoke.sh
(renders a 1 s film with Chromium and ffmpeg). Run: python3 -m unittest discover -s . -p 'test_*.py'"""
import os, shutil, subprocess, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
CLI = os.path.join(HERE, "bin", "motion.mjs")


class T(unittest.TestCase):
    def test_beats_compiles(self):
        f = os.path.join(HERE, "bin", "beats.py")
        compile(open(f, encoding="utf-8").read(), f, "exec")  # syntax only; never imports librosa

    @unittest.skipUnless(shutil.which("node"), "node not on PATH")
    def test_cli_parses_and_helps(self):
        self.assertEqual(subprocess.run(["node", "--check", CLI]).returncode, 0)
        p = subprocess.run(["node", CLI, "--help"], capture_output=True, text=True, timeout=60)
        self.assertEqual(p.returncode, 0, p.stderr[-2000:])
        self.assertIn("render", p.stdout)


if __name__ == "__main__":
    unittest.main()
