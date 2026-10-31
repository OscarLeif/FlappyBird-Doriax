-- Texture animation only; movement belongs to GameController.
local BirdIdle = {
    properties = {
        { name = "flapFPS", displayName = "Flap FPS", type = "float", default = 10.0 }
    }
}

local FRAMES = {
    "assets/sprites/yellowbird-downflap.png",
    "assets/sprites/yellowbird-midflap.png",
    "assets/sprites/yellowbird-upflap.png",
    "assets/sprites/yellowbird-midflap.png"
}

function BirdIdle:init()
    self.bird = Sprite(self.scene, self.entity)
    self.flapFPS = self.flapFPS or 10.0
    self.flapPhase = 0
    self.frame = 1
    self.bird:setTexture(FRAMES[self.frame])
    RegisterEngineEvent(self, "onUpdate")
end

function BirdIdle:onUpdate()
    local dt = math.max(0, Engine.deltatime)
    self.flapPhase = (self.flapPhase + dt * math.max(0, self.flapFPS)) % #FRAMES
    local frame = math.floor(self.flapPhase) + 1
    if frame ~= self.frame then
        self.bird:setTexture(FRAMES[frame])
        self.frame = frame
    end
end

return BirdIdle
