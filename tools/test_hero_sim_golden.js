#!/usr/bin/env node
/**
 * Node.js Golden Test Suite for Section 5.9 of the Square & Circle plan.
 * Loads the real GML-exported art/viewer/upgrade-tree-data.js + art/viewer/hero-sim.js
 * and verifies all 15 golden cases match GameMaker S3 byte-for-byte.
 *
 * Usage:
 *     node tools/test_hero_sim_golden.js
 */

"use strict";

const assert = require("assert");
const fs = require("fs");
const path = require("path");
const vm = require("vm");

const repoRoot = path.resolve(__dirname, "..");
const dataPath = path.join(repoRoot, "art", "viewer", "upgrade-tree-data.js");
const sim = require(path.join(repoRoot, "art", "viewer", "hero-sim.js"));

// Load window.UPGRADE_TREE_DATA from art/viewer/upgrade-tree-data.js
const sandbox = { window: {} };
vm.runInNewContext(fs.readFileSync(dataPath, "utf8"), sandbox);
const DATA = sandbox.window.UPGRADE_TREE_DATA;
assert(DATA && Array.isArray(DATA.upgrades) && DATA.upgrades.length >= 39, "UPGRADE_TREE_DATA loaded");

let passed = 0;
function test(name, fn) {
  fn();
  passed += 1;
  console.log(`[PASS] ${name}`);
}

// 1. Cumulative EXP Lv 2..9 == 3, 7, 12, 18, 25, 33, 42, 52
test("5.9.1 EXP tích lũy Lv2..Lv9 = 3,7,12,18,25,33,42,52", () => {
  const expected = [3, 7, 12, 18, 25, 33, 42, 52];
  let cum = 0;
  for (let lv = 1; lv <= 8; lv++) {
    cum += sim.expToNext(DATA, lv);
    assert.strictEqual(cum, expected[lv - 1], `Mismatch at Lv ${lv + 1}`);
  }
  assert.strictEqual(sim.expToNext(DATA, 9), 0);
});

// 2. Common Warrior Lv 1 == 130/18/8
test("5.9.2 Common Warrior Lv 1 = HP 130, ATK 18, DEF 8", () => {
  const h = sim.createHero(DATA, "warrior", "common");
  assert.strictEqual(h.stats.max_hp, 130);
  assert.strictEqual(h.stats.atk_damage, 18);
  assert.strictEqual(h.stats.defense, 8);
});

// 3. Common Warrior Lv 9 no pick == x1.40 -> 182/25/11
test("5.9.3 Common Warrior Lv 9 (no pick) = HP 182, ATK 25, DEF 11", () => {
  const h = sim.createHero(DATA, "warrior", "common");
  sim.addExp(DATA, h, 52);
  assert.strictEqual(h.lv, 9);
  assert.strictEqual(h.stats.max_hp, 182);
  assert.strictEqual(h.stats.atk_damage, 25);
  assert.strictEqual(h.stats.defense, 11);
});

// 4. Epic Tank Lv 6 no pick == x2.4375 -> HP 585, DEF 44
test("5.9.4 Epic Tank Lv 6 (no pick) = HP 585, DEF 44", () => {
  const h = sim.createHero(DATA, "tank", "epic");
  sim.addExp(DATA, h, 25);
  assert.strictEqual(h.lv, 6);
  assert.strictEqual(h.stats.max_hp, 585);
  assert.strictEqual(h.stats.defense, 44);
});

// 5. Feed Common (absorb 1): +1 diff role, +2 same role
test("5.9.5 Feed Common = +1 khác role, +2 cùng role", () => {
  const tw = sim.createHero(DATA, "warrior", "common");
  const tm = sim.createHero(DATA, "mage", "common");
  const fc = sim.createHero(DATA, "warrior", "common");
  assert.strictEqual(sim.getFeedExp(DATA, tm, fc), 1);
  assert.strictEqual(sim.getFeedExp(DATA, tw, fc), 2);
});

// 6. Feed Rare (absorb 3) Lv 3 (exp_total 7) = 3 + floor(7 * 0.5) = 6
test("5.9.6 Feed Rare Lv 3 (exp_total 7) khác role = 6 EXP", () => {
  const tw = sim.createHero(DATA, "warrior", "common");
  const fr = sim.createHero(DATA, "archer", "rare");
  sim.addExp(DATA, fr, 7);
  assert.strictEqual(fr.lv, 3);
  assert.strictEqual(fr.exp_total, 7);
  assert.strictEqual(sim.getFeedExp(DATA, tw, fr), 6);
});

