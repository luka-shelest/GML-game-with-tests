import json
import os
import platform
import shutil
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


def locate_results_json(target_path: Path) -> Path:
    """Locate results.json in tests/reports or GameMaker's sandbox save folder."""
    if target_path.exists():
        return target_path

    system = platform.system()
    candidates = []
    if system == "Windows":
        local_app_data = os.environ.get("LOCALAPPDATA", "")
        if local_app_data:
            candidates.append(Path(local_app_data) / "Grave" / "results.json")
    elif system == "Darwin":
        candidates.append(Path.home() / "Library" / "Application Support" / "Grave" / "results.json")
    else:  # Linux
        candidates.append(Path.home() / ".config" / "Grave" / "results.json")

    for candidate in candidates:
        if candidate.exists():
            target_path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(candidate, target_path)
            print(f"[INFO] Copied results.json from GameMaker sandbox: {candidate}")
            return target_path

    raise FileNotFoundError(
        "results.json not found. Run the game in GameMaker and press F9 first, "
        f"or place results.json into {target_path}."
    )


def build_charts(data: dict, charts_dir: Path) -> None:
    """Generate three analytical charts from GML test execution & telemetry data."""
    charts_dir.mkdir(parents=True, exist_ok=True)
    plt.style.use("seaborn-v0_8-whitegrid")

    # 1. Test Execution Status & Duration Chart
    cases = data["cases"]
    ids = [c["id"] for c in cases]
    durations = [c["duration_ms"] for c in cases]
    colors = ["#2e7d32" if c["status"] == "PASS" else "#c62828" for c in cases]

    fig, ax = plt.subplots(figsize=(9, 4.5), dpi=150)
    bars = ax.barh(ids[::-1], durations[::-1], color=colors[::-1], edgecolor="#1b1b1b", height=0.6)
    ax.set_xlabel("Execution Time (ms)", fontsize=10, fontweight="bold")
    ax.set_title("Automated Test Execution Time & Status by Test Case", fontsize=12, fontweight="bold", pad=12)
    for bar, status in zip(bars, [c["status"] for c in cases][::-1]):
        w = bar.get_width()
        ax.text(w + max(durations) * 0.02, bar.get_y() + bar.get_height() / 2,
                f"{w:.2f} ms ({status})", va="center", fontsize=8.5, fontweight="bold")
    ax.set_xlim(0, max(durations) * 1.32 if durations else 1.0)
    plt.tight_layout()
    plt.savefig(charts_dir / "test_results_summary.png")
    plt.close(fig)

    # 2. Player Progression & Stat Scaling Chart
    prog = data["telemetry"]["progression"]
    levels = [p["level"] for p in prog]
    max_hp = [p["max_hp"] for p in prog]
    strength = [p["strength"] for p in prog]
    max_xp = [p["max_xp"] for p in prog]

    fig, ax1 = plt.subplots(figsize=(8.5, 4.5), dpi=150)
    ax1.plot(levels, max_hp, marker="o", linewidth=2.2, color="#1565c0", label="Max HP / Strength")
    ax1.set_xlabel("Player Level", fontsize=10, fontweight="bold")
    ax1.set_ylabel("Max HP & Strength", fontsize=10, fontweight="bold", color="#1565c0")
    ax1.tick_params(axis="y", labelcolor="#1565c0")
    ax1.set_xticks(levels)

    ax2 = ax1.twinx()
    ax2.bar(levels, max_xp, alpha=0.28, color="#ef6c00", width=0.45, label="XP Required for Next Level")
    ax2.set_ylabel("XP Threshold (Exponential Scaling)", fontsize=10, fontweight="bold", color="#ef6c00")
    ax2.tick_params(axis="y", labelcolor="#ef6c00")

    ax1.set_title("Player Progression Balance: Combat Stats vs. XP Threshold", fontsize=12, fontweight="bold", pad=12)
    fig.tight_layout()
    plt.savefig(charts_dir / "progression_balance.png")
    plt.close(fig)

    # 3. Enemy Spawner Difficulty Scaling & Cap Chart
    spawner = data["telemetry"]["spawner"]
    kills = [s["kills"] for s in spawner]
    raw_target = [s["raw_target"] for s in spawner]
    capped = [s["capped_enemies"] for s in spawner]

    fig, ax = plt.subplots(figsize=(8.5, 4.5), dpi=150)
    ax.plot(kills, raw_target, linestyle="--", linewidth=2, color="#757575", label="Uncapped Target (kills / 4)")
    ax.step(kills, capped, where="post", linewidth=2.5, color="#6a1b9a", label="Actual Capped Enemies (max 6)")
    ax.axhline(6, color="#c62828", linestyle=":", linewidth=1.5, label="Hard Spawner Cap (6 enemies)")
    ax.set_xlabel("Player Kills", fontsize=10, fontweight="bold")
    ax.set_ylabel("Active Enemy Count", fontsize=10, fontweight="bold")
    ax.set_title("Enemy Spawner Scaling & Active Entity Cap Verification", fontsize=12, fontweight="bold", pad=12)
    ax.legend(loc="upper left", frameon=True)
    plt.tight_layout()
    plt.savefig(charts_dir / "spawner_scaling.png")
    plt.close(fig)


