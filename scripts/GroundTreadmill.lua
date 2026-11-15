-- Attach to an unparented, bottom-left-pivot ground sprite.
local GroundTreadmill = {
    properties = {
        { name = "camera", displayName = "Game Camera", type = "Camera" }
    }
}

-- Runtime copies need the same solid, bottom-left-aligned box as the source.
local function addGroundBody(tile)
    local body = tile:getBody2D()
    body.type = BodyType.STATIC
    body:removeAllShapes()
    body:createBoxShape(tile.width, tile.height)
    -- Category 2 identifies ground contacts to GameController.
    body:setCategoryBitsFilter(2)
    body:setShapeFriction(0)
    body:setShapeRestitution(0)
    body:load()
    return body
end

function GroundTreadmill:init()
    self.ground = Sprite(self.scene, self.entity)
    local position = self.ground.position
    self.origin = Vector3(position.x, position.y, position.z)
    self.tileWidth = self.ground.width * math.abs(self.ground.scale.x)
    self.tiles = { self.ground }
    self.bodies = { addGroundBody(self.ground) }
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
    -- Keep a spare tile behind the camera as well as ahead of it.
    local first = math.floor((left - self.origin.x) / self.tileWidth) - 1
    local count = math.ceil((right - left) / self.tileWidth) + 3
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
        -- Body2D preserves the cached world Z when writing a pose back.
        -- Establish the render depth before load() resolves that world pose.
        tile:setPosition(self.origin.x, self.origin.y, self.origin.z)
        self.tiles[#self.tiles + 1] = tile
        self.bodies[#self.tiles] = addGroundBody(tile)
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
            self.bodies[i].enabled = true
        else
            reusable[#reusable + 1] = i
            tile.visible = false
            self.bodies[i].enabled = false
            -- Unused tiles after a resize must not retain duplicate slots.
            self.slots[i] = nil
        end
    end
    for slot = first, first + count - 1 do
        if not occupied[slot] then
            local i = table.remove(reusable)
            local tile = self.tiles[i]
            local x = self.origin.x + slot * self.tileWidth
            self.bodies[i].position = Vector2(x, self.origin.y)
            tile:setPosition(x, self.origin.y, self.origin.z)
            tile.visible = true
            self.slots[i] = slot
            self.bodies[i].enabled = true
        end
    end
end

return GroundTreadmill