// 7. Hero Lv 1 + 12 EXP -> Lv 4, exp 0, pending_picks 1
test("5.9.7 Hero Lv 1 nhận 12 EXP -> Lv 4, exp=0, pending_picks=1", () => {
  const h = sim.createHero(DATA, "warrior", "common");
  sim.addExp(DATA, h, 12);
  assert.strictEqual(h.lv, 4);
  assert.strictEqual(h.exp, 0);
  assert.strictEqual(h.pending_picks, 1);
});

// 8. Hero Lv 9 rejects further EXP (max_level)
test("5.9.8 Hero Lv 9 từ chối Feed (max_level)", () => {
  const h = sim.createHero(DATA, "warrior", "common");
  sim.addExp(DATA, h, 52);
  const res = sim.addExp(DATA, h, 5);
  assert.strictEqual(res.ok, false);
  assert.strictEqual(res.reason, "max_level");
});

// 9. Sell prices: Common Lv 9 = 9g, Rare Lv 6 = 18g
test("5.9.9 Giá bán Common Lv 9 = 9g, Rare Lv 6 = 18g", () => {
  const hc = sim.createHero(DATA, "warrior", "common");
  sim.addExp(DATA, hc, 52);
  assert.strictEqual(sim.getSellValue(DATA, hc), 9);

  const hr = sim.createHero(DATA, "archer", "rare");
  sim.addExp(DATA, hr, 25);
  assert.strictEqual(sim.getSellValue(DATA, hr), 18);
});

// 10. Epic Warrior Tier 2 ALWAYS includes Ascend
test("5.9.10 Epic Warrior Tier 2 luôn có Ascend Knight", () => {
  const h = sim.createHero(DATA, "warrior", "epic");
  const opts = sim.rollOptions(DATA, h, 2, 7777);
  assert(opts.some((u) => u.id === "up_warrior_t2_ascend_knight"), "Missing Knight Ascend");
});

// 11. Mystic Warrior Tier 2 NEVER includes Ascend
test("5.9.11 Mystic Warrior Tier 2 không có Ascend", () => {
  const h = sim.createHero(DATA, "warrior", "mystic");
  const opts = sim.rollOptions(DATA, h, 2, 7777);
  assert(!opts.some((u) => u.special && u.special.startsWith("ascend_")), "Unexpected Ascend for Mystic");
});

// 12. Pending Awakening blocks Begin Wave
test("5.9.12 Còn lượt chờ Awakening -> chặn Begin Wave", () => {
  const h = sim.createHero(DATA, "warrior", "common");
  sim.addExp(DATA, h, 7);
  const res = sim.canBeginWave([h]);
  assert.strictEqual(res.ok, false);
  assert.strictEqual(res.reason, "pending_awaken");
});

// 13. Same seed produces identical 3 choices
test("5.9.13 Cùng seed ra đúng cùng 3 lựa chọn", () => {
  const h = sim.createHero(DATA, "mage", "rare");
  const o1 = sim.rollOptions(DATA, h, 1, 55555).map((u) => u.id);
  const o2 = sim.rollOptions(DATA, h, 1, 55555).map((u) => u.id);
  assert.strictEqual(o1.length, 3);
  assert.deepStrictEqual(o1, o2);
});

// 14. Exhausted pool falls back to up_fallback_atk
test("5.9.14 Pool cạn -> tự cấp up_fallback_atk", () => {
  const h = sim.createHero(DATA, "mage", "rare");
  h.picks = [
    "up_mage_t1_wide_nova",
    "up_gen_t1_atk",
    "up_gen_t1_hp",
    "up_gen_t1_spd",
    "up_gen_t1_vamp",
    "up_gen_t1_mana",
    "up_gen_t1_def"
  ];
  const opts = sim.rollOptions(DATA, h, 1, 111);
  assert.strictEqual(opts.length, 1);
  assert.strictEqual(opts[0].id, "up_fallback_atk");
});

// 15. Mage Wide Nova increases Nova radius by exact +20%
test("5.9.15 Mage chọn Wide Nova -> bán kính Nova tăng đúng +20%", () => {
  const h = sim.createHero(DATA, "mage", "common");
  const before = sim.getNovaRadius(DATA, h);
  sim.pickUpgrade(DATA, h, "up_mage_t1_wide_nova");
  const after = sim.getNovaRadius(DATA, h);
  assert.strictEqual(after, Math.round(before * 1.2));
  assert(after > before);
});

console.log(`NODE_GOLDEN_SUMMARY=${passed}/15 PASS`);
