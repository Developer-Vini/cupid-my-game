local player = {
  x = 250,
  y = 300,
  speed = 250,
  vel = 1,
  size = 22,
  hp = 5,
}

local spawTimer = 0
local enemies = {}
local bullets = {}
local gameOver = false
local score = 0

local shootColdown = 0

function love.load()
  love.graphics.setBackgroundColor(0.06, 0.07, 0.10)
  love.window.setMode(800, 600)
end

function spawEnemy()
    local side = math.random(1, 4)
    local x
    local y

    if side == 1 then
      x, y = math.random(0, 800), -40
    elseif side == 2 then
      x, y = 800, math.random(0, 600)
    elseif side == 3 then
      x,y = math.random(0, 800), 630
    else
      x, y = -30, math.random(0, 600)
    end

    table.insert(enemies, { x = x, y = y, size = 22, speed = math.random(75, 130)})
end
function love.update(dt)

  if gameOver then
    if love.keyboard.isDown("t") then
      love.load()
      bullets = {}
      enemies = {}
      score = 0
      gameOver = false
      player.hp = 5
    end
    return
  end

  local directionX = 0
  local directionY = 0

  if love.keyboard.isDown("w") then directionY = directionY - 2 end
  if love.keyboard.isDown("s") then directionY = directionY + 2 end
  if love.keyboard.isDown("a") then directionX = directionX - 2 end
  if love.keyboard.isDown("d") then directionX = directionX + 2 end

  local lenght = math.sqrt(directionX * directionX + directionY * directionY)

  if lenght > 0 then
    directionX = directionX / lenght
    directionY = directionY / lenght
  end

  player.x = player.x + directionX * player.speed * dt
  player.y = player.y + directionY * player.speed * dt

  player.x = math.max(player.size / 2, math.min(800 - player.size /2, player.x))
  player.y = math.max(player.size / 2, math.min(600 - player.size /2, player.y))


  shootColdown = shootColdown - dt

  if love.mouse.isDown(1) and shootColdown <= 0 then
    local targetX, targetY = love.mouse.getPosition()
    local angle = math.atan2(targetY - player.y, targetX - player.x)
    table.insert(bullets, {x = player.x, y = player.y, velX = math.cos(angle) * 500, velY = math.sin(angle) * 500, size = 8})

    shootColdown = 0.2
  end
  for i = #bullets, 1, -1 do
    local bullet = bullets[i]

    bullet.x = bullet.x + bullet.velX * dt
    bullet.y = bullet.y + bullet.velY * dt

    if bullet.x < 0 or bullet.x > 800 or bullet.y < 0 or bullet.y > 600 then
      table.remove(bullets, i)
    end

  end

  spawTimer = spawTimer + dt
  if spawTimer >= 1 then
    spawEnemy()
    spawTimer = 0
  end

  for i = #enemies, 1, -1 do
    local enemy = enemies[i]
    local angle = math.atan2(player.y - enemy.y, player.x - enemy.x)

    enemy.x = enemy.x + math.cos(angle) * enemy.speed * dt
    enemy.y = enemy.y + math.sin(angle) * enemy.speed * dt

    local distancePlayer = math.sqrt((player.x - enemy.x)^2 + (player.y - enemy.y)^2)

    if distancePlayer < (player.size + enemy.size) / 2 then
      player.hp = player.hp - 1
      table.remove(enemies, i)

      if player.hp <= 0 then
        gameOver = true
      end
    end
  end

  for i = #enemies, 1, -1 do
    local enemy = enemies[i]
    for j = #bullets, 1, -1 do
      local bullet = bullets[j]
      local distance = math.sqrt((enemy.x - bullet.x)^2 + (enemy.y - bullet.y)^2)

      if distance < (enemy.size + bullet.size) / 2 then
        table.remove(enemies, i)
        table.remove(bullets, j)
        score = score + 1
        break
      end
    end
  end
end

function love.draw()

  love.graphics.setColor(0.2, 0.6, 2)
  love.graphics.rectangle("fill", player.x - player.size / 2, player.y - player.size / 2, player.size, player.size)

  if gameOver then
    love.graphics.setColor(1, 0.2, 0.2)
    love.graphics.printf("game over", 0, 240, 800, "center")

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("score: " .. score .. "\nPresss [T]", 0, 290, 800, "center")
  end

  love.graphics.setColor(1, 1, 0.2)
  for _, bullet in ipairs(bullets) do
    love.graphics.rectangle("fill", bullet.x - bullet.size / 2, bullet.y - bullet.size / 2, bullet.size, bullet.size)
  end

  love.graphics.setColor(1, 0.2, 0.25)
  for _, e in ipairs(enemies) do
    love.graphics.rectangle("fill", e.x - e.size / 2, e.y - e.size /2, e.size, e.size)
  end

  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Score: " .. score)
end
