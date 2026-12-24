#region ENUMS
enum ITEM_CATEGORY {
    MISC,
    CONSUMABLE,
    MATERIAL,
    EQUIPMENT,
    WEAPON,
    ACCESSORY
}

enum ITEM_SUBCATEGORY {
    QUEST,
    SPECIAL,
    POTION,
    FOOD,
    MINERAL,
    DROP,
    HEADGEAR,
    GLOVES,
    BOOTS,
    CHESTPLATE,
    LEGGINGS,
    LONGSWORD,
    GREATSWORD,
    DAGGER,
    SPEAR,
    KATANA,
    SCYTHE,
    CLUB_BATON,
    RING,
    NECKLACE,
    EARRING
}

enum EQUIP_SLOT {
    NONE,
    HEAD,
    CHEST,
    HANDS,
    LEGS,
    FEET,
    WEAPON_MAIN,
    WEAPON_OFF,
    RING_1,
    RING_2,
    NECK,
    EARRING
}

enum WEAPON_HAND {
    NONE,
    ONE_HAND,
    TWO_HAND,
    DUAL_CAPABLE,
    FLEXIBLE_1H_2H
}
#endregion

#region DATABASE
/// @desc Construye y devuelve el catálogo estático de solo lectura (global.db).
/// @return {Struct}
function db_init() {
	
	var _characters = __db_build_characters();
	var _items      = __db_build_items();
	var _skills     = __db_build_skills();
	var _artes      = __db_build_artes();
	var _frame_data = __db_build_frame_data();
	var _enemies    = __db_build_enemies();
	var _quests     = __db_build_quests();
	
	var _valid_db =
		   __check_build(_characters, "characters")
		&& __check_build(_items, "items")
		&& __check_build(_skills, "skills")
		&& __check_build(_artes, "artes")
		&& __check_build(_frame_data, "frame_data")
		&& __check_build(_enemies, "enemies")
		&& __check_build(_quests, "quests");
		
	if (!_valid_db) {
		return undefined;
	}
	
    var _db = {
        version: "0.1.0",
        characters: _characters,
        items:      _items,
        skills:     _skills,
        artes:      _artes,
        frame_data: _frame_data,
        enemies:    _enemies,
        quests:     _quests
    };

    return _db;
}

#region BUILDERS

/// @desc Personajes jugables base (solo plantillas y escalado; sin estado vivo).
/// @return {Struct}
function __db_build_characters() {
	var _chars = {};

	_chars.chr_kael = {
	    id: "chr_nameless",
	    name: "nameless",
	    base_stats: {
	        hp_max: 120,
	        sp_max: 40,
	        posture_max: 100,
	        thumos_max: 100,
	        blood_max: 100,
	        food_max: 100,
	        water_max: 100,
	        atk: 12,
	        m_atk: 6,
	        p_def: 8,
	        m_def: 6,
	        vit: 10
	    },
	    vit_scaling: {
	        hp_per_vit: 8,
	        posture_per_vit: 4,
	        p_def_per_vit: 0.5
	    },
	    survival_drain: {
	        blood_per_sec: 0,
	        food_per_min: 1,
	        water_per_min: 1.5
	    },
	    starting_loadout: {
	        weapon_main: "itm_sword",
	        weapon_off: undefined,
	        hands: "itm_gloves",
	        items: [
	            { item_id: "itm_red_potion", qty: 3 }
	        ]
	    }
	};

	return _chars;
}

