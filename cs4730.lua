pico-8 cartridge // http://www.pico-8.com
version 42
__lua__

-- /***************************************************************************************
-- *  REFERENCES
-- *  Title: Nerdy Teacher Pico 8 Platformer Example
-- *  Author: Nerdy Teacher 
-- *  Date: 3/7/2025
-- *  URL: https://nerdyteachers.com/Explain/Platformer/
-- ***************************************************************************************/

function _init()
    player={
        sprite=1,
        x=8,
        y=16,
        width=8,
        height=8,
        flipped=false,
        dx=0,
        dy=0,
        max_dx=1,
        max_dy=8,
        player_sprite_time=0,
        landed=true,
        jumping=false,
        running=false,
        bow_equipped=false,
        jump_cooldown=0,
        shoot_cooldown=0,
        friction_mult=0.5,
        grav_mult=1,
        invicibility_cooldown=0,
        hearts=12,
    }
    items={}
    enemies={}
    enemy_projectiles={}
    player_projectiles={}
    bosses={}
    npcs={}
    map_beginning={x=0,y=0,sx=0,sy=0,w=15,h=4,}
    acquire_item={x=0,y=4,sx=0,sy=32,w=15,h=7}
    add(items, {type="item",itemtype="bow",sprite=51,x=64,y=72,width=6,height=8,flipped=false})
    shoot_intro={x=0,y=10,sx=0,sy=80,w=15,h=7}
    add(enemies, {type="enemy",enemytype="slime1",sprite=54,x=80,y=124,width=8,height=4,flipped=false,dx=0,dy=0,landed=true,jump_cooldown=0,friction_mult=0.5,grav_mult=1,max_dx=3,max_dy=3})
    button_intro={x=0,y=16,sx=0,sx=0,sy=128,w=29,h=16}
    add(enemies, {type="enemy",enemytype="skeleton",sprite=57,x=25*8,y=29*8,width=6,height=8,flipped=false,dx=0,dy=0,landed=true,move_cooldown=0,friction_mult=0.5,grav_mult=1,max_dx=3,max_dy=3})
    add(enemies, {type="enemy",enemytype="skeleton",sprite=57,x=12*8,y=21*8,width=6,height=8,flipped=false,dx=0,dy=0,landed=true,move_cooldown=0,friction_mult=0.5,grav_mult=1,max_dx=3,max_dy=3})
    climb_map={x=28,y=4,sx=28*8,sy=8*4,w=43-28,h=28}
    add(items, {type="item",itemtype="heart",sprite=21,x=29*8,y=24*8,width=8,height=8,flipped=false})
    add(enemies, {type="enemy",enemytype="goblin",sprite=58,x=41*8,y=24*8,width=7,height=8,flipped=false,dx=0,dy=0,landed=true,shoot_cooldown=0,friction_mult=0.5,grav_mult=1,max_dx=1,max_dy=3})
    add(enemies, {type="enemy",enemytype="goblin",sprite=58,x=29*8,y=18*8,width=7,height=8,flipped=true,dx=0,dy=0,landed=true,shoot_cooldown=0,friction_mult=0.5,grav_mult=1,max_dx=1,max_dy=3})
    add(enemies, {type="enemy",enemytype="goblin",sprite=58,x=41*8,y=18*8,width=7,height=8,flipped=false,dx=0,dy=0,landed=true,shoot_cooldown=0,friction_mult=0.5,grav_mult=1,max_dx=1,max_dy=3})
    add(enemies, {type="enemy",enemytype="goblin",sprite=58,x=41*8,y=12*8,width=7,height=8,flipped=false,dx=0,dy=0,landed=true,shoot_cooldown=0,friction_mult=0.5,grav_mult=1,max_dx=1,max_dy=3})
    intermediate_fall={x=42,y=4,sx=42*8,sy=4*8,w=4,h=28}
    boss_room1={x=45,y=14,sx=45*8,sy=14*8,w=76-45,h=32-14}
    game_win_room={}
    entire_map={x=0,y=0,sx=0,sy=0,w=128,h=32,}
    maps = {map_beginning, acquire_item, shoot_intro, button_intro, climb_map, intermediate_fall, boss_room1, entire_map}
    current_map_index = 1
    music(0, 10000)
    camera_location = {x=0,y=0}
    npc_render_buffer={}
    game_over = false
    game_over_location={x=0,y=0}

    spawned_boss1 = false
    boss_room1_index = 7
    game_win = false

    -- debug = true -- MAKE SURE TO CHANGE
    -- if debug then
    --     player.bow_equipped = true
    --     player.hearts = 100
    --     player.x=43*8 --CHANGE START COORDINATES
    --     player.y=30*8
    -- end
