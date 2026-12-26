local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local Signals = require(parent.Signals)

local fn

local function getInGameFriendsByGame(p)
	if fn == nil then
		fn = Signals.createSignal({})
	end
	return fn(p)
end

local function setInGameFriendsByGameSignal(inGameFriendsByGameSignal)
	fn = inGameFriendsByGameSignal
end

return {
	getInGameFriendsByGame = getInGameFriendsByGame,
	setInGameFriendsByGameSignal = setInGameFriendsByGameSignal,
}