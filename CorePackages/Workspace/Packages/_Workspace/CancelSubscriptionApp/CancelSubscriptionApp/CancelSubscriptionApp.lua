local GuiService = game:GetService("GuiService")

local cancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = cancelSubscriptionApp.Parent
local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local CancelUserSubscriptionRequestContainer = require(cancelSubscriptionApp.Features.CancelSubscriptionRequest.CancelUserSubscriptionRequestContainer)

local CancelUserSubscriptionErrorContainer = require(cancelSubscriptionApp.Features.CancelSubscriptionError.CancelUserSubscriptionErrorContainer)

local CancelUserSubscriptionSuccessContainer = require(cancelSubscriptionApp.Features.CancelSubscriptionSuccess.CancelUserSubscriptionSuccessContainer)
local ScreenSizeContext = require(parent.EconomyCommonCoreScriptHooks).ScreenSizeContext
local useCancelSubscriptionRequestedListenerEffect = require(cancelSubscriptionApp.Hooks.useCancelSubscriptionRequestedListenerEffect)
local selectPromptState = require(cancelSubscriptionApp.Store.Selectors.selectPromptState)
local CancelUserSubscriptionAsyncPromptStateEnum = require(cancelSubscriptionApp.Enums.CancelUserSubscriptionAsyncPromptStateEnum)
local FocusNavigationModalSurface = require(parent.EconomyCommonCoreScriptHooks).FocusNavigationModalSurface

local function CancelSubscriptionApp()
	local state, setState = React.useState(Vector2.new(0, 0))
	local result = useSelector(selectPromptState)

	useCancelSubscriptionRequestedListenerEffect(result)

	React.useEffect(function()
		if result == CancelUserSubscriptionAsyncPromptStateEnum.None then
			GuiService.SelectedCoreObject = nil
		end
	end, { result })
	if result == CancelUserSubscriptionAsyncPromptStateEnum.None then
		return nil
	end
	return (React.createElement(
		ScreenSizeContext.Provider,
		{ value = state },
		React.createElement("ScreenGui", {
			[React.Change.AbsoluteSize] = function(guiObject)
				setState(guiObject.AbsoluteSize)
			end,
			ScreenInsets = Enum.ScreenInsets.None,
		}, {
			FocusNavigationEffects = React.createElement(
				FocusNavigationModalSurface,
				{ selectionGroupName = "CancelSubscriptionApp" },
				{
					Error = if result == CancelUserSubscriptionAsyncPromptStateEnum.Error
						then React.createElement(CancelUserSubscriptionErrorContainer)
						else nil,

					Success = if result == CancelUserSubscriptionAsyncPromptStateEnum.Success
						then React.createElement(CancelUserSubscriptionSuccessContainer)
						else nil,

					Request = if result == CancelUserSubscriptionAsyncPromptStateEnum.Request
						then React.createElement(CancelUserSubscriptionRequestContainer)
						else nil,
				}
			),
		})
	))
end

return CancelSubscriptionApp