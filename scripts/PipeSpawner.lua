local GameState = require("scripts.GameState")
local PipeSpawner = {}
PipeSpawner.__index = PipeSpawner

local function bodyFor(object, width, height, sensor)
    local body = object:getBody2D()
    body.type = BodyType.STATIC
    body:removeAllShapes()
    body:createBoxShape(width, height)
    body:setShapeSensor(sensor)
    body:setShapeSensorEvents(sensor)
    body:setCategoryBitsFilter(sensor and 8 or 4)
    body:setMaskBitsFilter(1)
    body:setShapeFriction(0)
    body:setShapeRestitution(0)
    body:load()
    return body
end

function PipeSpawner.new(scene, bird, camera)
    local self = setmetatable({ scene = scene, bird = bird, camera = camera,
        pairs = {}, sensors = {}, spacing = 300, width = 52, height = 320,
        gap = 148.65162, lastX = nil }, PipeSpawner)
    -- The authored pair is the design reference; runtime pairs own their bodies.
    local root = scene:findEntity("pipe_obstacle")
    for _, name in ipairs({ "pipe_down", "pipe_up", "score_sensor" }) do
        local object = Object(scene, scene:findEntity(name, root))
        object.visible = false
        object:removeBody2D()
    end
    return self
end

function PipeSpawner:makePipe(top)
    local sprite = Sprite(self.scene)
    sprite:setTexture("assets/sprites/pipe-green.png")
    sprite:setSize(self.width, self.height)
    sprite.receiveLights = false
    -- Default bottom-left pivot. Flip the artwork for the upper pipe without
    -- rotating the body, so both collider boxes share the same local bounds.
    sprite.flipY = not top
    sprite:setPosition(0, 0, 5)
    return sprite, bodyFor(sprite, self.width, self.height, false)
end

function PipeSpawner:createPair()
    local pair = {}
    pair.bottom, pair.bottomBody = self:makePipe(false)
    pair.top, pair.topBody = self:makePipe(true)
    pair.sensor = Object(self.scene)
    pair.sensor.name = "pipe_score_sensor_" .. (#self.pairs + 1)
    pair.sensor:setPosition(0, 0, 5)
    pair.sensorBody = bodyFor(pair.sensor, self.width, self.gap, true)
    self.sensors[pair.sensor.entity] = pair
    self.pairs[#self.pairs + 1] = pair
    return pair
end

function PipeSpawner:place(pair, x)
    -- At a 512-unit view height, these bounds keep both pipe ends covered
    -- and leave clearance above the 112-unit ground.
    local bottomEdge = 150 + math.random() * 100
    pair.x, pair.entered, pair.scored = x, false, false
    pair.bottomBody.position = Vector2(x, bottomEdge - self.height)
    pair.topBody.position = Vector2(x, bottomEdge + self.gap)
    pair.sensorBody.position = Vector2(x, bottomEdge)
    self.lastX = x
end

function PipeSpawner:onSensor(sensor, visitor)
    local pair = self.sensors[sensor.entity]
    if pair and visitor.entity == self.bird.entity then
        -- Defer awarding to update, after the controller checks lethal contacts.
        pair.entered = true
    end
end

function PipeSpawner:update(started)
    if not started or GameState.gameOver then return end
    local left = self.camera.position.x + self.camera.leftClip
    local right = self.camera.position.x + self.camera.rightClip
    if not self.lastX then self.lastX = math.max(right, self.bird.position.x + 400) end
    for _, pair in ipairs(self.pairs) do
        if pair.entered and not pair.scored and self.bird.position.x > pair.x + self.width then
            pair.scored = true
            GameState.addScore(1)
        end
    end
    -- Recycle only behind both the view and bird; fill ahead after resizes.
    local target = right + self.spacing * 2
    while self.lastX < target do
        local reusable
        for _, pair in ipairs(self.pairs) do
            if pair.x + self.width < math.min(left, self.bird.position.x) - self.spacing then
                reusable = pair
                break
            end
        end
        self:place(reusable or self:createPair(), self.lastX + self.spacing)
    end
end

return PipeSpawner
