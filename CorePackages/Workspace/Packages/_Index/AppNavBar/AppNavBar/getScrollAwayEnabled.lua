local parent = script.Parent
local parent2 = parent.Parent

local UniversalAppPolicy = require(parent2.UniversalAppPolicy)

local SharedFlags = require(parent2.SharedFlags)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagAppIaScrollAwayGuac = SharedFlags.FFlagAppIaScrollAwayGuac
local defineFastFlag = game:DefineFastFlag("EnableFlyoutWithScrollAway2", false)
local FlyoutSidePanelIXP = require(parent2.SharedExperimentDefinition).FlyoutSidePanelIXP

local function getScrollAwayEnabled(): boolean -- 1 equivalent call inferred from this helper
	if not FFlagAppIaScrollAway then
		return false
	end
	if FFlagAppIaScrollAwayGuac and not UniversalAppPolicy.getAppFeaturePolicies().getAppIaScrollAwayEnabled() then
		return false
	end

	if defineFastFlag and FlyoutSidePanelIXP.isScrollAwayEnabled() then
		return true
	end
	return false
end

local scrollAwayEnabled

return function()
	if scrollAwayEnabled == nil then
		scrollAwayEnabled = getScrollAwayEnabled() -- inferred equivalent call
	end
	return scrollAwayEnabled
end