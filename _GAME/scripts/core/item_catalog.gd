extends RefCounted
class_name PixelItemCatalog

# Single data source for shop presentation and battle-effect tuning.
# All visible icons are imported PNG files; this script contains data only.
const ITEMS: Array[Dictionary] = [
    {
        "id":"curse_potion", "name":"Curse Potion",
        "description":"Reduces the rival's next two clear scores by 25%.",
        "price":35, "charges_per_purchase":1,
        "icon":"res://assets/ui/items/item_curse_potion.png",
        "effect":"curse", "cooldown":22.0, "duration":0.0,
        "stack_mode":"add_capped", "stack_limit":4,
        "strength":0.75, "affected_clears":2
    },
    {
        "id":"smoke_bomb", "name":"Smoke Bomb",
        "description":"Slows the opponent's placement tempo for 6 seconds.",
        "price":30, "charges_per_purchase":1,
        "icon":"res://assets/ui/items/item_smoke_bomb.png",
        "effect":"smoke", "cooldown":28.0, "duration":6.0,
        "stack_mode":"refresh", "stack_limit":6.0
    },
    {
        "id":"ice_trap", "name":"Ice Trap",
        "description":"Freezes the rival board for 3 seconds.",
        "price":40, "charges_per_purchase":1,
        "icon":"res://assets/ui/items/item_ice_trap.png",
        "effect":"ice", "cooldown":32.0, "duration":3.0,
        "stack_mode":"refresh", "stack_limit":3.0
    },
    {
        "id":"guardian_shield", "name":"Guardian Shield",
        "description":"Blocks one hostile item effect.",
        "price":45, "charges_per_purchase":1,
        "icon":"res://assets/ui/items/item_guardian_shield.png",
        "effect":"shield", "cooldown":36.0, "duration":0.0,
        "stack_mode":"add_capped", "stack_limit":3
    },
    {
        "id":"focus_potion", "name":"Focus Potion",
        "description":"Adds 10% to your clear score for 12 seconds.",
        "price":35, "charges_per_purchase":1,
        "icon":"res://assets/ui/items/item_focus_potion.png",
        "effect":"focus", "cooldown":30.0, "duration":12.0,
        "stack_mode":"refresh", "stack_limit":12.0, "strength":1.10
    },
    {
        "id":"lucky_clover", "name":"Lucky Clover",
        "description":"Adds 40 points to your next line clear.",
        "price":30, "charges_per_purchase":1,
        "icon":"res://assets/ui/items/item_lucky_clover.png",
        "effect":"clover", "cooldown":28.0, "duration":20.0,
        "stack_mode":"refresh", "stack_limit":20.0, "bonus_score":40
    }
]

static func get_by_id(item_id: String) -> Dictionary:
    for item in ITEMS:
        if str(item.get("id", "")) == item_id:
            return item
    return {}
