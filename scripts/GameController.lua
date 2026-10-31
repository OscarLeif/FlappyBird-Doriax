-- Attach to the GameController entity and assign Bird and Game Camera.
local GameController = {
    properties = {
        { name = "bird", displayName = "Bird", type = "Sprite" },
        { name = "camera", displayName = "Game Camera", type = "Camera" },
        { name = "backgroundGroup", displayName = "Background Group", type = "Object" },
        { name = "forwardSpeed", displayName = "Forward Speed", type = "float", default = 120.0 },
        { name = "isPlaying", displayName = "Moving Forward", type = "bool", default = true },
        { name = "cameraOffset", displayName = "Camera X Offset", type = "float", default = 0.0 }
    }
}

function GameController:init()
    if not self.bird or not self.camera then
        print("GameController: assign Bird and Game Camera in the Inspector.")
        return
    end
    self.forwardSpeed = self.forwardSpeed or 120.0
    self.cameraOffset = self.cameraOffset or 0.0
    if self.backgroundGroup then
        self.backgroundStart = self.backgroundGroup.position
        -- Use the initial follow destination, not the editor camera position,
        -- so initial camera framing does not shift the authored background.
        self.backgroundCameraStartX = self.bird.position.x + self.cameraOffset
    end
    if self.isPlaying == nil then self.isPlaying = true end
    RegisterEngineEvent(self, "onUpdate")
end

function GameController:onUpdate()
    if self.isPlaying then
        local position = self.bird.position
        self.bird:setPosition(position.x + math.max(0, self.forwardSpeed) * Engine.deltatime,
            position.y, position.z)
    end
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
