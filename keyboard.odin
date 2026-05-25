#+feature dynamic-literals

package main
import rl "vendor:raylib"
import "core:reflect"
import "core:fmt"

BUTTON_SIZE :: rl.Vector2 {38, 30}
KEYBOARD_OFFSET :: rl.Vector2 {10, 150}

Keybutton :: struct {
    name: string,
    pos : rl.Vector2,
    size: rl.Vector2,
    is_press: bool
}

Keybuttons : map[rl.KeyboardKey] Keybutton = {
    .ESCAPE = {pos = {0, 0}, size = {38, 25}, name ="Esc"},
    .F1 = {pos = {45, 0}, size = {38, 25}, name ="F1"},
    .F2 = {pos = {85, 0}, size = {38, 25}, name ="F2"},
    .F3 = {pos = {125, 0}, size = {38, 25}, name ="F3"},
    .F4 = {pos = {165, 0}, size = {38, 25}, name ="F4"},

    .F5 = {pos = {210, 0}, size = {38, 25}, name ="F5"},
    .F6 = {pos = {250, 0}, size = {38, 25}, name ="F6"},
    .F7 = {pos = {290, 0}, size = {38, 25}, name ="F7"},
    .F8 = {pos = {330, 0}, size = {38, 25}, name ="F8"},
    .F9 = {pos = {375, 0}, size = {38, 25}, name ="F9"},
    .F10 = {pos = {415, 0}, size = {38, 25}, name ="F10"},
    .F11 = {pos = {455, 0}, size = {38, 25}, name ="F11"},
    .F12 = {pos = {495, 0}, size = {38, 25}, name ="F12"},
    .DELETE = {pos = {540, 0}, size = {38, 25}, name ="Del"},

    .GRAVE = {pos = {0, 35},size = {28, 30}, name = "`"},
    .ONE = {pos = {30, 35}, name = "1"},
    .TWO = {pos = {70, 35}, name = "2"},
    .THREE = {pos = {110, 35}, name = "3"},
    .FOUR = {pos = {150, 35}, name = "4"},
    .FIVE = {pos = {190, 35}, name = "5"},
    .SIX = {pos = {230, 35}, name = "6"},
    .SEVEN = {pos = {270, 35}, name = "7"},
    .EIGHT = {pos = {310, 35}, name = "8"},
    .NINE = {pos = {350, 35}, name = "9"},
    .ZERO = {pos = {390, 35}, name = "0"},
    .MINUS = {pos = {430, 35}, name = "-"},
    .EQUAL = {pos = {470, 35}, name = "="},
    .BACKSPACE = {pos = {510, 35}, size = {70, 30}, name = "<-"},

    .TAB = {pos ={0,70}, size = {48, 30}},
    .Q = {pos = {50, 70}},
    .W = {pos = {90, 70}},
    .E = {pos = {130, 70}},
    .R = {pos = {170, 70}},
    .T = {pos = {210, 70}},
    .Y = {pos = {250, 70}},
    .U = {pos = {290, 70}},
    .I = {pos = {330, 70}},
    .O = {pos = {370, 70}},
    .P = {pos = {410, 70}},
    .LEFT_BRACKET = {pos = {450, 70}, name ="["},
    .RIGHT_BRACKET = {pos = {490, 70}, name ="]"},
    .BACKSLASH = {pos = {530, 70}, size = {50, 30}, name ="\\"},

    .CAPS_LOCK = {pos = {0, 105}, size = {58, 30}, name= "Caps"},
    .A = {pos = {60, 105}},
    .S = {pos = {100, 105}},
    .D = {pos = {140, 105}},
    .F = {pos = {180, 105}},
    .G = {pos = {220, 105}},
    .H = {pos = {260, 105}},
    .J = {pos = {300, 105}},
    .K = {pos = {340, 105}},
    .L = {pos = {380, 105}},
    .SEMICOLON = {pos = {420, 105}, name = ";"},
    .APOSTROPHE= {pos = {460, 105}, name = "'"},
    .ENTER = {pos = {500, 105}, size = {80, 30}},

    .LEFT_SHIFT = {pos = {0, 140}, size = {73, 30}, name = "Shift"},
    .Z = {pos = {75, 140}},
    .X = {pos = {115, 140}},
    .C = {pos = {155, 140}},
    .V = {pos = {195, 140}},
    .B = {pos = {235, 140}},
    .N = {pos = {275, 140}},
    .M = {pos = {315, 140}},
    .COMMA = {pos = {355, 140}, name =","},
    .PERIOD = {pos = {395, 140}, name ="."},
    .SLASH = {pos = {435, 140}, name ="/"},
    .RIGHT_SHIFT = {pos = {475, 140}, size = {65, 30}, name ="Shift"},

    .LEFT_CONTROL = {pos = {0, 175}, size = {43, 30}, name = "Ctrl"},
    .LEFT_SUPER = {pos = {45, 175}, size = {43, 30}, name = "Win"},
    .LEFT_ALT = {pos = {90, 175}, size = {43, 30}, name = "Alt"},
    .SPACE = {pos = {135, 175}, size = {238, 30}, name = "Space"},
    .RIGHT_ALT = {pos = {375, 175}, size = {43, 30}, name = "Alt"},
    .RIGHT_CONTROL = {pos = {465, 175}, size = {43, 30}, name = "Ctrl"},
}