/// @desc Tabla plana de ítems indexada por ID string (1 ejemplo Lv.1 por subtipo clave).
/// @return {Struct}
function __db_build_items() {
	var _items = {};

	#region MISC
	_items.itm_key = {
	    id: "itm_key",
	    name: "Llave",
	    category: ITEM_CATEGORY.MISC,
	    subcategory: ITEM_SUBCATEGORY.QUEST,
	    stackable: false,
	    max_stack: 1,
	    weight: 0.2,
	    equip_data: undefined,
	    consumable_data: undefined
	};

	_items.itm_lantern = {
	    id: "itm_lantern",
	    name: "Farol de mano",
	    category: ITEM_CATEGORY.MISC,
	    subcategory: ITEM_SUBCATEGORY.SPECIAL,
	    stackable: false,
	    max_stack: 1,
	    weight: 1.0,
	    equip_data: undefined,
	    consumable_data: undefined
	};
	#endregion

	#region CONSUMABLES
	    #region POTIONS
	    _items.itm_red_potion = {
	        id: "itm_red_potion",
	        name: "Poción roja menor",
	        category: ITEM_CATEGORY.CONSUMABLE,
	        subcategory: ITEM_SUBCATEGORY.POTION,
	        stackable: true,
	        max_stack: 16,
	        weight: 0.5,
	        equip_data: undefined,
	        consumable_data: { heal_hp: 50, restore_sp: 0, restore_blood: 0, restore_food: 0, restore_water: 0 }
	    };

	    _items.itm_blue_potion = {
	        id: "itm_blue_potion",
	        name: "Poción azul menor",
	        category: ITEM_CATEGORY.CONSUMABLE,
	        subcategory: ITEM_SUBCATEGORY.POTION,
	        stackable: true,
	        max_stack: 16,
	        weight: 0.5,
	        equip_data: undefined,
	        consumable_data: { heal_hp: 0, restore_sp: 25, restore_blood: 0, restore_food: 0, restore_water: 0 }
	    };

	    _items.itm_purple_potion = {
	        id: "itm_purple_potion",
	        name: "Elixir mixto menor",
	        category: ITEM_CATEGORY.CONSUMABLE,
	        subcategory: ITEM_SUBCATEGORY.POTION,
	        stackable: true,
	        max_stack: 16,
	        weight: 0.5,
	        equip_data: undefined,
	        consumable_data: { heal_hp: 40, restore_sp: 20, restore_blood: 0, restore_food: 0, restore_water: 0 }
	    };
	    #endregion
	    #region FOOD
	    _items.itm_bread = {
	        id: "itm_bread",
	        name: "Pan duro",
	        category: ITEM_CATEGORY.CONSUMABLE,
	        subcategory: ITEM_SUBCATEGORY.FOOD,
	        stackable: true,
	        max_stack: 16,
	        weight: 0.4,
	        equip_data: undefined,
	        consumable_data: { heal_hp: 15, restore_sp: 0, restore_blood: 0, restore_food: 30, restore_water: 0 }
	    };

	    _items.itm_mushroom = {
	        id: "itm_mushroom",
	        name: "Hongo de sendero",
	        category: ITEM_CATEGORY.CONSUMABLE,
	        subcategory: ITEM_SUBCATEGORY.FOOD,
	        stackable: true,
	        max_stack: 16,
	        weight: 0.2,
	        equip_data: undefined,
	        consumable_data: { heal_hp: 5, restore_sp: 10, restore_blood: 0, restore_food: 12, restore_water: 5 }
	    };
	    #endregion
	#endregion

	#region MATERIALS
	_items.itm_copper_ore = {
	    id: "itm_copper_ore",
	    name: "Mena de cobre",
	    category: ITEM_CATEGORY.MATERIAL,
	    subcategory: ITEM_SUBCATEGORY.MINERAL,
	    stackable: true,
	    max_stack: 99,
	    weight: 1.5,
	    equip_data: undefined,
	    consumable_data: undefined
	};

	_items.itm_slime_gel = {
	    id: "itm_slime_gel",
	    name: "Gelatina de limo",
	    category: ITEM_CATEGORY.MATERIAL,
	    subcategory: ITEM_SUBCATEGORY.DROP,
	    stackable: true,
	    max_stack: 99,
	    weight: 0.3,
	    equip_data: undefined,
	    consumable_data: undefined
	};
	#endregion

	#region EQUIPMENT
	_items.itm_headgear = {
	    id: "itm_headgear",
	    name: "Casco",
	    category: ITEM_CATEGORY.EQUIPMENT,
	    subcategory: ITEM_SUBCATEGORY.HEADGEAR,
	    stackable: false,
	    max_stack: 1,
	    weight: 1.0,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.HEAD, hand_mode: WEAPON_HAND.NONE, moveset_id: undefined, stat_mods: { p_def: 2, m_def: 1 } }
	};

	_items.itm_gloves = {
	    id: "itm_gloves",
	    name: "Guantes",
	    category: ITEM_CATEGORY.EQUIPMENT,
	    subcategory: ITEM_SUBCATEGORY.GLOVES,
	    stackable: false,
	    max_stack: 1,
	    weight: 0.6,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.HANDS, hand_mode: WEAPON_HAND.NONE, moveset_id: undefined, stat_mods: { p_def: 1, atk: 1 } }
	};

	_items.itm_boots = {
	    id: "itm_boots",
	    name: "Botas",
	    category: ITEM_CATEGORY.EQUIPMENT,
	    subcategory: ITEM_SUBCATEGORY.BOOTS,
	    stackable: false,
	    max_stack: 1,
	    weight: 1.2,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.FEET, hand_mode: WEAPON_HAND.NONE, moveset_id: undefined, stat_mods: { p_def: 2 } }
	};

	_items.itm_chestplate = {
	    id: "itm_chestplate",
	    name: "Coraza",
	    category: ITEM_CATEGORY.EQUIPMENT,
	    subcategory: ITEM_SUBCATEGORY.CHESTPLATE,
	    stackable: false,
	    max_stack: 1,
	    weight: 3.5,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.CHEST, hand_mode: WEAPON_HAND.NONE, moveset_id: undefined, stat_mods: { p_def: 5, hp_max: 15 } }
	};

	_items.itm_leggings = {
	    id: "itm_leggings",
	    name: "Grebas",
	    category: ITEM_CATEGORY.EQUIPMENT,
	    subcategory: ITEM_SUBCATEGORY.LEGGINGS,
	    stackable: false,
	    max_stack: 1,
	    weight: 2.0,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.LEGS, hand_mode: WEAPON_HAND.NONE, moveset_id: undefined, stat_mods: { p_def: 3 } }
	};
	#endregion

	#region WEAPONS
	_items.itm_sword = {
	    id: "itm_sword",
	    name: "Espada",
	    category: ITEM_CATEGORY.WEAPON,
	    subcategory: ITEM_SUBCATEGORY.LONGSWORD,
	    stackable: false,
	    max_stack: 1,
	    weight: 2.2,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.WEAPON_MAIN, hand_mode: WEAPON_HAND.DUAL_CAPABLE, moveset_id: "ms_sword_1h", stat_mods: { atk: 4 } }
	};

	_items.itm_greatsword = {
	    id: "itm_greatsword",
	    name: "Mandoble",
	    category: ITEM_CATEGORY.WEAPON,
	    subcategory: ITEM_SUBCATEGORY.GREATSWORD,
	    stackable: false,
	    max_stack: 1,
	    weight: 5.5,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.WEAPON_MAIN, hand_mode: WEAPON_HAND.TWO_HAND, moveset_id: "ms_greatsword_2h", stat_mods: { atk: 8 } }
	};

	_items.itm_dagger = {
	    id: "itm_dagger",
	    name: "Daga",
	    category: ITEM_CATEGORY.WEAPON,
	    subcategory: ITEM_SUBCATEGORY.DAGGER,
	    stackable: false,
	    max_stack: 1,
	    weight: 0.8,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.WEAPON_MAIN, hand_mode: WEAPON_HAND.DUAL_CAPABLE, moveset_id: "ms_dagger_1h", stat_mods: { atk: 3 } }
	};

	_items.itm_spear = {
	    id: "itm_spear",
	    name: "Lanza",
	    category: ITEM_CATEGORY.WEAPON,
	    subcategory: ITEM_SUBCATEGORY.SPEAR,
	    stackable: false,
	    max_stack: 1,
	    weight: 3.0,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.WEAPON_MAIN, hand_mode: WEAPON_HAND.FLEXIBLE_1H_2H, moveset_id: "ms_spear", stat_mods: { atk: 5 } }
	};

	_items.itm_katana = {
	    id: "itm_katana",
	    name: "Katana",
	    category: ITEM_CATEGORY.WEAPON,
	    subcategory: ITEM_SUBCATEGORY.KATANA,
	    stackable: false,
	    max_stack: 1,
	    weight: 2.0,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.WEAPON_MAIN, hand_mode: WEAPON_HAND.ONE_HAND, moveset_id: "ms_katana", stat_mods: { atk: 5 } }
	};

	_items.itm_scythe = {
	    id: "itm_scythe",
	    name: "Guadaña",
	    category: ITEM_CATEGORY.WEAPON,
	    subcategory: ITEM_SUBCATEGORY.SCYTHE,
	    stackable: false,
	    max_stack: 1,
	    weight: 5.0,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.WEAPON_MAIN, hand_mode: WEAPON_HAND.TWO_HAND, moveset_id: "ms_scythe", stat_mods: { atk: 7 } }
	};

	_items.itm_club = {
	    id: "itm_club",
	    name: "Garrote",
	    category: ITEM_CATEGORY.WEAPON,
	    subcategory: ITEM_SUBCATEGORY.CLUB_BATON,
	    stackable: false,
	    max_stack: 1,
	    weight: 3.2,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.WEAPON_MAIN, hand_mode: WEAPON_HAND.FLEXIBLE_1H_2H, moveset_id: "ms_club", stat_mods: { atk: 5, posture_dmg: 6 } }
	};
	#endregion

	#region ACCESSORIES
	_items.itm_ring = {
	    id: "itm_ring",
	    name: "Anillo",
	    category: ITEM_CATEGORY.ACCESSORY,
	    subcategory: ITEM_SUBCATEGORY.RING,
	    stackable: false,
	    max_stack: 1,
	    weight: 0.1,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.RING_1, hand_mode: WEAPON_HAND.NONE, moveset_id: undefined, stat_mods: { hp_max: 10 } }
	};

	_items.itm_necklace = {
	    id: "itm_necklace",
	    name: "Collar",
	    category: ITEM_CATEGORY.ACCESSORY,
	    subcategory: ITEM_SUBCATEGORY.NECKLACE,
	    stackable: false,
	    max_stack: 1,
	    weight: 0.1,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.NECK, hand_mode: WEAPON_HAND.NONE, moveset_id: undefined, stat_mods: { m_def: 2 } }
	};

	_items.itm_earring = {
	    id: "itm_earring",
	    name: "Pendiente",
	    category: ITEM_CATEGORY.ACCESSORY,
	    subcategory: ITEM_SUBCATEGORY.EARRING,
	    stackable: false,
	    max_stack: 1,
	    weight: 0.1,
	    consumable_data: undefined,
	    equip_data: { slot: EQUIP_SLOT.EARRING, hand_mode: WEAPON_HAND.NONE, moveset_id: undefined, stat_mods: { sp_max: 10 } }
	};
	#endregion

	return _items;
}

