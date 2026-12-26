local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction

local InputSize = Foundation.Enums.InputSize

local AgeCheckUpsellCTA = require(GameJoinCard.Components.AgeCheckUpsellCTA)
local AnalyticsConstants = require(GameJoinCard.Analytics.AnalyticsConstants)
local GameJoinCardButtonAction = AnalyticsConstants.GameJoinCardButtonAction
local useGameJoinCardAnalytics = require(GameJoinCard.Analytics.useGameJoinCardAnalytics)
local Types = require(script.Parent.Types)
local getTelemetryFields = require(script.Parent.getTelemetryFields)

return {
	[userCtaAction.UnlockExperience] = function(p)
		return {
			id = userCtaAction.UnlockExperience,
			inputSize = InputSize.Medium,
			width = UDim.new(1, 0),
			text = p.localized[userCtaAction.UnlockExperience],
			keepOpenOnActivate = true,

			render = function(p, layoutOrder)
				return React.createElement(AgeCheckUpsellCTA, {
					onUnlockPressed = p.onActivated,
					LayoutOrder = layoutOrder,
					focusRef = p.focusRef,
				})
			end,
			onActivated = function()
				useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
					GameJoinCardButtonAction.AgeCheckUnlock,
					getTelemetryFields(p)
				)
				p.joinAgeCheckUpsellFlow()
			end,
		}
	end,
}