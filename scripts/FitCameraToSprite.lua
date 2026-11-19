-- Attach to an unparented, front-facing 2D camera.
-- Camera Y controls vertical framing; X follows the bird plus an offset.
local FitCameraToSprite = {
    properties = {
        { name = "referenceSprite", displayName = "Height Reference Sprite", type = "Sprite" },
        { name = "bird", displayName = "Bird", type = "Sprite" },
        { name = "followBird", displayName = "Follow Bird", type = "bool", default = true },
        { name = "centerVertically", displayName = "Center On Background Height", type = "bool", default = false },
        { name = "xOffset", displayName = "X Offset", type = "float", default = 0.0 }
    }
}

function FitCameraToSprite:init()
    self.camera = Camera(self.scene, self.entity)
    self.camera.autoResize = false
    self.camera:disableTarget()
    self.camera:setRotation(0, 0, 0)
    self.camera.scale = Vector3(1, 1, 1)
    self.xOffset = self.xOffset or 0.0
    if self.followBird == nil then self.followBird = true end
    if not self.bird then
        print("FitCameraToSprite: assign Bird in the Inspector.")
    end
    self:updateHorizontalPosition()
    self:fit()
    RegisterEngineEvent(self, "onCanvasChanged")
    RegisterEngineEvent(self, "onUpdate")
end

function FitCameraToSprite:fit()
    if not self.referenceSprite then
        print("FitCameraToSprite: assign Height Reference Sprite in the Inspector.")
        return
    end

    local width = Engine.canvasWidth
    local height = Engine.canvasHeight
    -- A minimized window can report zero dimensions.
    if width <= 0 or height <= 0 then return end

    local spriteScale = self.referenceSprite:getWorldScale()
    local visibleHeight = self.referenceSprite.height * math.abs(spriteScale.y)
    if visibleHeight <= 0 then return end

    local halfHeight = visibleHeight / 2
    if self.centerVertically then
        local position = self.camera.position
        -- Android workaround for a world AABB that is not finite during init:
        -- local spritePosition = self.referenceSprite:getWorldPosition()
        -- self.camera:setPosition(position.x, spritePosition.y + halfHeight, position.z)
        local center = self.referenceSprite:getWorldAABB():getCenter()
        self.camera:setPosition(position.x, center.y, position.z)
    end
    local halfWidth = halfHeight * width / height
    self.camera:setOrtho(-halfWidth, halfWidth, -halfHeight, halfHeight,
        self.camera.nearClip, self.camera.farClip)
end

function FitCameraToSprite:updateHorizontalPosition()
    if not self.followBird then return end
    if not self.bird then return end
    local position = self.camera.position
    local birdPosition = self.bird:getWorldPosition()
    self.camera:setPosition(birdPosition.x + self.xOffset, position.y, position.z)
end

function FitCameraToSprite:onUpdate()
    self:updateHorizontalPosition()
end

function FitCameraToSprite:onCanvasChanged()
    self:fit()
end

return FitCameraToSprite
