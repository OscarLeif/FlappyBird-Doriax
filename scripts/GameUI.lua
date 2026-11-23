local GameState = require("scripts.GameState")
local GameUI = {}

function GameUI:init()
    self.hud = Object(self.scene, self.scene:findEntity("HUD_VIEW"))
    self.gameOverView = Object(self.scene, self.scene:findEntity("GAMEOVER_VIEW"))
    self.hud.visible = true
    self.gameOverView.visible = false
    self.scoreLabel = Text(self.scene, self.scene:findEntity("score_display"))
    self.restartButton = Button(self.scene, self.scene:findEntity("ok_btn"))
    self.menuButton = Button(self.scene, self.scene:findEntity("menu_btn"))
    self.restarting = false
    self.gameOverFocused = false
    RegisterEvent(self, self.restartButton:getButtonComponent().onRelease, "onRestart")
    RegisterEvent(self, self.menuButton:getButtonComponent().onRelease, "onMenu")
    RegisterEngineEvent(self, "onUpdate")
    self:onUpdate()
end

function GameUI:onUpdate()
    self.hud.visible = not GameState.gameOver
    self.gameOverView.visible = GameState.gameOver
    if GameState.gameOver and not self.gameOverFocused then
        self.restartButton:setFocus()
        self.gameOverFocused = true
    end
    if self.displayedScore ~= GameState.score then
        self.displayedScore = GameState.score
        self.scoreLabel.text = tostring(GameState.score)
    end
end

function GameUI:onRestart()
    if not GameState.gameOver or self.restarting or SceneManager.loading then return end
    self.restarting = true
    if not SceneManager.loadScene("Game") then
        self.restarting = false
        print("GameUI: could not restart Game.")
    end
end

function GameUI:onMenu()
    if not GameState.gameOver or self.restarting or SceneManager.loading then return end
    self.restarting = true
    if not SceneManager.loadScene("main_menu") then
        self.restarting = false
        print("GameUI: could not load main_menu.")
    end
end

return GameUI
