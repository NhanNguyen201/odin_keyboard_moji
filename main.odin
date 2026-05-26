package main

import rl "vendor:raylib"
import "core:mem"
import "core:fmt"
SCREEN_WIDTH :: 720
SCREEN_HEIGHT :: 400
PIXEL_WINDOW_HEIGHT :: 180



main :: proc () {
    track: mem.Tracking_Allocator
    mem.tracking_allocator_init(&track, context.allocator)
    context.allocator = mem.tracking_allocator(&track)
    
    rl.SetConfigFlags({.WINDOW_TRANSPARENT, .WINDOW_TOPMOST})
    rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Keyboard_moji")
    game : GameState
    game.button_count.timer.max_time = COUNTER_MAX_TIME
    game.keybuttons = Keybuttons
    game.emotion_manager.timer.max_time = EMOTION_TIMER_MAX
    game.shader_manager.shader = rl.LoadShader("", "shader/shader.frag")
    game.shader_manager.shader_args.target = rl.LoadRenderTexture(SCREEN_WIDTH, SCREEN_HEIGHT)
    shader_loccations := get_shader_locs(game.shader_manager.shader)
    resolution := [2]f32 {
        f32(SCREEN_WIDTH),
        f32(SCREEN_HEIGHT),
    }
     rl.SetShaderValue(
        game.shader_manager.shader,
        shader_loccations.screen_size_loc,
        &resolution[0],
        rl.ShaderUniformDataType.VEC2,
    )
    load_atlas(&game)
    load_font(&game)
    rl.SetExitKey(.KEY_NULL)
    rl.SetTargetFPS(60)
    defer {
        for _, entry in track.allocation_map {
            fmt.eprintf("%v leak %v bytes \n", entry.location, entry.size)
        }
        for entry in track.bad_free_array {
            fmt.eprintf("%v bad free \n", entry.location)
            
        }
        mem.tracking_allocator_destroy(&track)
        free_all(context.temp_allocator)
        rl.UnloadFont(game.font)
        rl.UnloadTexture(game.atlas)
        rl.CloseWindow()
        
    }
 

    for !rl.WindowShouldClose() {
        shader_target := game.shader_manager.shader_args.target

        game_update(&game)

        
        rl.BeginTextureMode(shader_target)
        
        rl.ClearBackground(rl.Color {220,200,220,255})
        game_draw(&game)
        
        rl.EndTextureMode()

        rl.BeginDrawing()
        rl.ClearBackground(rl.Color {50,50,50, 220})

        rl.BeginShaderMode(game.shader_manager.shader)
        rl.DrawTextureRec(
            shader_target.texture,
            rl.Rectangle{
                0,
                0,
                f32(shader_target.texture.width),
                -f32(shader_target.texture.height),
            },
            rl.Vector2{0, 0},
            rl.WHITE,
        )
        rl.EndShaderMode()
        count_screen_draw(game.atlas, game.font, game.button_count)
        
        rl.EndDrawing()
    }
}