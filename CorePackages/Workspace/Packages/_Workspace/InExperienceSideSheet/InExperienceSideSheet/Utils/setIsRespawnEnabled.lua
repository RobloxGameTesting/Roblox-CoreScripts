local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local Enums = require(InExperienceSideSheet.Common.Enums)

local GetActionBindingsStore = require(InExperienceSideSheet.Stores.GetActionBindingsStore)

local function setIsRespawnEnabled(isEnabled: boolean)
	local actionBindingsStore = GetActionBindingsStore()
	local sessionActionBinding = actionBindingsStore.sessionActionBindings[Enums.ActionBinding.Respawn]
	if sessionActionBinding then
		sessionActionBinding.setIsEnabled(isEnabled)
	end
end

return setIsRespawnEnabled