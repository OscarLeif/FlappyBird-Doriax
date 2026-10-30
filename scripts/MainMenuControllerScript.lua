local MainMenuControllerScript = {
    properties = {
        { name = "speed", displayName = "Scroll Speed", type = "float", default = 120.0 },
        { name = "isActive", displayName = "Scrolling Enabled", type = "bool", default = true },
        { name = "bird", displayName = "Bird", type = "Sprite" },
        { name = "flapFPS", displayName = "Bird Flap FPS", type = "float", default = 10.0 }
    }
}

-- base.png is 336 x 112. Six tiles cover the current camera view,
-- including one extra tile beyond each edge while wrapping.
local TILE_WIDTH = 336
local TILE_HEIGHT = 112
local TILE_COUNT = 6
local LEFT = -672
local GROUND_Y = 0
local GROUND_Z = 2 -- Toward the camera, in front of the backgrounds at Z = 0.

-- Separate images: swap textures rather than using atlas frame rectangles.
local BIRD_FRAMES = {
    "assets/sprites/yellowbird-downflap.png",
    "assets/sprites/yellowbird-midflap.png",
    "assets/sprites/yellowbird-upflap.png",
    "assets/sprites/yellowbird-midflap.png"
}

function MainMenuControllerScript:init()
    self.speed = self.speed or 120.0
    if self.isActive == nil then self.isActive = true end
    self.offset = 0
    -- Keep the owning Lua wrappers alive for the lifetime of this script.
    self.tiles = {}
    for i = 1, TILE_COUNT do
        local tile = Sprite(self.scene)
        tile.name = "Ground_" .. i
        tile:setTexture("assets/sprites/base.png")
        tile:setSize(TILE_WIDTH, TILE_HEIGHT)
        tile.receiveLights = false
        tile:setPosition(LEFT + (i - 1) * TILE_WIDTH, GROUND_Y, GROUND_Z)
        self.tiles[i] = tile
    end
    self.flapFPS = self.flapFPS or 10.0
    self.birdPhase = 0
    self.birdFrame = 1
    -- Doriax resolves the Inspector slot to a Sprite before init().
    if self.bird then
        self.bird:setTexture(BIRD_FRAMES[1])
    else
        print("MainMenuControllerScript: assign a Sprite to the Bird slot in the Inspector.")
    end
    RegisterEngineEvent(self, "onUpdate")
end

function MainMenuControllerScript:onUpdate()
    -- Keep flapping independently of the ground's Scrolling Enabled toggle.
    if self.bird and self.flapFPS > 0 then
        self.birdPhase = (self.birdPhase + Engine.deltatime * self.flapFPS) % #BIRD_FRAMES
        local frame = math.floor(self.birdPhase) + 1
        if frame ~= self.birdFrame then
            self.bird:setTexture(BIRD_FRAMES[frame])
            self.birdFrame = frame
        end
    end
    if not self.isActive then return end
    -- A shared bounded phase keeps all edges touching and also handles
    -- frame hitches or negative speeds without accumulating position drift.
    self.offset = (self.offset + self.speed * Engine.deltatime) % TILE_WIDTH
    for i, tile in ipairs(self.tiles) do
        tile:setPosition(LEFT + (i - 1) * TILE_WIDTH - self.offset, GROUND_Y, GROUND_Z)
    end
end

return MainMenuControllerScript