end

function _update()
    if not game_over then
        process_player_actions()
    end
    process_npc_actions()
    post_process()
end

function _draw()
    local current_map = maps[current_map_index]
    local camera_x = camera_location.x
    local camera_y = camera_location.y
    cls()
    if game_over then
        camera(camera_x, camera_y)
        map(current_map.x, current_map.y, current_map.sx, current_map.sy, current_map.w, current_map.h)
        spr(6, game_over_location.x, game_over_location.y, 1, 1)
        spr(204, camera_location.x+48, camera_location.y+16, 4, 2)
    else
        camera(camera_x, camera_y)
        map(current_map.x, current_map.y, current_map.sx, current_map.sy, current_map.w, current_map.h)
        spr(player.sprite, player.x, player.y,1,1,player.flipped)
        for display_hearts=1,player.hearts do
            spr(21, camera_x + (display_hearts-1) * 8 , camera_y, 1, 1)
        end
    end
    for npc in all(enemies) do
        if check_if_in_map(npc.x, npc.y, current_map) then
            spr(npc.sprite,npc.x,npc.y,1,1,npc.flipped)
        end
    end
    for npc in all(items) do
        if check_if_in_map(npc.x, npc.y, current_map) then
            spr(npc.sprite,npc.x,npc.y,1,1,npc.flipped)
        end
    end
    for npc in all(player_projectiles) do
        if check_if_in_map(npc.x, npc.y, current_map) then
            spr(npc.sprite,npc.x,npc.y,1,1,npc.flipped)
        end
    end
    for npc in all(enemy_projectiles) do
        if check_if_in_map(npc.x, npc.y, current_map) then
            spr(npc.sprite,npc.x,npc.y,1,1,npc.flipped)
        end
    end
    for npc in all(bosses) do
        spr(npc.sprite,npc.x,npc.y,npc.sw,npc.sh,npc.flipped)
    end
end

function process_player_actions()
    if btn(0) then
        player.dx-=1
        player.running=true
    end
    if btn(1) then
        player.dx+=1
        player.running=true
    end
    if btn(2) then
        if player.landed and time() - player.jump_cooldown > 0.5 then
            player.dy-=6
            player.jumping=true
            player.jump_cooldown=time()
        end
    end
    if btn(3) then
        if collide_map(player, "down", 4) then
            player.dy+=8
        end
    end
    if btn(4) then
        player.shooting=true
        if player.bow_equipped and time() - player.shoot_cooldown > 0.8 then
            local direction = -5
            if player.flipped then
                direction = 5
            end
            add(player_projectiles,{type="projectile",sprite=52,x=player.x+(player.width/2),y=player.y,width=8,height=3,flipped=player.flipped,dx=direction,dy=1,landed=false,max_dx=5,max_dy=1,friction_mult=0,grav_mult=0.5,despawn_timer=time(),damage=true})
            player.shooting=true
            player.shoot_cooldown=time()
        end
    end
    if btn(5) then
        player.swinging=true
    end

    if player.dx == 0 then
        player.running = false
    end

    if time() - player.invicibility_cooldown > 1 then
        for enemy in all(enemies) do
            if check_entity_collisions(player, enemy) then
                sfx(6)
                player.hearts -= 1
                player.invicibility_cooldown = time()
            end
        end
    end
    if time() - player.invicibility_cooldown > 1 then
        for enemy_projectile in all(enemy_projectiles) do
            if enemy_projectile.damage and check_entity_collisions(player, enemy_projectile) then
                sfx(6)
                del(enemy_projectiles, enemy_projectile)
                player.hearts -= 1
                player.invicibility_cooldown = time()
            end
        end
    end
    if time() - player.invicibility_cooldown > 1 then
        if collide_map(player, "down", 3) then
            sfx(6)
            player.hearts -= 1
            player.invicibility_cooldown = time()
        end
    end
    if time() - player.invicibility_cooldown > 1 then
        for boss in all(bosses) do
            if check_entity_collisions(player, boss) then
                current_map_index = 0
                sfx(6)
                player.hearts -= 1
                player.invicibility_cooldown = time()
            end
        end
    end
    apply_physics(player)
    check_collisions(player)
    animate_player()
    if player.hearts < 1 and not game_over then
        game_over = true
        game_over_location.x = player.x
        game_over_location.y = player.y
    end
