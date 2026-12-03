# Square & Circle — Hero Upgrade & Awakening Diagrams (S3 Spec)

- **Generated:** 2026-12-03 18:46:36
- **Progression Model:** `Level 1..9` (`+5% HP/ATK/DEF per level`) + `Awakening` at `Lv 3, 6, 9` (3 choices per milestone)
- **Variant Rule:** Only `Warrior`, `Tank`, `Assassin` at `Epic` or `Legendary` receive a guaranteed **Ascend** branch at **Tier 2 (Lv 6)**. `Mystic` and `Common..Rare` stay on base art and choose from Role + Generic options.

## 1. Awakening Flow Overview

```mermaid
flowchart LR
    ROLL["Roll / Place Hero\nLv 1 (0 EXP)"] --> FEED["Feed Material in PREP\n+absorb_val + 50% exp_total\n(x1.5 if Same Role)"]
    FEED -->|"Lv hits 3, 6, or 9"| QUEUE["pending_picks += 1\n(Begin Wave Locked)"]
    QUEUE --> MODAL["UPGRADE_CHOICE Modal\n3 Options: Ascend (if eligible) + Role + Generic"]
    MODAL --> APPLY["Add to hero.picks\nRebuild hero.mods & Recalc Stats"]
    APPLY -->|"pending_picks > 0"| MODAL
    APPLY -->|"pending_picks == 0"| READY["Ready for COMBAT"]
```

## 2. Level & EXP Curve (`Lv 1..9`)

| Level | EXP to Next | Cumulative EXP (`exp_total`) | Level Stat Mult (HP/ATK/DEF) | Awakening Milestone |
|------:|------------:|-----------------------------:|-----------------------------:|---------------------|
| Lv 1 | 3 | 0 | `x1.00` | — |
| Lv 2 | 4 | 3 | `x1.05` | — |
| Lv 3 | 5 | 7 | `x1.10` | Awaken Tier 1 |
| Lv 4 | 6 | 12 | `x1.15` | — |
| Lv 5 | 7 | 18 | `x1.20` | — |
| Lv 6 | 8 | 25 | `x1.25` | Awaken Tier 2 |
| Lv 7 | 9 | 33 | `x1.30` | — |
| Lv 8 | 10 | 42 | `x1.35` | — |
| Lv 9 | MAX | 52 | `x1.40` | Awaken Tier 3 |

## 3. Generic Awakening Pool (`awaken_tier_scale = [1.0, 1.5, 2.0]`)

| ID | Name | Tier 1 (Lv 3) | Tier 2 (Lv 6) | Tier 3 (Lv 9) |
|----|------|---------------|---------------|---------------|
| `up_gen_atk` | **Sharpened** | +12% ATK | +18% ATK | +24% ATK |
| `up_gen_hp` | **Fortified** | +15% HP | +22.5% HP | +30% HP |
| `up_gen_spd` | **Quick Hands** | +10% ASPD | +15% ASPD | +20% ASPD |
| `up_gen_vamp` | **Vampiric** | +8% Lifesteal | +12% Lifesteal | +16% Lifesteal |
| `up_gen_mana` | **Focus** | +15% Mana | +22.5% Mana | +30% Mana |
| `up_gen_def` | **Hardened** | +12% DEF | +18% DEF | +24% DEF |
| `up_fallback_atk` | **Fallback** | +10% ATK *(auto-granted only if pool is exhausted)* | +10% ATK | +10% ATK |

## 4. Class Upgrade Branch Diagrams (All 6 Roles)

### Warrior

- **Base Stats (Lv 1 Common):** `HP 130 | ATK 18 | DEF 8 | RNG 20 | CD 45t`
- **Base Skill:** Whirlwind Cleave (80 Mana, 145% ATK AoE r=85)

