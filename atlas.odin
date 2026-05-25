#+feature dynamic-literals

package main
import rl "vendor:raylib"
import "core:strings"

GAME_ATLAS: string : "assets/Keyboard_moji.png"
Sprite_desc :: struct {
    x: f32,
    y: f32, 
    w: f32,
    h: f32,
    
    count : int
}

KEY_PRESS_PARTICLE_SPRITE :: "Keypress_particle_sprite"
COUNT_SCREEN_SPRITE :: "Count_screen_sprite"
BUTTON_SPRITE :: "Button_sprite"
BUTTON_SPRESSED_SPRITE :: "Button_pressed_sprite"
HAPPY_SPRITE :: "Happy_sprite"
SAD_SPRITE :: "Sad_sprite"
CRY_SPRITE :: "Cry_sprite"
SPRITE_MAP : map[string] Sprite_desc = {
    KEY_PRESS_PARTICLE_SPRITE = { x = 0, y = 0, w = 32, h = 32},
    COUNT_SCREEN_SPRITE = { x = 32, y = 0, w = 32, h = 32},
    BUTTON_SPRITE = { x = 0, y = 32, w = 32, h = 32},
    BUTTON_SPRESSED_SPRITE = { x = 32, y = 32, w = 32, h = 32},
    HAPPY_SPRITE = { x = 0, y = 64, w = 32, h = 32},
    SAD_SPRITE = { x = 32, y = 64, w = 32, h = 32},
    CRY_SPRITE = { x = 64, y = 64, w = 32, h = 32},
}

load_atlas :: proc (game: ^GameState) {
    game.atlas = rl.LoadTexture(strings.clone_to_cstring(GAME_ATLAS, context.temp_allocator))
}
load_font :: proc (game: ^GameState) {
    game.font = rl.LoadFont("assets/Roboto-Regular.ttf")
}
get_sprite_source_rect :: proc(sprite_desc : Sprite_desc, is_flip: bool = false) -> rl.Rectangle {
    return {x = sprite_desc.x, y= sprite_desc.y, width = sprite_desc.w * (is_flip ? -1 : 1), height = sprite_desc.h}
}