end

function animate_player()
    if time() - player.shoot_cooldown < 0.4 then
        player.sprite = 5
    elseif player.running then
        if player.sprite < 3 then
            player.sprite = 3
        end
        if time()-player.player_sprite_time > 0.2 then
            player.player_sprite_time = time()
            player.sprite = player.sprite + 1
            if player.sprite > 4 then
                player.sprite = 3
            end
        end
    else    
        if time()-player.player_sprite_time > 0.3 then
            player.player_sprite_time = time()
            player.sprite = player.sprite + 1
            if player.sprite > 2 then
                player.sprite = 1
            end
        end
    end
end

function process_npc_actions()
    local randomizer = 0
    for item in all(items) do
        if check_entity_collisions(item, player) and current_map_index == determine_entity_map(item) then
            if item.itemtype == "bow" then
                player.bow_equipped = true
            elseif item.itemtype == "heart" then
                player.hearts += 1
            end
            del(items, item)
            music(-1)
            sfx(5)
            music(0, 10000)
        end
    end
    for player_projectile in all(player_projectiles) do
        apply_physics(player_projectile)
        if collide_map(player_projectile, "right", 2) then
            mset(27, 23, 40)
            sfx(8)
            for door_x=27,28 do
                for door_y=28,30 do
                    mset(door_x, door_y, 22)
                end
            end
        end
        check_collisions(player_projectile)
        if player_projectile.dx == 0 and player_projectile.dy == 0 then
            player_projectile.damage = false
        elseif player_projectile.dx == 0 then
            player_projectile.dy = 0
        elseif player_projectile.landed then
            player_projectile.dx = 0
        end
        if time() - player_projectile.despawn_timer > 2 then
            del(player_projectiles, player_projectile)
        end
    end
    for enemy_projectile in all(enemy_projectiles) do
        apply_physics(enemy_projectile)
        check_collisions(enemy_projectile)
        if enemy_projectile.dx == 0 and enemy_projectile.dy == 0 then
            enemy_projectile.damage = false
        elseif enemy_projectile.dx == 0 then
            enemy_projectile.dy = 0
        elseif enemy_projectile.landed then
            enemy_projectile.dx = 0
        end
        if time() - enemy_projectile.despawn_timer > 2 then
            del(enemy_projectiles, enemy_projectile)
        end
    end
    for enemy in all(enemies) do
        if enemy.enemytype == "slime" or enemy.enemytype == "slime1" then
            if enemy.landed and time() - enemy.jump_cooldown > 0.7 then
                enemy.jump_cooldown = time()
                randomizer = rnd({-3,3})
                enemy.dx=randomizer
                enemy.dy=-3
            end
        elseif enemy.enemytype == "skeleton" then
            if time() - enemy.move_cooldown > 0.5 then
                enemy.move_cooldown = time()
                if abs(player.y - enemy.y) < 30 and abs(player.x - enemy.x) < 56 then
                    if player.x > enemy.x then
                        enemy.dx = 3
                    else
                        enemy.dx = -3
                    end
                else
                    randomizer = rnd({-3,3})
                    enemy.dx=randomizer
                end
            end
        elseif enemy.enemytype == "goblin" then
            if time() - enemy.shoot_cooldown > 1.5 then
                if abs(player.y - enemy.y) < 30 and current_map_index == determine_entity_map(enemy) then
                    enemy.shoot_cooldown = time()
                    local direction = -5
                    if enemy.flipped then
                        direction = 5
                    end
                    add(enemy_projectiles,{type="projectile",sprite=59,x=enemy.x+(enemy.width/2),y=enemy.y,width=8,height=3,flipped=enemy.flipped,dx=direction,dy=1,landed=false,max_dx=5,max_dy=1,friction_mult=0,grav_mult=0.5,despawn_timer=time(),damage=true})
                end
            end
        end
        -- if current_map_index == determine_entity_map(enemy) then
        apply_physics(enemy)
        check_collisions(enemy)
        for player_projectile in all(player_projectiles) do
            if (check_entity_collisions(player_projectile, enemy)) and player_projectile.damage then
                if current_map_index == 3 and enemy.enemytype == "slime1" then
                    for block_x=1,13 do
                        mset(block_x, 16, 36)
                    end
                end
                del(enemies, enemy)
                del(player_projectiles, player_projectile)
                sfx(7)
            end
        end
        -- end
    end
    for boss in all(bosses) do
        if boss.enemytype == "cat" then
            if time() - boss.start_cooldown < 0.5 then
                boss.dx = 0
            elseif time() - boss.start_cooldown < 2.5 then
                boss.dx=2
                boss.shoot_cooldown = time()
            elseif time() - boss.action_cooldown > 0.5 then
                boss.action_cooldown = time()
                randomizer = rnd({1, 2, 3, 4})
                if randomizer == 1 and boss.landed and time() - boss.jump_cooldown > 0.7 then
                    boss.jump_cooldown = time()
                    randomizer = rnd({-6,6})
                    boss.dx=randomizer
                    boss.dy=-7
                    boss.action_cooldown = time()
                end
                if randomizer == 2 and time() - boss.shoot_cooldown > 0.7 then
                    boss.shoot_cooldown = time()
                    if player.x > boss.x then
                        boss.flipped=true
                    else
                        boss.flipped=false
                    end
                    local direction = -5
                    if boss.flipped then
                        direction = 5
                    end
                    add(enemy_projectiles,{type="projectile",sprite=48,x=boss.x+(boss.width/2)+direction,y=boss.y+(3*boss.height/4),width=8,height=3,flipped=boss.flipped,dx=direction,dy=0,landed=false,max_dx=5,max_dy=1,friction_mult=0,grav_mult=0,despawn_timer=time(),damage=true})
                    boss.action_cooldown = time()
                end
                if randomizer == 3 then
                    if player.x > boss.x then
                        boss.dx = 6
                    else
                        boss.dx = -6
                    end
                end
            end
            if not boss.landed then
                boss.sprite = 132
            elseif time() - boss.shoot_cooldown < 0.5 then
                boss.sprite = 136
            else
                boss.sprite = 128
            end
        end
        apply_physics(boss)
        check_collisions(boss)
        for player_projectile in all(player_projectiles) do
            if (check_entity_collisions(player_projectile, boss)) and player_projectile.damage then
                boss.health -= 1
                sfx(7)
                del(player_projectiles, player_projectile)
            end
            if boss.health < 1 then
                del(bosses,boss)
                music(-1)
                sfx(5)
                music(0, 10000)
                game_win = true
                current_map_index = 8
                sfx(8)
                for door_x=73,75 do
                    for door_y=26,30 do
                        mset(door_x, door_y, 22)
                    end
                end
            end
        end
    end
