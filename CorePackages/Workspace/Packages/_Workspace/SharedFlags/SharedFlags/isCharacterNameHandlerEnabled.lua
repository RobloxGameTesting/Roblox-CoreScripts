local SharedFlags = script:FindFirstAncestor("SharedFlags")
local parent = SharedFlags.Parent
local rolloutByApplicationId = require(parent.AppCommonLib).rolloutByApplicationId

game:DefineFastInt("CharacterNameHandlerUserProfileApiRollout", 0)
game:DefineFastFlag("CharacterNameHandlerUserProfileApiEnabledForAll", false)

local function fn()
	return game:GetFastInt("CharacterNameHandlerUserProfileApiRollout")
end

local function fn2() -- 1 equivalent call inferred from this helper
	return game:GetFastFlag("CharacterNameHandlerUserProfileApiEnabledForAll")
end

local rolloutByApplicationId2 = rolloutByApplicationId(fn)

return function()
	return fn2() or rolloutByApplicationId2() -- inferred equivalent call
end