local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SharedFlags = require(parent.SharedFlags)
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction

local Text = Foundation.Text
local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local InputSize = Foundation.Enums.InputSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens
local AppPage = RobloxAppEnums.AppPage
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane
local FFlagSocialCarouselBuildPresence = SharedFlags.FFlagSocialCarouselBuildPresence
local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow

local AnalyticsConstants = require(GameJoinCard.Analytics.AnalyticsConstants)
local GameJoinCardButtonAction = AnalyticsConstants.GameJoinCardButtonAction
local viewProfileSourceValues = AnalyticsConstants.viewProfileSourceValues
local useGameJoinCardAnalytics = require(GameJoinCard.Analytics.useGameJoinCardAnalytics)
local Types = require(script.Parent.Types)
local getTelemetryFields = require(script.Parent.getTelemetryFields)
local ViewProfileLink2 = require(script.Parent.ViewProfileLink)

local function ViewProfileLink(props)
	local tokens = useTokens()
	local state, setState = React.useState(false)
	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover)
	end, {})

	return React.createElement(View, {
		Name = "ViewProfileButton",
		Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
		tag = "row align-x-center align-y-center",
		onActivated = props.onActivated,
		onStateChanged = onStateChanged,
		stateLayer = { affordance = StateLayerAffordance.None },
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Label = React.createElement(Text, {
			Text = if state then `<u>{props.text}</u>` else props.text,
			RichText = true,
			tag = "auto-xy text-title-medium text-align-x-center content-emphasis",
		}),
	})
end

return {
	[userCtaAction.ViewProfile] = function(data)
		return {
			id = userCtaAction.ViewProfile,
			inputSize = InputSize.Medium,
			width = UDim.new(1, 0),
			text = data.localized[userCtaAction.ViewProfile],
			render = function(p, layoutOrder)
				return React.createElement(
					if FFlagSocialCarouselBuildPresence then ViewProfileLink2 else ViewProfileLink,
					{
						text = p.text,
						onActivated = function()
							p.onActivated(viewProfileSourceValues.ViewProfileButton)
						end,
						LayoutOrder = layoutOrder,
						testId = FFlagLuaAppAddTestIdsForArrow and "--game-join-card-action-ViewProfile" or nil,
					}
				)
			end,
			onActivated = function(p)
				local v = p or viewProfileSourceValues.ViewProfileButton
				if data.userId ~= "" then
					local telemetryFields = getTelemetryFields(data)
					if v == viewProfileSourceValues.UserTile then
						useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
							GameJoinCardButtonAction.OpenProfileFromUserTile,
							telemetryFields
						)
					elseif v == viewProfileSourceValues.ViewProfileButton then
						useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
							GameJoinCardButtonAction.OpenProfileFromViewProfile,
							telemetryFields
						)
					end
				end
				local fn = if FFlagEnableSplitPane then data.navigation.push else data.navigation.navigate
				fn(AppPage.ProfilePlatform, { detail = data.userId })
			end,
		}
	end,
}