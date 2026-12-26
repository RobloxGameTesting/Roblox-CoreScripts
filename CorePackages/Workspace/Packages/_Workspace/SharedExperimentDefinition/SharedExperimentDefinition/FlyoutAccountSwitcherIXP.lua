local parent = script.Parent
local parent2 = parent.Parent

local FFlagFlyoutKeepSwitchAccountBottomButton = require(parent2.SharedFlags).FFlagFlyoutKeepSwitchAccountBottomButton

local defineFastFlag = game:DefineFastFlag("EnableFlyoutUsernameAccountSwitcher", false)
local defineFastFlag2 = game:DefineFastFlag("FlyoutEnableSwitchAccountTooltip", false)
local defineFastInt = game:DefineFastInt("FlyoutUsernameAccountSwitcherVariant", 0)

local function isUsernameAccountSwitcherEnabled() -- 4 equivalent calls inferred from this helper
	return defineFastFlag
end

local function isSwitchAccountTooltipEnabled()
	return isUsernameAccountSwitcherEnabled() and defineFastFlag2 -- inferred equivalent call
end

local function isProfileHandleEnabled() -- 2 equivalent calls inferred from this helper
	return isUsernameAccountSwitcherEnabled() and defineFastInt == 1 -- inferred equivalent call
end

local function isProfileIconButtonEnabled() -- 2 equivalent calls inferred from this helper
	return isUsernameAccountSwitcherEnabled() and defineFastInt == 2 -- inferred equivalent call
end

local function isBottomButtonEnabled(): boolean
	if isUsernameAccountSwitcherEnabled() and FFlagFlyoutKeepSwitchAccountBottomButton then -- inferred equivalent call
		return true
	end
	return not isProfileHandleEnabled() and not isProfileIconButtonEnabled() -- inferred equivalent call
end

local function getClickSource(): string
	if isProfileHandleEnabled() then -- inferred equivalent call
		return "handle"
	elseif isProfileIconButtonEnabled() then -- inferred equivalent call
		return "icon_button"
	end
	return "bottom_button"
end

return {
	isUsernameAccountSwitcherEnabled = isUsernameAccountSwitcherEnabled,
	isSwitchAccountTooltipEnabled = isSwitchAccountTooltipEnabled,
	isProfileHandleEnabled = isProfileHandleEnabled,
	isProfileIconButtonEnabled = isProfileIconButtonEnabled,
	isBottomButtonEnabled = isBottomButtonEnabled,
	getClickSource = getClickSource,
}