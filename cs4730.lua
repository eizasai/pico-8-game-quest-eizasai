pico-8 cartridge // http://www.pico-8.com
version 42
__lua__

function _init()
    player={
        sprite=1,
        x=8,
        y=112,
        width=8,
        height=8,
        flipped=false,
        dx=0,
        dy=0,
        max_dx=4,
        max_dy=4,
        player_sprite_time=0,
        landed=true
    }
    gravity=1
    friction=0.75
    music(0, 10000)
end

function _update()
    process_player_actions()
    process_npc_actions()
    post_process()
end

function _draw()
    cls()
    map(0,0)
    spr(player.sprite, player.x, player.y,1,1,player.flipped)
end

function process_player_actions()
    if btn(0) then
        player.dx-=1.5
    end
    if btn(1) then
        player.dx+=1.5
    end
    if btn(2) then
        if player.landed then
            player.dy-=6
        end
    end
    if btn(3) then
        -- player.dy+=2
    end
    check_collisions(player)
    animate_player()
end

function animate_player()
    if time()-player.player_sprite_time > 0.3 then
        player.player_sprite_time = time()
        player.sprite = player.sprite + 1
        if player.sprite > 2 then
            player.sprite = 1
        end
    end
end

function process_npc_actions()

end

function post_process()
    apply_physics(player)
end

function apply_physics(entity)
    local xspeed = entity.dx
    local yspeed = entity.dy

    if yspeed < 0 then
        entity.landed=false
        entity.y = entity.y + yspeed
        entity.dy = yspeed + gravity
    elseif not entity.landed and entity.y < 120 then
        entity.y = entity.y + yspeed
        entity.dy = max(yspeed + gravity, player.max_dy)
    else 
        entity.yspeed = 0
        entity.landed = true
    end
    if xspeed > 0 then
        entity.x = entity.x + xspeed
        entity.dx = xspeed - friction
        entity.flipped = true
    elseif xspeed < 0 then
        entity.x = entity.x + xspeed
        entity.dx = xspeed + friction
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
        x1 = x - 1
        y1 = y
        x2 = x
        y2 = y + h - 1
    elseif direction == "right" then
        x1 = x + w - 1
        y1 = y - 1
        x2 = x + w - 3
        y2 = y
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
    if player.dy > 0 then
        player.landed = false
        if collide_map(player, "down", 0) then
            player.landed = true
            player.dy = 0
            player.y -= ((player.y+player.height) % 8)
        end
    elseif player.dy < 0 then
        player.landed = false
        if collide_map(player, "up", 1) then
            player.dy = 0
        end
    else
        if not collide_map(player, "down", 0) then
            player.landed = false
            player.dy = player.dy + gravity
        end
    end

    if player.dx < 0 then
        if collide_map(player, "left", 1) then
            player.dx = 0
        end
    elseif player.dx > 0 then
        if collide_map(player, "right", 1) then
            player.dx = 0
        end
    end
end