```mermaid
flowchart LR
    warrior_lv1["Lv 1 Warrior\nBase Skill"]
    warrior_t1{"Lv 3 · Tier 1 (7 EXP)\nPick 1 of 3"}
    warrior_t1_r["Role: Wide Arc\nWhirlwind +25% radius"]
    warrior_t1_g["Generic Pool (x1.0)\nATK/HP/DEF/ASPD/Lifesteal/Mana"]
    warrior_t2{"Lv 6 · Tier 2 (25 EXP)\nPick 1 of 3"}
    warrior_t2_r["Role: Berserker\n+25% ATK, -10% HP"]
    warrior_t2_g["Generic Pool (x1.5)\nScaled +50%"]
    warrior_t3{"Lv 9 · Tier 3 (52 EXP)\nPick 1 of 3"}
    warrior_t3_r["Role: Twin Cleave\n2nd Whirlwind after 20t (60% dmg)"]
    warrior_t3_g["Generic Pool (x2.0)\nScaled +100%"]
    warrior_lv1 -->|Feed EXP| warrior_t1
    warrior_t1 -->|Guaranteed 1 slot| warrior_t1_r
    warrior_t1 -->|Fill remaining| warrior_t1_g
    warrior_t1_r -->|Feed EXP| warrior_t2
    warrior_t1_g -->|Feed EXP| warrior_t2
    warrior_t2 -->|Guaranteed 1 slot| warrior_t2_r
    warrior_t2 -->|Fill remaining| warrior_t2_g
    warrior_t2_v["Ascend: Knight\nHP x1.15 | ATK x1.20 | DEF x1.15\nRoyal Judgment (175% wider Cleave r=110 + 20% HP Shield)"]
    warrior_t2 -->|"Epic/Legendary only"| warrior_t2_v
    warrior_t2_v -->|Feed EXP| warrior_t3
    warrior_t2_r -->|Feed EXP| warrior_t3
    warrior_t2_g -->|Feed EXP| warrior_t3
    warrior_t3 -->|Guaranteed 1 slot| warrior_t3_r
    warrior_t3 -->|Fill remaining| warrior_t3_g
```

### Tank

- **Base Stats (Lv 1 Common):** `HP 240 | ATK 10 | DEF 18 | RNG 18 | CD 75t`
- **Base Skill:** Iron Bastion (80 Mana, 35% HP Shield + Taunt r=180)

```mermaid
flowchart LR
    tank_lv1["Lv 1 Tank\nBase Skill"]
    tank_t1{"Lv 3 · Tier 1 (7 EXP)\nPick 1 of 3"}
    tank_t1_r["Role: Bulwark\nIron Bastion shield +10% Max HP"]
    tank_t1_g["Generic Pool (x1.0)\nATK/HP/DEF/ASPD/Lifesteal/Mana"]
    tank_t2{"Lv 6 · Tier 2 (25 EXP)\nPick 1 of 3"}
    tank_t2_r["Role: Provoke\nTaunt +30% dur, +10 DEF while Taunting"]
    tank_t2_g["Generic Pool (x1.5)\nScaled +50%"]
    tank_t3{"Lv 9 · Tier 3 (52 EXP)\nPick 1 of 3"}
    tank_t3_r["Role: Retaliation\nAlways reflect 15% dmg (no shield needed)"]
    tank_t3_g["Generic Pool (x2.0)\nScaled +100%"]
    tank_lv1 -->|Feed EXP| tank_t1
    tank_t1 -->|Guaranteed 1 slot| tank_t1_r
    tank_t1 -->|Fill remaining| tank_t1_g
    tank_t1_r -->|Feed EXP| tank_t2
    tank_t1_g -->|Feed EXP| tank_t2
    tank_t2 -->|Guaranteed 1 slot| tank_t2_r
    tank_t2 -->|Fill remaining| tank_t2_g
    tank_t2_v["Ascend: Heavy Armor\nHP x1.25 | ATK x1.05 | DEF x1.30\nJuggernaut Aegis (50% HP Shield, Taunt r=240, 25% Reflect)"]
    tank_t2 -->|"Epic/Legendary only"| tank_t2_v
    tank_t2_v -->|Feed EXP| tank_t3
    tank_t2_r -->|Feed EXP| tank_t3
    tank_t2_g -->|Feed EXP| tank_t3
    tank_t3 -->|Guaranteed 1 slot| tank_t3_r
    tank_t3 -->|Fill remaining| tank_t3_g
```

