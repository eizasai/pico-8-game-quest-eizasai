pico-8 cartridge // http://www.pico-8.com
version 42
__lua__

function _init()
    player={
        sprite=1,
        x=8,
        y=120,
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
        hearts=3,
    }
    items={}
    enemies={}
    enemy_projectiles={}
    player_projectiles={}
    npcs={}
    map_beginning={x=0,y=0,sx=0,sy=0,w=15,h=4,}
    d1={x=0,y=4,sx=0,sy=32,w=15,h=7}
    add(items, {type="item",itemtype="bow",sprite=51,x=64,y=72,width=6,height=8,flipped=false})
    d2={x=0,y=10,sx=0,sy=80,w=15,h=7}
    add(enemies, {type="enemy",enemytype="slime",sprite=54,x=80,y=124,width=8,height=4,flipped=false,dx=0,dy=0,landed=true,jump_cooldown=0,friction_mult=0.5,grav_mult=1,max_dx=3,max_dy=3})
    entire_map={x=0,y=0,sx=0,sy=0,w=128,h=32,}
    maps = {map_beginning, d1, d2, entire_map}
    current_map_index = 1
    music(0, 10000)

    debug = true -- MAKE SURE TO CHANGE
    if debug then
        player.bow_equipped = true
    end
end

function _update()
    process_player_actions()
    process_npc_actions()
    post_process()
end

function _draw()
    local current_map = maps[current_map_index]
    local camera_x = 0
    local camera_y = 0
    cls()
    if player.x <= 64 then
        camera_x = 0
    elseif player.x >= 960 then
        camera_x = 896
    else
        camera_x = player.x - 64
    end
    if player.y <= 64 then
        camera_y = 0
    elseif player.y >= 192 then
        camera_y = 128
    else
        camera_y = player.y - 64
    end

    -- camera_x = player.x - 64
    -- camera_y = player.y - 64

    camera(camera_x, camera_y)
    map(current_map.x, current_map.y, current_map.sx, current_map.sy, current_map.w, current_map.h)
    spr(player.sprite, player.x, player.y,1,1,player.flipped)
    for display_hearts=1,player.hearts do
        spr(6, camera_x + (display_hearts-1) * 8 , camera_y, 1, 1)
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
            player.dy-=5
            player.jumping=true
            player.jump_cooldown=time()
        end
    end
    if btn(3) then
        player.dy-=2
    end
    if btn(4) then
        player.shooting=true
        if player.bow_equipped and time() - player.shoot_cooldown > 0.8 then
            local direction = -5
            if player.flipped then
                direction = 5
            end
            add(player_projectiles,{type="player_projectile",sprite=52,x=player.x+(player.width/2),y=player.y,width=8,height=3,flipped=player.flipped,dx=direction,dy=1,landed=false,max_dx=5,max_dy=1,friction_mult=0,grav_mult=0.5,despawn_timer=time(),damage=true})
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

    if time() - player.invicibility_cooldown > 1.5 then
        for enemy in all(enemies) do
            if check_entity_collisions(player, enemy) then
                player.hearts -= 1
                player.invicibility_cooldown = time()
            end
        end
    end
    if time() - player.invicibility_cooldown > 1.5 then
        for enemy_projectile in all(enemy_projectiles) do
            if check_entity_collisions(player, enemy_projectile) then
                player.hearts -= 1
                player.invicibility_cooldown = time()
            end
        end
    end
    apply_physics(player)
    check_collisions(player)
    animate_player()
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
        if check_entity_collisions(item, player) then
            if item.itemtype == "bow" then
                player.bow_equipped = true
            end
            del(items, item)
            sfx(5)
        end
    end
    for enemy in all(enemies) do
        if enemy.enemytype == "slime" then
            if enemy.landed and time() - enemy.jump_cooldown > 0.7 then
                enemy.jump_cooldown = time()
                randomizer = rnd({-3,3})
                enemy.dx=randomizer
                enemy.dy=-3
            end
            apply_physics(enemy)
            check_collisions(enemy)
            for player_projectile in all(player_projectiles) do
                if (check_entity_collisions(enemy, player_projectile)) and player_projectile.damage then
                    del(enemies, enemy)
                end
            end
        end
    end
    for player_projectile in all(player_projectiles) do
        apply_physics(player_projectile)
        check_collisions(player_projectile)
        if player_projectile.dx == 0 then
            player_projectile.dy = 0
        end
        if player_projectile.landed then
            player_projectile.dx = 0
        end
        if player_projectile.dx == 0 then
            player_projectile.damage = false
        end
        if time() - player_projectile.despawn_timer > 2 then
            del(player_projectiles, player_projectile)
        end
    end
end

function check_entity_collisions(entity1, entity2)
    local center_x1 = entity1.x + (entity1.width / 2)
    local center_y1 = entity1.y + (entity1.height / 2)
    local center_x2 = entity2.x + (entity2.width / 2)
    local center_y2 = entity2.y + (entity2.height / 2)
    distance = (center_x1 - center_x2)^2 + (center_y1 - center_y2) ^ 2
    if distance < (entity1.height)^2 then
        return true
    end
    return false
end

function post_process()
    determine_player_map(player)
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
        y2 = y + h - 1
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
    if entity.dy > 0 then
        entity.landed = false
        if collide_map(entity, "down", 0) and not (entity.dy < 0) then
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
end

function determine_player_map(entity)
    x = entity.x
    y = entity.y
    for map_index=1,3 do
        if check_if_in_map(x, y, maps[map_index]) then
            current_map_index = map_index
            break
        end
    end
end

function check_if_in_map(x, y, indexed_map)
    if x >= 8 * indexed_map.x and x <= 8 * (indexed_map.x + indexed_map.w) then
        if y >= 8 * indexed_map.y and y <= 8 * (indexed_map.y + indexed_map.h) then
            return true
        end
    end
    return false
end