# Square & Circle — Hero Upgrade & Awakening Diagrams (Synced from GML `upgrade_dump.json`)

- **Generated:** 2026-12-03 20:04:41
- **Source:** `scr_upgrade_db_init()` (`tools/upgrade_dump.json` + `tools/icon-map.json`)
- **Progression Model:** `Level 1..9` (`+5% HP/ATK/DEF per level`) + `Awakening` at `Lv [3, 6, 9]`

## 1. Level & EXP Curve

| Level | EXP to Next | Cumulative EXP (`exp_total`) | Level Stat Mult | Awakening Milestone |
|------:|------------:|-----------------------------:|----------------:|---------------------|
| Lv 1 | 3 | 0 | `x1.00` | — |
| Lv 2 | 4 | 3 | `x1.05` | — |
| Lv 3 | 5 | 7 | `x1.10` | Awaken Tier 1 |
| Lv 4 | 6 | 12 | `x1.15` | — |
| Lv 5 | 7 | 18 | `x1.20` | — |
| Lv 6 | 8 | 25 | `x1.25` | Awaken Tier 2 |
| Lv 7 | 9 | 33 | `x1.30` | — |
| Lv 8 | 10 | 42 | `x1.35` | — |
| Lv 9 | MAX | 52 | `x1.40` | Awaken Tier 3 |

## 2. Generic Awakening Pool (from `global.upgrade_db`)

| Tier 1 (Lv 3) | Tier 2 (Lv 6) | Tier 3 (Lv 9) |
|---------------|---------------|---------------|
| **Sharpened** (+12% ATK) | **Sharpened** (+18% ATK) | **Sharpened** (+24% ATK) |
| **Fortified** (+15% Max HP) | **Fortified** (+22.50% Max HP) | **Fortified** (+30% Max HP) |
| **Quick Hands** (+10% Attack Speed) | **Quick Hands** (+15% Attack Speed) | **Quick Hands** (+20% Attack Speed) |
| **Vampiric** (+8% Lifesteal) | **Vampiric** (+12% Lifesteal) | **Vampiric** (+16% Lifesteal) |
| **Focus** (+15% Mana Gain) | **Focus** (+22.50% Mana Gain) | **Focus** (+30% Mana Gain) |
| **Hardened** (+12% DEF) | **Hardened** (+18% DEF) | **Hardened** (+24% DEF) |

## 3. Class Upgrade Branch Diagrams (All 6 Roles)

### Warrior

- **Base Stats (Lv 1 Common):** `HP 130 | ATK 18 | DEF 8 | RNG 20 | CD 45t`
- **Base Skill:** Whirlwind Cleave (80 Mana — Cleaves nearby enemies for 145% ATK.)

```mermaid
flowchart LR
    warrior_lv1["Lv 1 Warrior\nWhirlwind Cleave"]
    warrior_t1{"Lv 3 · Tier 1 (7 EXP)"}
    warrior_t1_r["Role: Wide Arc\nWhirlwind +25% radius"]
    warrior_t1_g["Generic Pool (x1.0)"]
    warrior_t2{"Lv 6 · Tier 2 (25 EXP)"}
    warrior_t2_r["Role: Berserker\n+25% ATK, -10% Max HP"]
    warrior_t2_g["Generic Pool (x1.5)"]
    warrior_t3{"Lv 9 · Tier 3 (52 EXP)"}
    warrior_t3_r["Role: Twin Cleave\n2nd Whirlwind after 20t (60% dmg)"]
    warrior_t3_g["Generic Pool (x2.0)"]
    warrior_lv1 -->|Feed EXP| warrior_t1
    warrior_t1 --> warrior_t1_r
    warrior_t1 --> warrior_t1_g
    warrior_t1_r --> warrior_t2
    warrior_t1_g --> warrior_t2
    warrior_t2 --> warrior_t2_r
    warrior_t2 --> warrior_t2_g
    warrior_t2_v["Ascend: Knight\nHP x1.15 ATK x1.2 DEF x1.15\nRoyal Judgment"]
    warrior_t2 -->|"Epic/Legendary only"| warrior_t2_v
    warrior_t2_v --> warrior_t3
    warrior_t2_r --> warrior_t3
    warrior_t2_g --> warrior_t3
    warrior_t3 --> warrior_t3_r
    warrior_t3 --> warrior_t3_g
```

