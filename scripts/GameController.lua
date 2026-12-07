-- Attach to the GameController entity and assign Bird and Game Camera.
local GameState = require("scripts.GameState")
local PipeSpawner = require("scripts.PipeSpawner")
local GameController = {
    properties = {
        { name = "bird", displayName = "Bird", type = "Sprite" },
        { name = "camera", displayName = "Game Camera", type = "Camera" },
        { name = "backgroundGroup", displayName = "Background Group", type = "Object" },
        { name = "forwardSpeed", displayName = "Forward Speed", type = "float", default = 165.0 },
        { name = "flapSpeed", displayName = "Flap Speed", type = "float", default = 220.0 },
        { name = "enableRotation", displayName = "Enable Rotation", type = "bool", default = false },
        { name = "isPlaying", displayName = "Moving Forward", type = "bool", default = true },
        { name = "cameraOffset", displayName = "Camera X Offset", type = "float", default = 0.0 }
    }
}

local function actionPressed()
    if Input.isMousePressed(Input.MOUSE_BUTTON_LEFT) or Input.isTouch()
        or Input.isKeyPressed(Input.KEY_SPACE) or Input.isKeyPressed(Input.KEY_ENTER) then
        return true
    end
    for index = 0, Input.numGamepads() - 1 do
        local id = Input.getGamepadId(index)
        if Input.isGamepadButtonPressed(id, Input.GAMEPAD_BUTTON_A) then
            return true
        end
    end
    return false
end

function GameController:init()
    GameState.reset()
    if not self.bird or not self.camera then
        print("GameController: assign Bird and Game Camera in the Inspector.")
        return
    end
    self.forwardSpeed = self.forwardSpeed or 165.0
    self.cameraOffset = self.cameraOffset or 0.0
    self.flapSpeed = self.flapSpeed or 220.0
    if self.backgroundGroup then
        self.backgroundStart = self.backgroundGroup.position
        -- Use the initial follow destination, not the editor camera position,
        -- so initial camera framing does not shift the authored background.
        self.backgroundCameraStartX = self.bird.position.x + self.cameraOffset
    end
    if self.isPlaying == nil then self.isPlaying = true end
    self.birdBody = self.bird:getBody2D()
    -- Configure gameplay physics here, including when the editor still has
    -- the original static placeholder body in its open scene.
    -- The scene already centers the bird's sprite pivot.
    self.birdBody.type = BodyType.DYNAMIC
    self.birdBody:removeAllShapes()
    self.birdBody:createCircleShape(Vector2(0, 0),
        math.min(self.bird.width, self.bird.height) / 2)
    self.birdBody:setShapeFriction(0)
    self.birdBody:setShapeRestitution(0)
    self.birdBody:setShapeSensorEvents(true)
    self.birdBody:load()
    self.birdBody.fixedRotation = true
    self.birdBody.gravityScale = 0
    self.birdBody.linearVelocity = Vector2(0, 0)
    self.birdTilt = 0
    self.rotationWasEnabled = false
    self.started = false
    self.gameOver = false
    self.flapPending = false
    self.pipes = PipeSpawner.new(self.scene, self.bird, self.camera)
    RegisterEvent(self, self.scene:getPhysicsSystem().beginSensorContact2D, "onPipeSensor")
    -- Ignore a held press carried over from the menu. Treat touch and its
    -- emulated mouse press as one action.
    self.inputHeld = actionPressed()
    RegisterEngineEvent(self, "onFixedUpdate")
    RegisterEngineEvent(self, "onUpdate")
end

function GameController:onPipeSensor(sensor, sensorShape, visitor, visitorShape)
    self.pipes:onSensor(sensor, visitor)
end

function GameController:endGame()
    if self.gameOver then return end
    self.gameOver = true
    GameState.gameOver = true
    self.isPlaying = false
    self.flapPending = false
    self.birdBody.linearVelocity = Vector2(0, 0)
    self.birdBody.gravityScale = 0
    print("Game Over")
end

function GameController:checkGroundContact()
    if self.gameOver then return end
    for _, contact in ipairs(self.birdBody:getBodyContacts()) do
        local other = contact:getBodyA()
        if contact:getBodyEntityA() == self.bird.entity then
            other = contact:getBodyB()
        end
        -- Ground is category 2; solid pipes are category 4.
        local category = other:getCategoryBitsFilter()
        if category == 2 or category == 4 then
            local manifold = contact:getManifold()
            for point = 0, manifold:getPointCount() - 1 do
                -- Box2D can report speculative contacts before touching.
                if manifold:getManifoldPointSeparation(point) <= 0
                    or manifold:getManifoldPointNormalImpulse(point) > 0 then
                    self:endGame()
                    return
                end
            end
        end
    end
end

function GameController:onFixedUpdate()
    self:checkGroundContact()
    if self.gameOver then return end
    local velocity = self.birdBody.linearVelocity
    local verticalSpeed = self.started and math.max(-200, velocity.y) or 0
    if self.flapPending then
        verticalSpeed = math.max(0, self.flapSpeed)
        self.flapPending = false
    end
    self.birdBody.linearVelocity = Vector2(
        self.isPlaying and math.max(0, self.forwardSpeed) or 0, verticalSpeed)
end

function GameController:onUpdate()
    -- Check before input so a tap cannot rescue an already grounded bird.
    self:checkGroundContact()
    local pressed = actionPressed()
    if pressed and not self.inputHeld and self.isPlaying then
        if not self.started then
            self.started = true
            -- Box2D gravity is in meters/s^2; Doriax velocity is in scene points/s
            -- (64 points per meter), so a large gravity scale overwhelms a flap.
            self.birdBody.gravityScale = 0.8
        end
        self.flapPending = true
        if self.enableRotation then
            self.birdTilt = 35
            self.bird:setRotation(0, 0, self.birdTilt)
        end
    end
    self.inputHeld = pressed
    if not self.enableRotation and self.rotationWasEnabled then
        self.birdTilt = 0
        self.bird:setRotation(0, 0, 0)
    end
    self.rotationWasEnabled = self.enableRotation == true
    if self.enableRotation and self.started and not self.gameOver then
        local verticalSpeed = self.flapPending and self.flapSpeed or self.birdBody.linearVelocity.y
        local targetTilt
        if verticalSpeed >= 0 then
            targetTilt = 35 * math.min(1, verticalSpeed / math.max(1, self.flapSpeed))
        else
            targetTilt = -90 * math.min(1, -verticalSpeed / 200)
        end
        local turnSpeed = targetTilt > self.birdTilt and 25 or 10
        local blend = 1 - math.exp(-turnSpeed * math.max(0, Engine.deltatime))
        self.birdTilt = self.birdTilt + (targetTilt - self.birdTilt) * blend
        self.bird:setRotation(0, 0, self.birdTilt)
    end
    self.pipes:update(self.started)
    if self.camera then
        local position = self.camera.position
        -- The game bird is unparented; read its updated local position before
        -- the engine refreshes cached world transforms later in the frame.
        self.camera:setPosition(self.bird.position.x + self.cameraOffset, position.y, position.z)
        if self.backgroundGroup and self.backgroundStart then
            self.backgroundGroup:setPosition(
                self.backgroundStart.x + self.camera.position.x - self.backgroundCameraStartX,
                self.backgroundStart.y, self.backgroundStart.z)
        end
    end
end

return GameController