### Assassin

- **Base Stats (Lv 1 Common):** `HP 95 | ATK 26 | DEF 4 | RNG 20 | CD 35t | Dodge 20%`
- **Base Skill:** Shadow Step (70 Mana, Blink backline 220% Crit)

```mermaid
flowchart LR
    assassin_lv1["Lv 1 Assassin\nBase Skill"]
    assassin_t1{"Lv 3 · Tier 1 (7 EXP)\nPick 1 of 3"}
    assassin_t1_r["Role: Lethal Edge\n+15% Crit chance"]
    assassin_t1_g["Generic Pool (x1.0)\nATK/HP/DEF/ASPD/Lifesteal/Mana"]
    assassin_t2{"Lv 6 · Tier 2 (25 EXP)\nPick 1 of 3"}
    assassin_t2_r["Role: Afterimage\n+10% Dodge, Shadow Step -10 Mana"]
    assassin_t2_g["Generic Pool (x1.5)\nScaled +50%"]
    assassin_t3{"Lv 9 · Tier 3 (52 EXP)\nPick 1 of 3"}
    assassin_t3_r["Role: Reaper\nOn kill: +35 Mana & heal 15% Max HP"]
    assassin_t3_g["Generic Pool (x2.0)\nScaled +100%"]
    assassin_lv1 -->|Feed EXP| assassin_t1
    assassin_t1 -->|Guaranteed 1 slot| assassin_t1_r
    assassin_t1 -->|Fill remaining| assassin_t1_g
    assassin_t1_r -->|Feed EXP| assassin_t2
    assassin_t1_g -->|Feed EXP| assassin_t2
    assassin_t2 -->|Guaranteed 1 slot| assassin_t2_r
    assassin_t2 -->|Fill remaining| assassin_t2_g
    assassin_t2_v["Ascend: Mercenary\nHP x1.10 | ATK x1.25 | DEF x1.05 | Dodge +8\nExecutioner's Mark (260% Crit, 30% heal & 35 Mana on kill)"]
    assassin_t2 -->|"Epic/Legendary only"| assassin_t2_v
    assassin_t2_v -->|Feed EXP| assassin_t3
    assassin_t2_r -->|Feed EXP| assassin_t3
    assassin_t2_g -->|Feed EXP| assassin_t3
    assassin_t3 -->|Guaranteed 1 slot| assassin_t3_r
    assassin_t3 -->|Fill remaining| assassin_t3_g
```

### Mage

- **Base Stats (Lv 1 Common):** `HP 85 | ATK 22 | DEF 3 | RNG 180 | CD 60t`
- **Base Skill:** Arcane Frost Nova (90 Mana, 135% ATK AoE + Slow + Burn)

```mermaid
flowchart LR
    mage_lv1["Lv 1 Mage\nBase Skill"]
    mage_t1{"Lv 3 · Tier 1 (7 EXP)\nPick 1 of 3"}
    mage_t1_r["Role: Wide Nova\nNova +20% radius"]
    mage_t1_g["Generic Pool (x1.0)\nATK/HP/DEF/ASPD/Lifesteal/Mana"]
    mage_t2{"Lv 6 · Tier 2 (25 EXP)\nPick 1 of 3"}
    mage_t2_r["Role: Searing\nBurn +40% dmg, +60 ticks"]
    mage_t2_g["Generic Pool (x1.5)\nScaled +50%"]
    mage_t3{"Lv 9 · Tier 3 (52 EXP)\nPick 1 of 3"}
    mage_t3_r["Role: Overload\nNova +25% dmg, Max Mana +15%"]
    mage_t3_g["Generic Pool (x2.0)\nScaled +100%"]
    mage_lv1 -->|Feed EXP| mage_t1
    mage_t1 -->|Guaranteed 1 slot| mage_t1_r
    mage_t1 -->|Fill remaining| mage_t1_g
    mage_t1_r -->|Feed EXP| mage_t2
    mage_t1_g -->|Feed EXP| mage_t2
    mage_t2 -->|Guaranteed 1 slot| mage_t2_r
    mage_t2 -->|Fill remaining| mage_t2_g
    mage_t2_r -->|Feed EXP| mage_t3
    mage_t2_g -->|Feed EXP| mage_t3
    mage_t3 -->|Guaranteed 1 slot| mage_t3_r
    mage_t3 -->|Fill remaining| mage_t3_g
```

