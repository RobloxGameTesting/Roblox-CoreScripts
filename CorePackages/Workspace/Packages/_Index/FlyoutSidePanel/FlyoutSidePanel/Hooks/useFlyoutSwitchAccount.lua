local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local FlyoutAccountSwitcherIXP = require(parent.SharedExperimentDefinition).FlyoutAccountSwitcherIXP
local FlyoutAnalytics = require(FlyoutSidePanel.Analytics.FlyoutAnalytics)
local FFlagFlyoutKeepSwitchAccountBottomButton = require(parent.SharedFlags).FFlagFlyoutKeepSwitchAccountBottomButton

local function useFlyoutSwitchAccount(callback, callback2)
	local ref = React.useRef(nil)

	local callback3 = React.useCallback(function(p: string)
		local current = ref.current
		if current then
			current()
		end
		callback2()
		FlyoutAnalytics.onFlyoutSwitchAccountClicked({
			source = if FFlagFlyoutKeepSwitchAccountBottomButton then p else FlyoutAccountSwitcherIXP.getClickSource(),
		})
		if callback then
			callback()
		end
	end, { callback2, callback })

	local callback4 = React.useCallback(function()
		callback3(FlyoutAccountSwitcherIXP.getClickSource())
	end, { callback3 })

	local callback5 = React.useCallback(function()
		callback3("bottom_button")
	end, { callback3 })

	local ref2 = React.useRef(nil)

	return {
		onProfileActivated = if callback then callback4 else nil,
		onBottomButtonActivated = if callback then callback5 else nil,
		anchorRef = ref2,
		dismissRef = ref,
	}
end

return useFlyoutSwitchAccount