# Square & Circle — Post-S3 Report (Level + Awakening vs S2 Baseline)

- **Generated:** 2026-12-03 19:48:50
- **Schema:** Telemetry v2 (`schema_version == 2`)
- **Canonical Roles (`global.role_db`):** `0: Warrior`, `1: Tank`, `2: Assassin`, `3: Mage`, `4: Archer`, `5: Support` *(note: `vanguard_unity` is a Synergy ID, not a Role name)*
- **Total Runs Analyzed:** `500` | **Stuck Runs:** `2` | **Parse/Schema Errors:** `0`

## 1. Run Summary by Bot Mode (with 95% Wilson CI)

| Mode | Seeds | Runs | Victory (W20) | 95% Wilson CI | Defeat | Stuck | Avg Wave | Avg Rolls | Avg Roll Gold | Avg End Gold | Retry Win% |
|------|-------|-----:|--------------:|---------------|-------:|------:|---------:|----------:|--------------:|-------------:|-----------:|
| `s3_priority_r4` | `1000..1099` | 100 | 53 (53.0%) | [43.3%, 62.5%] (±9.6pp) | 46 (46.0%) | 1 | 16.67 | 61.3 | 1026.3 | 303.1 | 46.8% |
| `s3_random_r4` | `1000..1099` | 100 | 37 (37.0%) | [28.2%, 46.8%] (±9.3pp) | 62 (62.0%) | 1 | 16.04 | 60.1 | 951.8 | 295.5 | 62.0% |
| `s3_priority_all` | `1000..1099` | 100 | 62 (62.0%) | [52.2%, 70.9%] (±9.3pp) | 38 (38.0%) | 0 | 17.07 | 69.9 | 1283.5 | 109.2 | 61.8% |
| `s2_priority_r4` | `1000..1099` | 100 | 94 (94.0%) | [87.5%, 97.2%] (±4.8pp) | 6 (6.0%) | 0 | 19.95 | 73.2 | 1235.6 | 481.5 | 100.0% |
| `s2_random_r4` | `1000..1099` | 100 | 88 (88.0%) | [80.2%, 93.0%] (±6.4pp) | 12 (12.0%) | 0 | 19.59 | 72.1 | 1158.3 | 517.3 | 91.7% |
| **All Modes Combined** | — | 500 | 334 (66.8%) | [62.6%, 70.8%] (±4.1pp) | 164 (32.8%) | 2 | 17.86 | 67.3 | 1131.1 | 341.3 | 60.2% |

## 2. Paired-Seed A/B Comparisons (Identical Seeds)

| Comparison (A vs B) | Shared Seeds | A Win% | B Win% | Delta (A−B) | A-only Wins | B-only Wins | Both Win | Both Lose | Exact McNemar p |
|---------------------|-------------:|-------:|-------:|------------:|------------:|------------:|---------:|----------:|----------------:|
| `s3_priority_r4` vs `s2_priority_r4` | 100 | 53.0% | 94.0% | -41.0pp | 3 | 44 | 50 | 3 | 0.0000 |
| `s3_random_r4` vs `s2_random_r4` | 100 | 37.0% | 88.0% | -51.0pp | 3 | 54 | 34 | 9 | 0.0000 |
| `s3_priority_r4` vs `s3_random_r4` | 100 | 53.0% | 37.0% | +16.0pp | 26 | 10 | 27 | 37 | 0.0113 |
| `s3_priority_r4` vs `s3_priority_all` | 100 | 53.0% | 62.0% | -9.0pp | 9 | 18 | 44 | 29 | 0.1221 |

## 3. Death Wave Histogram (s3_priority_r4)

| Wave | Type | Defeats | Share of Defeats | Bar |
|-----:|------|--------:|-----------------:|-----|
| W5 | BOSS | 8 | 17.4% | `#######` |
| W9 | Normal | 4 | 8.7% | `###` |
| W10 | BOSS | 5 | 10.9% | `####` |
| W14 | Normal | 6 | 13.0% | `#####` |
| W15 | BOSS | 14 | 30.4% | `############` |
| W18 | Normal | 2 | 4.3% | `##` |
| W19 | Normal | 2 | 4.3% | `##` |
| W20 | BOSS | 5 | 10.9% | `####` |

## 4. Dice Roll Distribution (s3_priority_r4)

### Rarity Distribution (3d6 + Pity)

| Rarity | Rolls | Observed % | Theoretical 3d6 % | Delta |
|--------|------:|-----------:|------------------:|------:|
| Common | 1524 | 24.86% | 25.93% | -1.07% |
| Uncommon | 2174 | 35.46% | 36.57% | -1.11% |
| Rare | 1276 | 20.81% | 21.30% | -0.49% |
| Epic | 821 | 13.39% | 11.57% | +1.82% |
| Legendary | 301 | 4.91% | 4.17% | +0.74% |
| Mythic | 35 | 0.57% | 0.46% | +0.11% |

