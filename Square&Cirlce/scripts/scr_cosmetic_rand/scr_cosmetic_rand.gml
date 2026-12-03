/// @desc Initialize independent cosmetic LCG PRNG so visual randomness never perturbs gameplay RNG
function scr_cosmetic_rand_init(_seed = 1337) {
    var _s = abs(floor(_seed)) mod 2147483647;
    if (_s <= 0) _s = 1337;
    global.cosmetic_rng_state = _s;
}

/// @desc Return a cosmetic pseudo-random float in [0, 1)
function scr_cosmetic_rand() {
    if (!variable_global_exists("cosmetic_rng_state")) {
        scr_cosmetic_rand_init(1337);
    }
    global.cosmetic_rng_state = (global.cosmetic_rng_state * 1103515245 + 12345) mod 2147483647;
    if (global.cosmetic_rng_state < 0) global.cosmetic_rng_state += 2147483647;
    return global.cosmetic_rng_state / 2147483647.0;
}

/// @desc Return a cosmetic pseudo-random float in [_a, _b)
function scr_cosmetic_rand_range(_a, _b) {
    return _a + scr_cosmetic_rand() * (_b - _a);
}

/// @desc Return a cosmetic pseudo-random integer in [_a, _b] inclusive
function scr_cosmetic_irandom_range(_a, _b) {
    var _lo = floor(min(_a, _b));
    var _hi = floor(max(_a, _b));
    var _span = (_hi - _lo) + 1;
    return _lo + min(_span - 1, floor(scr_cosmetic_rand() * _span));
}
