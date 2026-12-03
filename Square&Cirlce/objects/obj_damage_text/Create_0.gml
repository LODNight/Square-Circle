damage = 0;
alpha = 1;
vy = -0.7;
y -= 40;

text_color = c_white;
prefix = "-";
custom_text = "";

// Horizontal jitter on spawn (uses cosmetic RNG so gameplay RNG stays deterministic)
x += scr_cosmetic_rand_range(-10, 10);