### Role Distribution (1d6)

| Role | Rolls | Observed % | Expected % | Delta |
|------|------:|-----------:|-----------:|------:|
| Warrior | 1025 | 16.72% | 16.67% | +0.05% |
| Tank | 1061 | 17.31% | 16.67% | +0.64% |
| Assassin | 1030 | 16.80% | 16.67% | +0.13% |
| Mage | 1008 | 16.44% | 16.67% | -0.23% |
| Archer | 1031 | 16.82% | 16.67% | +0.15% |
| Support | 976 | 15.92% | 16.67% | -0.75% |

## 5. Role Combat Contribution — Normalized per Hero (s3_priority_r4)

| Role | Hero Appearances | Avg Dmg / Hero | Normalized Dmg Share | Raw Total Dmg Share | Avg Heal / Hero | Avg Kills / Hero | Avg Casts / Hero |
|------|-----------------:|---------------:|---------------------:|--------------------:|----------------:|-----------------:|-----------------:|
| Warrior | 149 | 31,352.1 | 25.3% | 26.7% | 0.0 | 113.5 | 60.0 |
| Tank | 136 | 12,977.6 | 10.5% | 10.1% | 0.0 | 52.7 | 89.9 |
| Assassin | 142 | 15,350.7 | 12.4% | 12.4% | 718.1 | 43.7 | 44.2 |
| Mage | 134 | 41,628.1 | 33.6% | 31.9% | 0.0 | 116.3 | 52.5 |
| Archer | 148 | 21,183.9 | 17.1% | 17.9% | 0.0 | 94.5 | 61.6 |
| Support | 130 | 1,401.9 | 1.1% | 1.0% | 5,951.8 | 9.3 | 58.9 |

## 6. Final Synergies & Boss Relics (s3_priority_r4)

### Synergies Active at Run End

| Synergy ID | Active Runs | Activation Rate | Win Rate when Active |
|------------|------------:|----------------:|---------------------:|
| `vanguard_unity` | 98 | 98.0% | 54.1% |
| `swift_hunt` | 72 | 72.0% | 52.8% |
| `blade_fury` | 43 | 43.0% | 67.4% |
| `iron_wall` | 40 | 40.0% | 70.0% |
| `arcane_surge` | 35 | 35.0% | 65.7% |

### Boss Relics Picked

| Relic ID | Times Picked | Pick Rate (Runs) | Win Rate when Picked |
|----------|-------------:|-----------------:|---------------------:|
| `extra_seat` | 77 | 77.0% | 63.6% |
| `war_banner` | 68 | 68.0% | 73.5% |
| `mana_crystal` | 64 | 64.0% | 65.6% |
| `vampiric_seal` | 28 | 28.0% | 64.3% |

### Awakenings & Variants (Avg End Hero Lv: 4.91, Max: Lv 9)

| Variant | End-of-Run Count |
|---------|-----------------:|
| `heavy_armor` | 29 |
| `mercenary` | 26 |
| `knight` | 26 |

| Upgrade ID | Offered | Picked | Pick/Offer % | Win Rate when Picked |
|------------|--------:|-------:|-------------:|---------------------:|
| `up_warrior_t1_wide_arc` | 108 | 108 | 100.0% | 48.1% |
| `up_archer_t1_piercing_tips` | 106 | 106 | 100.0% | 50.0% |
| `up_assassin_t1_lethal_edge` | 104 | 104 | 100.0% | 49.0% |
| `up_tank_t1_bulwark` | 102 | 102 | 100.0% | 51.0% |
| `up_support_t1_gentle_light` | 99 | 99 | 100.0% | 53.5% |
| `up_mage_t1_wide_nova` | 99 | 99 | 100.0% | 52.5% |
| `up_archer_t2_extra_arrows` | 66 | 66 | 100.0% | 60.6% |
| `up_mage_t2_searing` | 64 | 64 | 100.0% | 71.9% |
| `up_support_t2_wide_hymn` | 63 | 63 | 100.0% | 66.7% |
| `up_tank_t2_provoke` | 75 | 46 | 61.3% | 50.0% |
| `up_assassin_t2_afterimage` | 66 | 40 | 60.6% | 57.5% |
| `up_warrior_t2_berserker` | 66 | 40 | 60.6% | 50.0% |
| `up_tank_t2_ascend_heavy_armor` | 29 | 29 | 100.0% | 100.0% |
| `up_assassin_t2_ascend_mercenary` | 26 | 26 | 100.0% | 76.9% |
| `up_warrior_t2_ascend_knight` | 26 | 26 | 100.0% | 92.3% |
| `up_archer_t3_hunters_mark` | 24 | 24 | 100.0% | 66.7% |
| `up_tank_t3_retaliation` | 24 | 24 | 100.0% | 87.5% |
| `up_assassin_t3_reaper` | 22 | 22 | 100.0% | 77.3% |
| `up_warrior_t3_twin_cleave` | 21 | 21 | 100.0% | 71.4% |
| `up_mage_t3_overload` | 20 | 20 | 100.0% | 75.0% |
| `up_support_t3_aegis_hymn` | 18 | 18 | 100.0% | 94.4% |