end

function check_entity_collisions(entity1, entity2)
    local center_x1 = (entity1.x + (entity1.width / 2)) / 8
    local center_y1 = (entity1.y + (entity1.height / 2)) / 8
    local center_x2 = (entity2.x + (entity2.width / 2)) / 8
    local center_y2 = (entity2.y + (entity2.height / 2)) / 8
    if determine_entity_map(entity1) == determine_entity_map(entity2) then
        distance = (center_x1 - center_x2)^2 + (center_y1 - center_y2) ^ 2
        if distance < (entity2.width / 16)^2 then
            return true
        end
    end
    return false
end

function post_process()
    if not game_win then
        current_map_index = determine_entity_map(player)
    end
    if current_map_index == boss_room1_index and not spawned_boss1 then
        spawned_boss1 = true
        add(bosses, {type="boss",enemytype="cat",sprite=136,sw=4,sh=4,x=49*8,y=27*8,width=32,height=29,flipped=false,dx=0,dy=0,landed=true,shooting=false,action_cooldown=0,shoot_cooldown=0,jump_cooldown=0,start_cooldown=time(),friction_mult=0.5,grav_mult=0.5,max_dx=6,max_dy=7,health=20})
        for door_y=28,30 do
            sfx(8)
            mset(45,door_y,23)
        end
    end
    if not game_over then
        update_camera_location()
    end