### Archer

- **Base Stats (Lv 1 Common):** `HP 95 | ATK 19 | DEF 4 | RNG 240 | CD 50t`
- **Base Skill:** Piercing Volley (80 Mana, 3 arrows 125% ATK, 35% pierce)

```mermaid
flowchart LR
    archer_lv1["Lv 1 Archer\nBase Skill"]
    archer_t1{"Lv 3 · Tier 1 (7 EXP)\nPick 1 of 3"}
    archer_t1_r["Role: Piercing Tips\n+15% Armor Pierce"]
    archer_t1_g["Generic Pool (x1.0)\nATK/HP/DEF/ASPD/Lifesteal/Mana"]
    archer_t2{"Lv 6 · Tier 2 (25 EXP)\nPick 1 of 3"}
    archer_t2_r["Role: Extra Arrows\nVolley +2 arrows"]
    archer_t2_g["Generic Pool (x1.5)\nScaled +50%"]
    archer_t3{"Lv 9 · Tier 3 (52 EXP)\nPick 1 of 3"}
    archer_t3_r["Role: Hunter's Mark\nHit targets take +20% dmg from all sources (180t)"]
    archer_t3_g["Generic Pool (x2.0)\nScaled +100%"]
    archer_lv1 -->|Feed EXP| archer_t1
    archer_t1 -->|Guaranteed 1 slot| archer_t1_r
    archer_t1 -->|Fill remaining| archer_t1_g
    archer_t1_r -->|Feed EXP| archer_t2
    archer_t1_g -->|Feed EXP| archer_t2
    archer_t2 -->|Guaranteed 1 slot| archer_t2_r
    archer_t2 -->|Fill remaining| archer_t2_g
    archer_t2_r -->|Feed EXP| archer_t3
    archer_t2_g -->|Feed EXP| archer_t3
    archer_t3 -->|Guaranteed 1 slot| archer_t3_r
    archer_t3 -->|Fill remaining| archer_t3_g
```

### Support

- **Base Stats (Lv 1 Common):** `HP 110 | ATK 12 | DEF 6 | RNG 170 | CD 65t`
- **Base Skill:** Sanctuary Hymn (80 Mana, Heal 2 allies 160% +30% ASPD Haste)

```mermaid
flowchart LR
    support_lv1["Lv 1 Support\nBase Skill"]
    support_t1{"Lv 3 · Tier 1 (7 EXP)\nPick 1 of 3"}
    support_t1_r["Role: Gentle Light\n+20% Healing"]
    support_t1_g["Generic Pool (x1.0)\nATK/HP/DEF/ASPD/Lifesteal/Mana"]
    support_t2{"Lv 6 · Tier 2 (25 EXP)\nPick 1 of 3"}
    support_t2_r["Role: Wide Hymn\nSanctuary targets 3 allies, +20% radius"]
    support_t2_g["Generic Pool (x1.5)\nScaled +50%"]
    support_t3{"Lv 9 · Tier 3 (52 EXP)\nPick 1 of 3"}
    support_t3_r["Role: Aegis Hymn\nSanctuary grants Shield = 15% target Max HP"]
    support_t3_g["Generic Pool (x2.0)\nScaled +100%"]
    support_lv1 -->|Feed EXP| support_t1
    support_t1 -->|Guaranteed 1 slot| support_t1_r
    support_t1 -->|Fill remaining| support_t1_g
    support_t1_r -->|Feed EXP| support_t2
    support_t1_g -->|Feed EXP| support_t2
    support_t2 -->|Guaranteed 1 slot| support_t2_r
    support_t2 -->|Fill remaining| support_t2_g
    support_t2_r -->|Feed EXP| support_t3
    support_t2_g -->|Feed EXP| support_t3
    support_t3 -->|Guaranteed 1 slot| support_t3_r
    support_t3 -->|Fill remaining| support_t3_g
```
