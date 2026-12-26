local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Foundation = require(parent.Foundation)
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local AnalyticsConstants = require(GameJoinCard.Analytics.AnalyticsConstants)
local GameJoinCardButtonAction = AnalyticsConstants.GameJoinCardButtonAction
local useGameJoinCardAnalytics = require(GameJoinCard.Analytics.useGameJoinCardAnalytics)
local Types = require(script.Parent.Types)
local getTelemetryFields = require(script.Parent.getTelemetryFields)
local logGamePlayIntent = require(script.Parent.logGamePlayIntent)

return {
	[userCtaAction.JoinExperience] = function(data)
		local experience = data.experience
		return {
			id = userCtaAction.JoinExperience,
			variant = ButtonVariant.Emphasis,
			inputSize = InputSize.Medium,
			width = UDim.new(1, 0),
			isLoading = experience.isLoading,
			isDisabled = if experience.isInExperience ~= nil then not experience.isInExperience else nil,
			text = data.localized[userCtaAction.JoinExperience],
			onActivated = function()
				if data.userId ~= "" then
					useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
						GameJoinCardButtonAction.JoinGame,
						getTelemetryFields(data)
					)
				end
				logGamePlayIntent(data)
				experience.joinExperience()
			end,
		}
	end,
}