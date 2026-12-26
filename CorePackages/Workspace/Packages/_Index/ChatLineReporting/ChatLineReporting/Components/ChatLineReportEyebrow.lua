local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent

local Constants = require(ChatLineReporting.Common.Constants)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local InputLabel = Foundation.InputLabel
local InputLabelSize = Foundation.Enums.InputLabelSize
local FFlagEnableGlobalChatAbuseReporting = require(parent.SharedFlags).FFlagEnableGlobalChatAbuseReporting

local function getEyebrowText(name: string, props) -- 1 equivalent call inferred from this helper
	if string.match(name, Constants.ChannelTypes.Whisper) then
		return props.localizedText.ChatEyebrowSentPrivately
	end
	return props.localizedText.ChatEyebrowSentInAnotherChat
end

local function ChatLineReportEyebrow(props)
	if
		(not FFlagEnableGlobalChatAbuseReporting or props.message.textChannel)
		and props.message.textChannel.Name ~= Constants.ChannelTypes.General
	then
		return (React.createElement(
			View,
			{ tag = "auto-xy bg-shift-200 padding-left-xsmall padding-right-xsmall radius-small", LayoutOrder = 1 },
			{
				eyebrowLabel = React.createElement(InputLabel, {
					Text = getEyebrowText(props.message.textChannel.Name, props), -- inferred equivalent call
					RichText = true,
					size = InputLabelSize.Small,
				}),
			}
		))
	end
	return nil
end

return ChatLineReportEyebrow