keyboard_to_rect :: proc(pos: rl.Vector2, size: rl.Vector2 = BUTTON_SIZE) -> rl.Rectangle {
    return {x = pos.x + KEYBOARD_OFFSET.x, y = pos.y + KEYBOARD_OFFSET.y, width = size.x, height = size.y}
}

keyboard_draw :: proc(atlas: rl.Texture2D, font: rl.Font, keybuttons: map[rl.KeyboardKey] Keybutton) {
    button_sprite := get_sprite_source_rect(SPRITE_MAP[BUTTON_SPRITE])
    button_press_sprite := get_sprite_source_rect(SPRITE_MAP[BUTTON_SPRESSED_SPRITE])
    for key, button in keybuttons {
        button_dest := keyboard_to_rect(button.pos, !is_vector_zero(button.size) ? button.size : BUTTON_SIZE)
        rl.DrawTexturePro(atlas, button.is_press ? button_press_sprite : button_sprite, button_dest, 0, 0, rl.WHITE)
        fmt_key := fmt.ctprint(!is_string_empty(button.name) ? button.name : reflect.enum_string(key))
        measured := rl.MeasureTextEx(font, fmt_key, 15, 0.2)
        rl.DrawTextPro(font, fmt_key, {button_dest.x + button_dest.width / 2, button_dest.y + button_dest.height / 2}, measured / 2, 0, 15, 0.2, rl.BLACK)
    }
    
    
}

count_screen_draw :: proc (atlas: rl.Texture2D, font: rl.Font, counter : Button_count ) {
    screen_sprite := get_sprite_source_rect(SPRITE_MAP[COUNT_SCREEN_SPRITE])
    screen_rect := rl.Rectangle {x = 10, y = 10, height = 120, width = 120}
    rl.DrawTexturePro(atlas, screen_sprite, screen_rect, 0, 0, rl.WHITE)
    fmt_count := fmt.ctprintfln("Key/15s : %d", counter.count) 
    counted_measured := rl.MeasureTextEx(font, fmt_count, 20, 0.2)
    rl.DrawTextPro(font, fmt_count, {screen_rect.x + screen_rect.width / 2, screen_rect.y + screen_rect.height / 2}, counted_measured / 2, 0, 20, 0.2, rl.WHITE)

}

get_is_in_keyboard :: proc(input_key: rl.KeyboardKey, keybuttons: map[rl.KeyboardKey] Keybutton)  -> bool{
    for key in keybuttons {
        if key == input_key {
            return true
        }
    }
    return false
}

is_vector_zero :: proc(vec: rl.Vector2) -> bool {
    return vec.x == 0 && vec.y == 0
}

is_string_empty :: proc(str: string) -> bool {
    return str == ""
}