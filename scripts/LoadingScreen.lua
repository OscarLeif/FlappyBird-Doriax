-- Lua version of the loading overlay pattern in lostslime3d.
local LoadingScreen = {
    properties = {
        { name = "backdrop", displayName = "Backdrop", type = "Image" },
        { name = "fadeOut", displayName = "Reveal Duration", type = "float", default = 0.3 }
    }
}

function LoadingScreen:init()
    self.active = false
    self.holding = false
    self.timer = 0
    self.fadeTimer = 0
    self.fadeOut = self.fadeOut or 0.3
    if not self.backdrop then
        print("LoadingScreen: assign Backdrop in the Inspector.")
        return
    end
    -- Author the Image color with alpha = 1 (solid) in the Inspector.
    -- The script animates only alpha; RGB remains the chosen backdrop color.
    -- Keep it solid when previewing LoadingScene by itself.
    self.backdrop.alpha = SceneManager.loading and 0 or 1
    RegisterEngineEvent(self, "onUpdate")
    RegisterEngineEvent(self, "onSceneLoaded")
end

function LoadingScreen:onSceneLoaded()
    if self.holding or not Engine.isSceneRunning(self.scene) then return end
    -- Keep the overlay alive until the reveal animation has finished.
    self.holding = SceneManager.holdLoading()
    self.fadeTimer = 0
    self.backdrop.alpha = 1
end

function LoadingScreen:onUpdate()
    if not SceneManager.loading then
        self.active = false
        self.holding = false
        self.backdrop.alpha = 1
        return
    end

    if not self.active then
        self.active = true
        self.timer = 0
    end

    if self.holding then
        -- Loading can produce a long frame; don't skip the reveal on that frame.
        self.fadeTimer = self.fadeTimer + math.min(Engine.deltatime, 1 / 30)
        local alpha = 0
        if self.fadeOut > 0 then
            alpha = math.max(0, 1 - self.fadeTimer / self.fadeOut)
        end
        self.backdrop.alpha = alpha
        if alpha <= 0 then
            self.holding = false
            SceneManager.releaseLoading()
        end
    else
        self.timer = self.timer + Engine.deltatime
        -- Match the engine's cover delay before it replaces the old scene.
        local delay = SceneManager.loadingDelay
        self.backdrop.alpha = delay > 0 and math.min(1, self.timer / delay) or 1
    end
end

return LoadingScreen
