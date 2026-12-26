local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Foundation = require(parent.Foundation)
local SocialCommon = require(parent.SocialCommon)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local ChatEntryPointNames = SocialCommon.Enums.ChatEntryPointNames
local EnteredChatFromEntryPoint = SocialCommon.Actions.EnteredChatFromEntryPoint
local NotificationType = RobloxAppEnums.NotificationType

local FFlagGameJoinCardChatEntryPoint = require(GameJoinCard.Flags.FFlagGameJoinCardChatEntryPoint)
local FFlagMobileGameJoinCardServerChatWithName = require(GameJoinCard.Flags.FFlagMobileGameJoinCardServerChatWithName)
local AnalyticsConstants = require(GameJoinCard.Analytics.AnalyticsConstants)
local GameJoinCardButtonAction = AnalyticsConstants.GameJoinCardButtonAction
local useGameJoinCardAnalytics = require(GameJoinCard.Analytics.useGameJoinCardAnalytics)
local Types = require(script.Parent.Types)
local getTelemetryFields = require(script.Parent.getTelemetryFields)

return {
	[userCtaAction.Chat] = function(data)
		return {
			id = userCtaAction.Chat,
			variant = ButtonVariant.Standard,
			inputSize = InputSize.Medium,
			width = UDim.new(1, 0),
			text = if FFlagMobileGameJoinCardServerChatWithName
				then data.localized.chatWithName or data.localized[userCtaAction.Chat]
				else data.localized[userCtaAction.Chat],
			onActivated = function()
				if data.userId == "" then
					return
				end
				useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
					GameJoinCardButtonAction.Chat,
					getTelemetryFields(data)
				)
				if FFlagGameJoinCardChatEntryPoint then
					data.dispatch(EnteredChatFromEntryPoint(ChatEntryPointNames.GameJoinCard))
				end
				data.guiService:BroadcastNotification(data.userId, NotificationType.LAUNCH_CONVERSATION)
			end,
		}
	end,
}