/// @desc Habilidades base / maestría (prototipo).
/// @return {Struct}
function __db_build_skills() {
	return {
	    skl_field_guard: {
	        id: "skl_field_guard",
	        name: "Guardia atenta",
	        max_rank: 3,
	        stat_mods: { p_def: 2 }
	    }
	};
}

/// @desc Artes de combate 2.5D (definición de coste y multiplicador).
/// @return {Struct}
function __db_build_artes() {
	return {
	    art_quick_slash: {
	        id: "art_quick_slash",
	        name: "Tajo rápido",
	        sp_cost: 10,
	        thumos_cost: 0,
	        damage_mult: 1.25
	    }
	};
}

/// @desc Frame data indexado por character_id -> move_id.
/// @return {Struct}
function __db_build_frame_data() {
	return {
	    chr_nameless: {
	        light_1: { startup: 5, active: 3, recovery: 10, hitstun: 14, blockstun: 11, knockback_x: 2 }
	    }
	};
}

/// @desc Enemigos base (prototipo).
/// @return {Struct}
function __db_build_enemies() {
	return {
	    enm_slime: {
	        id: "enm_slime",
	        name: "Limo",
	        level: 1,
	        hp_max: 48,
	        posture_max: 30,
	        atk: 8,
	        p_def: 2,
	        exp_reward: 15,
	        drops: [
	            { item_id: "itm_slime_gel", chance: 0.8, min_qty: 1, max_qty: 2 }
	        ]
	    }
	};
}