### Tank

- **Base Stats (Lv 1 Common):** `HP 240 | ATK 10 | DEF 18 | RNG 18 | CD 75t`
- **Base Skill:** Iron Bastion (80 Mana — Gains 35% HP shield & taunts nearby foes.)

```mermaid
flowchart LR
    tank_lv1["Lv 1 Tank\nIron Bastion"]
    tank_t1{"Lv 3 · Tier 1 (7 EXP)"}
    tank_t1_r["Role: Bulwark\nIron Bastion shield +10% Max HP"]
    tank_t1_g["Generic Pool (x1.0)"]
    tank_t2{"Lv 6 · Tier 2 (25 EXP)"}
    tank_t2_r["Role: Provoke\nTaunt +30% dur, +10 DEF while Taunting"]
    tank_t2_g["Generic Pool (x1.5)"]
    tank_t3{"Lv 9 · Tier 3 (52 EXP)"}
    tank_t3_r["Role: Retaliation\nAlways reflect 15% dmg (no shield needed)"]
    tank_t3_g["Generic Pool (x2.0)"]
    tank_lv1 -->|Feed EXP| tank_t1
    tank_t1 --> tank_t1_r
    tank_t1 --> tank_t1_g
    tank_t1_r --> tank_t2
    tank_t1_g --> tank_t2
    tank_t2 --> tank_t2_r
    tank_t2 --> tank_t2_g
    tank_t2_v["Ascend: Heavy Armor\nHP x1.25 ATK x1.05 DEF x1.3\nJuggernaut Aegis"]
    tank_t2 -->|"Epic/Legendary only"| tank_t2_v
    tank_t2_v --> tank_t3
    tank_t2_r --> tank_t3
    tank_t2_g --> tank_t3
    tank_t3 --> tank_t3_r
    tank_t3 --> tank_t3_g
```

### Assassin

- **Base Stats (Lv 1 Common):** `HP 95 | ATK 26 | DEF 4 | RNG 20 | CD 35t`
- **Base Skill:** Shadow Step (70 Mana — Blinks to enemy backline for a 220% Crit.)

```mermaid
flowchart LR
    assassin_lv1["Lv 1 Assassin\nShadow Step"]
    assassin_t1{"Lv 3 · Tier 1 (7 EXP)"}
    assassin_t1_r["Role: Lethal Edge\n+15% Crit chance"]
    assassin_t1_g["Generic Pool (x1.0)"]
    assassin_t2{"Lv 6 · Tier 2 (25 EXP)"}
    assassin_t2_r["Role: Afterimage\n+10% Dodge, Shadow Step -10 Mana"]
    assassin_t2_g["Generic Pool (x1.5)"]
    assassin_t3{"Lv 9 · Tier 3 (52 EXP)"}
    assassin_t3_r["Role: Reaper\nOn kill: +35 Mana & heal 15% Max HP"]
    assassin_t3_g["Generic Pool (x2.0)"]
    assassin_lv1 -->|Feed EXP| assassin_t1
    assassin_t1 --> assassin_t1_r
    assassin_t1 --> assassin_t1_g
    assassin_t1_r --> assassin_t2
    assassin_t1_g --> assassin_t2
    assassin_t2 --> assassin_t2_r
    assassin_t2 --> assassin_t2_g
    assassin_t2_v["Ascend: Mercenary\nHP x1.1 ATK x1.25 DEF x1.05\nExecutioner's Mark"]
    assassin_t2 -->|"Epic/Legendary only"| assassin_t2_v
    assassin_t2_v --> assassin_t3
    assassin_t2_r --> assassin_t3
    assassin_t2_g --> assassin_t3
    assassin_t3 --> assassin_t3_r
    assassin_t3 --> assassin_t3_g
```

### Mage

- **Base Stats (Lv 1 Common):** `HP 90 | ATK 20 | DEF 4 | RNG 190 | CD 70t`
- **Base Skill:** Arcane Frost Nova (90 Mana — Blasts AoE for 135% ATK, Slows & Burns.)

