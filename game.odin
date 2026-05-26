package main

import rl "vendor:raylib"
import "core:math/rand"

COUNTER_MAX_TIME: f32: 15.
EMOTION_TIMER_MAX: f32: 2
Timer :: struct {
    max_time: f32,
    current : f32
}

Button_count :: struct {
    count: int,
    timer: Timer
}

Emotions:: enum {
    HAPPY,
    SAD,
    CRY
}

Emotion_manager :: struct {
    timer: Timer,
    emotion: Emotions,
    happiness: f32
}

GameState :: struct {
    game_time: f32,
    atlas: rl.Texture2D,
    font: rl.Font,
    button_count: Button_count,
    particle_systems: Particles_systems,
    keybuttons: map[rl.KeyboardKey] Keybutton,
    shader_manager: Shader_manager,
    emotion_manager: Emotion_manager
}


game_update :: proc(game: ^GameState) {
    dt := rl.GetFrameTime()

    game.game_time += dt    
    shader_locs := get_shader_locs(game.shader_manager.shader)


    rl.SetShaderValue(
        game.shader_manager.shader,
        shader_locs.uTime,
        &game.game_time,
        rl.ShaderUniformDataType.FLOAT
    )
    emotion_update(&game.emotion_manager, dt)
    button_count_update(&game.button_count, &game.keybuttons, &game.emotion_manager, &game.particle_systems, dt)
    particles_systems_update(&game.particle_systems, dt)
}

button_count_update:: proc(counter : ^Button_count, game_keyboard: ^map[rl.KeyboardKey] Keybutton, emotion_manager: ^Emotion_manager,particle_systems: ^Particles_systems, dt: f32) {
    get_pressed := rl.GetKeyPressed()
    
    if get_pressed != .KEY_NULL {
        counter.count += 1
        emotion_manager.timer.current = emotion_manager.timer.max_time
        emotion_manager.happiness = min(100, emotion_manager.happiness + 1)

        add_particle(particle_systems, {
            sprite_source = get_sprite_source_rect(SPRITE_MAP[KEY_PRESS_PARTICLE_SPRITE]),
            timer = {max_time = 0.5, current = 0.5},
            sprite_count = 1,
            size = {50, 50},
            vel = {(rand.float32() - rand.float32()) * 80, -50},
            position = {300 + rand.float32() * 50, 100},
            is_blur = true,
            color = rand.choice(Keypress_color)
        })
        if get_is_in_keyboard(get_pressed, game_keyboard^) {
            button := &game_keyboard[get_pressed]
            button.is_press = true
        }
    }

    for key, &button in game_keyboard {
        if rl.IsKeyReleased(key) && button.is_press {
            button.is_press = false
        }
    }

    counter.timer.current -= dt

    if counter.timer.current <= 0 {
        counter.count = 0
        counter.timer.current = counter.timer.max_time
    }
}

game_draw:: proc(game: ^GameState) {
    emotion_draw(game.atlas,  game.emotion_manager.emotion)
    keyboard_draw(game.atlas, game.font, game.keybuttons)
    particles_systems_draw(game.atlas, game.particle_systems)
}

emotion_update :: proc(emo_manager: ^Emotion_manager, dt: f32) {
    if emo_manager.happiness > 0 {
        if emo_manager.timer.current > 0 {
            emo_manager.timer.current -= dt
        } else {
            emo_manager.happiness = max(0, emo_manager.happiness - 5)
            emo_manager.timer.current = emo_manager.timer.max_time
        }
    }

    if emo_manager.happiness < 30 {
        emo_manager.emotion = .CRY
    } else if emo_manager.happiness >= 30 && emo_manager.happiness < 50 {
        emo_manager.emotion = .SAD
    } else {
        emo_manager.emotion = .HAPPY
    }
}

emotion_draw :: proc(atlas: rl.Texture2D, emotion: Emotions) {
    sprite_source : rl.Rectangle 
    sprite_dest := rl.Rectangle {x = 150, y = -80, width = 400, height = 400}
    switch emotion {
        case .HAPPY :{
            sprite_source = get_sprite_source_rect(SPRITE_MAP[HAPPY_SPRITE])
        }
        case .SAD : {
            sprite_source = get_sprite_source_rect(SPRITE_MAP[SAD_SPRITE])

        }
        case .CRY : {
            sprite_source = get_sprite_source_rect(SPRITE_MAP[CRY_SPRITE])

        }
    }
    rl.DrawTexturePro(atlas, sprite_source, sprite_dest, 0, 0, rl.WHITE)
} 