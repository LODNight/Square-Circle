enum UNIT_STATE {
    IDLE,
    MOVE,
    ATTACK,
    DIE
}

enum GAME_STATE {
    PREP,
    COMBAT,
    RELIC_CHOICE,
    UPGRADE_CHOICE,
    VICTORY,
    GAME_OVER
}

enum PREP_MODE {
    NORMAL,
    FEED,
    FEED_SQUAD,
    SWAP
}

enum HERO_ROLE {
    WARRIOR,
    TANK,
    ASSASSIN,
    MAGE,
    ARCHER,
    SUPPORT
}

enum HERO_RARITY {
    COMMON,
    UNCOMMON,
    RARE,
    EPIC,
    LEGENDARY,
    MYSTIC
}
