local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent

local React = require(parent.React)
local ExpChatShared = require(parent.ExpChatShared)
local UIBlox = require(parent.UIBlox)
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local ReportCompleteDialog = require(parent.GenericAbuseReporting.ReportCompleteDialog)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Constants = require(ChatLineReporting.Common.Constants)
local getDisplayNameFromUserId = require(ChatLineReporting.Common.getDisplayNameFromUserId)
local getPlayer = require(ChatLineReporting.Common.getPlayer)
local mutePlayer = require(ChatLineReporting.Common.mutePlayer)
local sendSystemMessage = require(ChatLineReporting.Common.sendSystemMessage)

local function ChatLineReportCompleteModal(props)
	local context = ExpChatShared.context
	local localization = useLocalization(props.localizationKeys)

	local player
	if context.store then
		player = getPlayer(context.store:getState().Players.byUserId, props.selectedMessage.userId)
		if player == nil then
			player = {
				displayName = getDisplayNameFromUserId(props.selectedMessage.userId),
				userId = props.selectedMessage.userId,
				username = "",
			}
		end
	end

	local localization2 = useLocalization({
		completeMute = { "Feature.ReportAbuse.Action.TextMute", name = player and player.displayName or "" },
		systemMuteMessage = {
			"Feature.ReportAbuse.Message.UserTextMutedSystem",
			name = player and player.displayName or "",
		},
	})

	local v = {
		buttonType = ButtonType.PrimarySystem,
		props = {
			onActivated = function()
				props.onDismiss(nil, "")
			end,
			text = localization.completeClose,
		},
	}

	return React.createElement(ReportCompleteDialog, {
		buttonStackInfo = {
			forceFillDirection = Enum.FillDirection.Vertical,
			buttons = if LocalPlayer
				then {
					{
						buttonType = ButtonType.Secondary,
						props = {
							onActivated = function()
								local result = mutePlayer(player, LocalPlayer, props.selectedMessage.isUniverseChat)
								if result and result.key == Constants.SuccessfulMuteKey then
									sendSystemMessage(localization2.systemMuteMessage)
								end
								props.onDismiss(result)
							end,
							text = localization2.completeMute,
						},
					},
					v,
				}
				else { v },
		},
		localizationKeys = props.localizationKeys,
		onDismiss = function()
			props.onDismiss(nil, "")
		end,
	})
end

return ChatLineReportCompleteModal