/// @desc Misiones base (prototipo: matar 5 enemigos).
/// @return {Struct}
function __db_build_quests() {
	return {
	    qst_cull_slimes: {
	        id: "qst_cull_slimes",
	        title: "Limpieza en la pradera",
	        objectives: [
	            { type: "kill", target_id: "enm_slime", count: 5 }
	        ],
	        rewards: {
	            exp: 60,
	            items: [{ item_id: "itm_red_potion", qty: 2 }]
	        }
	    }
	};
}

#endregion

#region GETTERS

/// @desc Helper interno para consultas seguras sobre global.db.
/// @param {String} _table_name
/// @param {String} _id
/// @param {String} _caller
/// @return {Struct, Undefined}
function __db_get_entry(_table_name, _id, _caller) {
	if (!variable_global_exists("db") || !is_struct(global.db)) {
	    show_debug_message($"[GameDB] Error en {_caller}: global.db no está inicializada.");
	    return undefined;
	}

	if (is_undefined(_id) || string(_id) == "") {
	    show_debug_message($"[GameDB] Aviso en {_caller}: ID vacío o undefined.");
	    return undefined;
	}

	var _table = global.db[$ _table_name];
	if (!is_struct(_table)) {
	    show_debug_message($"[GameDB] Error en {_caller}: tabla '{_table_name}' no existe.");
	    return undefined;
	}

	var _key = string(_id);
	if (!variable_struct_exists(_table, _key)) {
	    show_debug_message($"[GameDB] Aviso en {_caller}: ID '{_key}' no encontrado en '{_table_name}'.");
	    return undefined;
	}

	return _table[$ _key];
}

