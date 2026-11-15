-- Shared by the gameplay scene and its UI child scene.
local GameState = { score = 0, gameOver = false }

function GameState.reset()
    GameState.score = 0
    GameState.gameOver = false
end

function GameState.addScore(points)
    if GameState.gameOver then return end
    GameState.score = GameState.score + math.max(0, math.floor(points or 1))
end

return GameState
