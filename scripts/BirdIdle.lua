-- Texture animation only; movement belongs to GameController.
local BirdIdle = {
    properties = {
        { name = "flapFPS", displayName = "Flap FPS", type = "float", default = 10.0 }
    }
}

-- One resident texture; replacing textures each wing beat can briefly hide
-- the sprite while the next image loads. Columns are down, middle, up.
local FRAMES = { 0, 1, 2, 1 }

function BirdIdle:showFrame(frame)
    self.bird:setTextureRect(FRAMES[frame] / 3, 0, 1 / 3, 1)
end

function BirdIdle:init()
    self.bird = Sprite(self.scene, self.entity)
    self.flapFPS = self.flapFPS or 10.0
    self.flapPhase = 0
    self.frame = 1
    self.bird:setTexture("assets/sprites/yellowbird-sheet.png")
    self:showFrame(self.frame)
    RegisterEngineEvent(self, "onUpdate")
end

function BirdIdle:onUpdate()
    local dt = math.max(0, Engine.deltatime)
    self.flapPhase = (self.flapPhase + dt * math.max(0, self.flapFPS)) % #FRAMES
    local frame = math.floor(self.flapPhase) + 1
    if frame ~= self.frame then
        self:showFrame(frame)
        self.frame = frame
    end
end

return BirdIdle