function db_get_character(_id) { return __db_get_entry("characters", _id, "db_get_character"); }
function db_get_item(_id)      { return __db_get_entry("items", _id, "db_get_item"); }
function db_get_skill(_id)     { return __db_get_entry("skills", _id, "db_get_skill"); }
function db_get_arte(_id)      { return __db_get_entry("artes", _id, "db_get_arte"); }
function db_get_enemy(_id)     { return __db_get_entry("enemies", _id, "db_get_enemy"); }
function db_get_quest(_id)     { return __db_get_entry("quests", _id, "db_get_quest"); }

/// @desc Obtiene el frame data de un movimiento para un personaje concreto.
/// @param {String} _character_id
/// @param {String} _move_id
/// @return {Struct, Undefined}
function db_get_frame_data(_character_id, _move_id) {
	var _roster = __db_get_entry("frame_data", _character_id, "db_get_frame_data");
	if (is_undefined(_roster)) {
	    return undefined;
	}

	var _move_key = string(_move_id);
	if (!variable_struct_exists(_roster, _move_key)) {
	    show_debug_message($"[GameDB] Aviso en db_get_frame_data: movimiento '{_move_key}' no encontrado para '{_character_id}'.");
	    return undefined;
	}

	return _roster[$ _move_key];
}

#endregion

#region HELPERS

/// @desc Helper interno que valida el build de una tabla.
/// @param {Any} _db_build 
function __check_build(_table_build, _name) {
	if (!is_struct(_table_build)) {
		show_debug_message($"[GameDB] ERROR FATAL en db_init/__db_build: builder {_name} no es un Struct válido.");
		return false;
	}
	return true;
}

#endregion
#endregion