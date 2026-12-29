import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]


class StaticContracts(unittest.TestCase):
    def test_required_files(self):
        for rel in [
            ".gitignore", ".dockerignore", ".env.example", "compose.yaml",
            "README.md", "postgres/Dockerfile", "postgres/entrypoint.sh",
            "postgres/extensions.tsv", "pgbadger/Dockerfile",
            "pgbadger/entrypoint.sh", "pgbadger/nginx.conf", "pgtune/Dockerfile",
            "pgadmin/servers.json", "scripts/ci/smoke.sh", "scripts/check-docker-images.sh",
            ".github/workflows/ci.yml", "docs/extensions-report.md",
        ]:
            self.assertTrue((ROOT / rel).is_file(), rel)

    def test_no_build_sections_or_local_docker_commands_in_tests(self):
        compose = (ROOT / "compose.yaml").read_text(encoding="utf-8")
        self.assertNotIn("build:", compose)
        self.assertIn("no-new-privileges:true", compose)
        for p in (ROOT / "scripts/tests").glob("test_*.py"):
            if p == pathlib.Path(__file__).resolve():
                continue
            text = p.read_text(encoding="utf-8")
            self.assertNotIn("docker compose" + " up", text)
            self.assertNotIn("docker build" + " ", text)

    def test_images_pinned(self):
        compose = (ROOT / "compose.yaml").read_text(encoding="utf-8")
        for ref in [
            "ghcr.io/srj-bank-example/srj-postgres:18.7-1",
            "dpage/pgadmin4:9.20.0",
            "ghcr.io/srj-bank-example/srj-postgres-pgbadger:14.0",
            "ankane/pghero:v4.1.1",
            "powateam/powa-web:5.3.1",
            "ghcr.io/srj-bank-example/srj-postgres-pgtune:0.1.0-b84749183c8d",
            "ferretdb/ferretdb:2.7.0",
        ]:
            self.assertIn(ref, compose)
        self.assertNotIn("latest", compose)

    def test_manifest_rows_and_preload_order(self):
        lines = (ROOT / "postgres/extensions.tsv").read_text(encoding="utf-8").splitlines()
        self.assertEqual(lines[0].split("\t")[0], "extension")
        rows = [l.split("\t") for l in lines[1:] if l.strip() and not l.startswith("#")]
        self.assertTrue(rows)
        self.assertTrue(all(len(r) == 9 for r in rows))
        order = {r[1]: int(r[6]) for r in rows if r[1]}
        for a, b in [("citus", "timescaledb"), ("timescaledb", "pg_stat_statements"), ("pg_stat_statements", "pg_hint_plan"), ("pg_hint_plan", "auto_explain")]:
            self.assertLess(order[a], order[b], f"{a} < {b}")

    def test_no_secret_token_committed(self):
        for p in ROOT.rglob("*"):
            if p.is_file() and ".git" not in p.parts and "__pycache__" not in p.parts and p.suffix != ".pyc" and p.stat().st_size < 200000:
                text = p.read_text(encoding="utf-8", errors="ignore")
                self.assertNotIn("github" + "_pat_", text, str(p))
                self.assertNotIn("gh" + "p_", text, str(p))
                self.assertNotIn("jdkokie" + "14858", text, str(p))
