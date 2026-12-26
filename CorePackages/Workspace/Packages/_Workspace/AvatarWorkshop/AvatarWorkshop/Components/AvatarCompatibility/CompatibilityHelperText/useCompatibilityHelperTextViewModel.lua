local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Localization = require(parent.Localization)

local AvatarCompatibilityState = require(AvatarWorkshop.Enums.AvatarCompatibilityState)
local useAvatarCompatibility = require(AvatarWorkshop.Hooks.useAvatarCompatibility)
local useViewCompatibilityDetails = require(AvatarWorkshop.Hooks.useViewCompatibilityDetails)
local CompatibilityHelperTextView = require(script.Parent.CompatibilityHelperTextView)

local useLocalization = Localization.Hooks.useLocalization

local function useCompatibilityHelperTextViewModel(p)
	local avatarCompatibility = useAvatarCompatibility(p)
	local onViewDetails = useViewCompatibilityDetails()
	local localization = useLocalization({
		cannotShowParts = "Feature.AvatarWorkshop.Message.CannotShowAvatarParts",
		mayLookDifferent = "Feature.AvatarWorkshop.Message.AvatarMayLookDifferent",
	})

	local state = avatarCompatibility.state
	local message
	if state == AvatarCompatibilityState.Modified then
		message = localization.cannotShowParts
	elseif state == AvatarCompatibilityState.Unpredictable then
		message = localization.mayLookDifferent
	end

	if message == nil then
		return nil
	end

	return {
		message = message,
		onViewDetails = onViewDetails,
	}
end

return useCompatibilityHelperTextViewModel