## 7. Wave-by-Wave Combat & Economy (s3_priority_r4)

| Wave | Attempts | Clear % | Retries | Defeats | Avg Combat (s) | Avg Squad | Avg Heroes Dead | Avg Gold In | Avg Gold Out | Avg Gold After |
|-----:|---------:|--------:|--------:|--------:|---------------:|----------:|----------------:|------------:|-------------:|---------------:|
| W1 | 100 | 100.0% | 0 | 0 | 6.06 | 3.00 | 0.04 | 30.0 | 45.0 | 35.0 |
| W2 | 100 | 100.0% | 0 | 0 | 6.23 | 4.00 | 0.03 | 37.1 | 25.0 | 47.1 |
| W3 | 100 | 100.0% | 0 | 0 | 9.17 | 5.00 | 0.18 | 43.0 | 45.0 | 45.1 |
| W4 | 100 | 100.0% | 0 | 0 | 12.90 | 5.00 | 0.48 | 49.4 | 40.5 | 53.9 |
| W5* | 100 | 92.0% | 0 | 8 | 22.61 | 5.00 | 1.19 | 73.2 | 46.5 | 80.6 |
| W6 | 93 | 98.9% | 1 | 0 | 16.26 | 6.39 | 0.59 | 56.5 | 69.7 | 72.5 |
| W7 | 92 | 100.0% | 0 | 0 | 17.15 | 6.39 | 0.78 | 63.0 | 62.9 | 73.0 |
| W8 | 96 | 95.8% | 4 | 0 | 20.65 | 6.40 | 1.38 | 65.4 | 60.5 | 76.1 |
| W9 | 100 | 88.0% | 8 | 4 | 25.09 | 6.38 | 1.93 | 65.6 | 64.2 | 75.2 |
| W10* | 88 | 94.3% | 0 | 5 | 28.58 | 7.39 | 1.65 | 95.5 | 70.0 | 108.6 |
| W11 | 83 | 100.0% | 0 | 0 | 21.65 | 7.76 | 1.17 | 81.1 | 70.0 | 125.6 |
| W12 | 84 | 98.8% | 1 | 0 | 25.17 | 7.76 | 1.57 | 84.7 | 69.7 | 139.7 |
| W13 | 87 | 94.3% | 5 | 0 | 25.40 | 7.75 | 1.83 | 86.4 | 69.2 | 153.6 |
| W14 | 93 | 81.7% | 11 | 6 | 23.99 | 8.72 | 2.92 | 79.0 | 66.8 | 159.3 |
| W15* | 76 | 81.6% | 0 | 14 | 30.07 | 8.79 | 3.18 | 102.4 | 70.0 | 217.8 |
| W16 | 62 | 100.0% | 0 | 0 | 26.00 | 8.92 | 1.69 | 106.0 | 70.0 | 279.2 |
| W17 | 65 | 95.4% | 3 | 0 | 24.85 | 8.91 | 2.17 | 106.8 | 70.0 | 313.5 |
| W18 | 70 | 85.7% | 8 | 2 | 26.52 | 8.93 | 3.00 | 101.2 | 70.0 | 338.9 |
| W19 | 66 | 87.9% | 6 | 2 | 27.33 | 8.91 | 2.83 | 108.7 | 70.0 | 390.6 |
| W20* | 58 | 91.4% | 0 | 5 | 32.45 | 8.91 | 2.55 | 140.1 | 70.0 | 480.5 |

## 8. Action Economy per Run (All Modes)

| Mode | Place / Run | Feed / Run | Sell / Run | Swap / Run |
|------|------------:|-----------:|-----------:|-----------:|
| `s3_priority_r4` | 8.39 | 48.03 | 4.89 | 3.10 |
| `s3_random_r4` | 7.88 | 47.05 | 5.16 | 3.22 |
| `s3_priority_all` | 8.35 | 56.09 | 5.49 | 3.35 |
| `s2_priority_r4` | 8.93 | 59.61 | 4.61 | 2.88 |
| `s2_random_r4` | 8.39 | 58.95 | 4.80 | 3.03 |
