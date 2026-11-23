local MenuUI = {
    properties = {
        { name = "playButton", displayName = "Play Button", type = "Button" },
        { name = "rankButton", displayName = "Rank Button", type = "Button" },
        { name = "messageText", displayName = "Message Text", type = "Text" }
    }
}

function MenuUI:init()
    if self.messageText then
        -- Text contents are updated through the Lua 'text' property.
        self.messageText.text = "2026"
    else
        print("MenuUI: assign Message Text in the Inspector.")
    end

    if self.playButton then
        RegisterEvent(self, self.playButton:getButtonComponent().onRelease, "onPlay")
        self.playButton:setFocus()
    else
        print("MenuUI: assign Play Button in the Inspector.")
    end

    if self.rankButton then
        RegisterEvent(self, self.rankButton:getButtonComponent().onRelease, "onRank")
    else
        print("MenuUI: assign Rank Button in the Inspector.")
    end
end

function MenuUI:onPlay()
    if SceneManager.loading then return end
    -- The registered scene name is 'Game' (Game.scene).
    if not SceneManager.loadScene("Game") then
        print("MenuUI: could not load Game; check the project scene list.")
    end
end

function MenuUI:onRank()
    print("Rank button clicked")
end

return MenuUI