```mermaid
flowchart LR
    mage_lv1["Lv 1 Mage\nArcane Frost Nova"]
    mage_t1{"Lv 3 · Tier 1 (7 EXP)"}
    mage_t1_r["Role: Wide Nova\nArcane Nova +20% radius"]
    mage_t1_g["Generic Pool (x1.0)"]
    mage_t2{"Lv 6 · Tier 2 (25 EXP)"}
    mage_t2_r["Role: Searing\nBurn +40% dmg, +60 ticks"]
    mage_t2_g["Generic Pool (x1.5)"]
    mage_t3{"Lv 9 · Tier 3 (52 EXP)"}
    mage_t3_r["Role: Overload\nNova +25% dmg, Max Mana +15%"]
    mage_t3_g["Generic Pool (x2.0)"]
    mage_lv1 -->|Feed EXP| mage_t1
    mage_t1 --> mage_t1_r
    mage_t1 --> mage_t1_g
    mage_t1_r --> mage_t2
    mage_t1_g --> mage_t2
    mage_t2 --> mage_t2_r
    mage_t2 --> mage_t2_g
    mage_t2_r --> mage_t3
    mage_t2_g --> mage_t3
    mage_t3 --> mage_t3_r
    mage_t3 --> mage_t3_g
```

### Archer

- **Base Stats (Lv 1 Common):** `HP 85 | ATK 22 | DEF 3 | RNG 260 | CD 55t`
- **Base Skill:** Piercing Volley (80 Mana — Fires 3 piercing arrows (35% armor pierce).)

```mermaid
flowchart LR
    archer_lv1["Lv 1 Archer\nPiercing Volley"]
    archer_t1{"Lv 3 · Tier 1 (7 EXP)"}
    archer_t1_r["Role: Piercing Tips\n+15% Armor Pierce"]
    archer_t1_g["Generic Pool (x1.0)"]
    archer_t2{"Lv 6 · Tier 2 (25 EXP)"}
    archer_t2_r["Role: Extra Arrows\nPiercing Volley +2 arrows"]
    archer_t2_g["Generic Pool (x1.5)"]
    archer_t3{"Lv 9 · Tier 3 (52 EXP)"}
    archer_t3_r["Role: Hunter's Mark\nVolley targets take +20% dmg for 180t"]
    archer_t3_g["Generic Pool (x2.0)"]
    archer_lv1 -->|Feed EXP| archer_t1
    archer_t1 --> archer_t1_r
    archer_t1 --> archer_t1_g
    archer_t1_r --> archer_t2
    archer_t1_g --> archer_t2
    archer_t2 --> archer_t2_r
    archer_t2 --> archer_t2_g
    archer_t2_r --> archer_t3
    archer_t2_g --> archer_t3
    archer_t3 --> archer_t3_r
    archer_t3 --> archer_t3_g
```

### Support

- **Base Stats (Lv 1 Common):** `HP 110 | ATK 16 | DEF 6 | RNG 220 | CD 65t`
- **Base Skill:** Sanctuary Hymn (80 Mana — Heals 2 allies & grants +30% Attack Speed.)

```mermaid
flowchart LR
    support_lv1["Lv 1 Support\nSanctuary Hymn"]
    support_t1{"Lv 3 · Tier 1 (7 EXP)"}
    support_t1_r["Role: Gentle Light\n+20% Healing"]
    support_t1_g["Generic Pool (x1.0)"]
    support_t2{"Lv 6 · Tier 2 (25 EXP)"}
    support_t2_r["Role: Wide Hymn\nSanctuary targets 3 allies, +20% radius"]
    support_t2_g["Generic Pool (x1.5)"]
    support_t3{"Lv 9 · Tier 3 (52 EXP)"}
    support_t3_r["Role: Aegis Hymn\nSanctuary grants 15% Max HP Shield"]
    support_t3_g["Generic Pool (x2.0)"]
    support_lv1 -->|Feed EXP| support_t1
    support_t1 --> support_t1_r
    support_t1 --> support_t1_g
    support_t1_r --> support_t2
    support_t1_g --> support_t2
    support_t2 --> support_t2_r
    support_t2 --> support_t2_g
    support_t2_r --> support_t3
    support_t2_g --> support_t3
    support_t3 --> support_t3_r
    support_t3 --> support_t3_g
```
