local AvatarExperienceModel = script:FindFirstAncestor("AvatarExperienceModel")
local parent = AvatarExperienceModel.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen

local function createLayeredClothingEntryPageStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(avatarScreen.None)

	local function setEntryPage(entryPage: string)
		fn(entryPage)
	end

	local function reset()
		fn(avatarScreen.None)
	end

	return {
		getEntryPage = sessionScopedSignal,
		setEntryPage = setEntryPage,
		reset = reset,
	}
end

return createLayeredClothingEntryPageStore