end

function update_camera_location()
    if player.x <= 64 then
        camera_location.x = 0
    elseif player.x >= 960 then
        camera_location.x = 896
    else
        camera_location.x = player.x - 64
    end
    if player.y <= 64 then
        camera_location.y = 0
    elseif player.y >= 192 then
        camera_location.y = 128
    else
        camera_location.y = player.y - 64
    end
end

function apply_physics(entity)
    local xspeed = entity.dx
    local yspeed = entity.dy
    local friction = entity.friction_mult
    local gravity = entity.grav_mult
    if yspeed < 0 then
        entity.landed=false
        entity.y = entity.y + yspeed
        entity.dy = yspeed + gravity
    elseif not entity.landed then
        entity.y = entity.y + yspeed
        entity.dy = min(yspeed + gravity, entity.max_dy)
    else 
        entity.dy = 0
        entity.landed = true
    end
    if xspeed > 0 then
        entity.dx = min(xspeed - friction, entity.max_dx)
        entity.x = entity.x + xspeed
        entity.flipped = true
    elseif xspeed < 0 then
        entity.dx = max(xspeed + friction, -entity.max_dx)
        entity.x = entity.x + xspeed
        entity.flipped = false
    end

end

--function from nerdy teacher example
function collide_map(entity, direction, flag)
    local x = entity.x
    local y = entity.y
    local w = entity.width
    local h = entity.height
    local x1 = 0
    local x2 = 0
    local y1 = 0
    local y2 = 0

    if direction == "left" then
        x1 = x 
        y1 = y
        x2 = x + 1
        y2 = y + h - 1
    elseif direction == "right" then
        x1 = x + w - 1
        y1 = y
        x2 = x + w
        y2 = y + h - 2
    elseif direction == "up" then
        x1 = x + 2    
        y1 = y - 1
        x2 = x + w - 3  
        y2 = y
    elseif direction == "down" then
        x1 = x + 2
        y1 = y + h
        x2 = x + w - 3
        y2 = y + h
    end
    x1 /= 8
    y1 /= 8
    x2 /= 8
    y2 /= 8
    if fget(mget(x1,y1), flag)
    or fget(mget(x1,y2), flag)
    or fget(mget(x2,y1), flag)
    or fget(mget(x2,y2), flag) then
        return true
    else
        return false
    end
end

--nerdy teacher example collisions
function check_collisions(entity)
    local gravity = entity.grav_mult
    if entity.dx < 0 then
        if collide_map(entity, "left", 1) then
            entity.dx = 0
            entity.x += ((entity.width - entity.x) % 8)
        end
    elseif entity.dx > 0 then
        if collide_map(entity, "right", 1) then
            entity.dx = 0
            entity.x -= ((entity.x + entity.width) % 8)
        end
    end
    if entity.dy > 0 then
        entity.landed = false
        if collide_map(entity, "down", 4) and not (entity.dy < 0) and entity.type != "projectile" then
            entity.landed = true
            entity.dy = 0
            entity.y -= ((entity.y+entity.height) % 8)
        elseif collide_map(entity, "down", 0) and not (entity.dy < 0) then
            entity.landed = true
            entity.dy = 0
            entity.y -= ((entity.y+entity.height) % 8)
        end
    elseif entity.dy < 0 then
        entity.landed = false
        if collide_map(entity, "up", 1) then
            entity.dy = 0
        end
    else
        if not collide_map(entity, "down", 0) then
            entity.landed = false
            entity.dy = entity.dy + gravity
        end
    end
end

function determine_entity_map(entity)
    x = entity.x
    y = entity.y
    for map_index=1,count(maps) do
        if check_if_in_map(x, y, maps[map_index]) then
            return map_index
        end
    end
    return 1
end

function check_if_in_map(x, y, indexed_map)
    if x > 8 * indexed_map.x and x < 8 * (indexed_map.x + indexed_map.w) then
        if y > 8 * indexed_map.y and y < 8 * (indexed_map.y + indexed_map.h) then
            return true
        end
    end
    return false
end