def write_markdown_report(data: dict, report_path: Path) -> None:
    """Generate a structured Markdown QA report with embedded chart references."""
    s = data["summary"]
    lines = [
        f"# Automated QA Test Report — {data['project']}",
        "",
        "## Execution Summary",
        "",
        "| Metric | Value |",
        "| :--- | :--- |",
        f"| **Engine / Runtime** | {data['engine']} |",
        f"| **Execution Timestamp** | {data['run_timestamp']} |",
        f"| **Total Test Cases** | {s['total']} |",
        f"| **Passed / Failed** | {s['passed']} Passed / {s['failed']} Failed |",
        f"| **Pass Rate** | **{s['pass_rate']:.1f}%** |",
        f"| **Total Suite Duration** | {data['total_duration_ms']:.2f} ms |",
        "",
        "## Test Case Results",
        "",
        "| ID | Test Case | Category | Status | Duration (ms) | Verification Details |",
        "| :--- | :--- | :--- | :---: | :---: | :--- |",
    ]

    for c in data["cases"]:
        badge = "PASS" if c["status"] == "PASS" else "**FAIL**"
        lines.append(
            f"| {c['id']} | {c['name']} | {c['category']} | {badge} | {c['duration_ms']:.2f} | {c['details']} |"
        )

    lines.extend([
        "",
        "## Visual Metrics & Telemetry",
        "",
        "### 1. Test Execution Time & Pass/Fail Distribution",
        "![Test Results Summary](charts/test_results_summary.png)",
        "",
        "### 2. Level-Up Progression & Stat Scaling",
        "![Progression Balance](charts/progression_balance.png)",
        "",
        "### 3. Dynamic Enemy Spawner Cap Verification",
        "![Spawner Scaling](charts/spawner_scaling.png)",
        "",
        "## Defect Log Highlights",
        "",
        "* **BUG-01 (Fixed):** In `o_experience/Collision_o_skeleton.gml`, leveling up originally used `hp += max_hp` instead of `hp = max_hp`, causing the HUD health bar to overflow past `198 px`. Verified fixed in `TC-07` and `TC-09`.",
        "* **BUG-02 (Documented Boundary Defect):** In `o_enemy_parent/Step_2.gml`, enemy death triggers on `if hp < 0` rather than `if hp <= 0`, whereas `o_hitbox/Collision_o_lifeform.gml` awards kills at `other.hp <= 0`. Exact lethal damage (`hp == 0`) increments `kills` without spawning `o_experience` orbs.",
    ])

    report_path.write_text("\n".join(lines), encoding="utf-8")


def main() -> None:
    base_dir = Path(__file__).resolve().parent
    reports_dir = base_dir / "reports"
    charts_dir = reports_dir / "charts"
    results_file = locate_results_json(reports_dir / "results.json")

    with results_file.open("r", encoding="utf-8") as f:
        data = json.load(f)

    build_charts(data, charts_dir)
    report_path = reports_dir / "test_report.md"
    write_markdown_report(data, report_path)
    print(f"[SUCCESS] Generated charts in {charts_dir}")
    print(f"[SUCCESS] Generated Markdown report at {report_path}")


if __name__ == "__main__":
    main()