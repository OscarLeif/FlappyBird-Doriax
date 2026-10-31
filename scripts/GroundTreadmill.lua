-- Attach to an unparented, bottom-left-pivot ground sprite.
local GroundTreadmill = {
    properties = {
        { name = "camera", displayName = "Game Camera", type = "Camera" }
    }
}

function GroundTreadmill:init()
    self.ground = Sprite(self.scene, self.entity)
    self.origin = self.ground.position
    self.tileWidth = self.ground.width * math.abs(self.ground.scale.x)
    self.tiles = { self.ground }
    if not self.camera or self.tileWidth <= 0 then
        print("GroundTreadmill: assign Game Camera and use a positive ground width.")
        return
    end
    RegisterEngineEvent(self, "onUpdate")
end

function GroundTreadmill:onUpdate()
    local cameraX = self.camera.position.x
    local left = cameraX + self.camera.leftClip
    local right = cameraX + self.camera.rightClip
    local first = math.floor((left - self.origin.x) / self.tileWidth)
    local count = math.ceil((right - left) / self.tileWidth) + 2
    -- Retain owning wrappers; grow coverage when the window gets wider.
    while #self.tiles < count do
        local tile = Sprite(self.scene)
        tile.name = "ground_1_repeat_" .. #self.tiles
        tile:setTexture("assets/sprites/base.png")
        tile:setSize(self.ground.width, self.ground.height)
        tile.scale = self.ground.scale
        tile.pivotPreset = self.ground.pivotPreset
        tile.flipY = self.ground.flipY
        tile.receiveLights = false
        self.tiles[#self.tiles + 1] = tile
    end
    -- Preserve every tile still in the coverage range. Only recycle tiles
    -- whose grid slot has left it (or assign newly created tiles).
    self.slots = self.slots or { [1] = 0 }
    local occupied, reusable = {}, {}
    for i, tile in ipairs(self.tiles) do
        local slot = self.slots[i]
        if slot and slot >= first and slot < first + count then
            occupied[slot] = true
            tile.visible = true
        else
            reusable[#reusable + 1] = i
            tile.visible = false
        end
    end
    for slot = first, first + count - 1 do
        if not occupied[slot] then
            local i = table.remove(reusable)
            local tile = self.tiles[i]
            tile:setPosition(self.origin.x + slot * self.tileWidth,
                self.origin.y, self.origin.z)
            tile.visible = true
            self.slots[i] = slot
        end
    end
end

return GroundTreadmill
