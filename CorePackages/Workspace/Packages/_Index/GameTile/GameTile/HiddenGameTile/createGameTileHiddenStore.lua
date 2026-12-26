local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local Signals = require(parent.Signals)

local FFlagLuaAppNotInterestedTileFeedbackButton = require(parent.SharedFlags).FFlagLuaAppNotInterestedTileFeedbackButton

local function createGameTileHiddenStore()
	local signal, fn = Signals.createSignal({})
	local signal2, fn2
	if FFlagLuaAppNotInterestedTileFeedbackButton then
		signal2, fn2 = Signals.createSignal({})
	end

	local function setGameHidden(key: string, flag: boolean)
		local clone = table.clone(signal(false))
		clone[key] = flag
		fn(clone)
	end

	return {
		setGameHidden = setGameHidden,
		getHiddenGames = signal,
		setGameFeedbackOpener = if FFlagLuaAppNotInterestedTileFeedbackButton
			then function(key: string, callback)
				local clone = table.clone(signal2(false))
				if callback then
					clone[key] = callback
				else
					clone[key] = nil
				end
				fn2(clone)
			end
			else nil,

		getFeedbackOpeners = if FFlagLuaAppNotInterestedTileFeedbackButton then signal2 else nil,
	}
end

return createGameTileHiddenStore