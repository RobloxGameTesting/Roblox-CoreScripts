local parent = script.Parent.Parent
local ChatSettings = require(parent:WaitForChild("ChatSettings"))
local ChatConstants = require(parent:WaitForChild("ChatConstants"))
local Util = require(script.Parent:WaitForChild("Util"))
local ChatLocalization

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)

function CreateSystemMessageLabel(data, originalChannel)
	local message = data.Message
	if ChatLocalization and ChatLocalization.LocalizeFormattedMessage then
		message = ChatLocalization:LocalizeFormattedMessage(message)
	end
	local extraData = data.ExtraData or {}
	local font = extraData.Font or ChatSettings.DefaultFont
	local textSize = extraData.TextSize or ChatSettings.ChatWindowTextSize
	local chatColor = extraData.ChatColor or ChatSettings.DefaultMessageColor
	local channelColor = extraData.ChannelColor or chatColor

	local baseMessage, v = Util:CreateBaseMessage(message, font, textSize, chatColor)
	v.AutoLocalize = true
	local channelButtonToBaseMessage

	if originalChannel ~= data.OriginalChannel then
		local text
		if ChatLocalization and data.OriginalChannel == "System" then
			text = string.format("{%s}", (ChatLocalization:Get("InGame.Chat.Label.SystemMessagePrefix", "System")))
		elseif ChatLocalization and data.OriginalChannel == "Team" then
			text = string.format("{%s}", (ChatLocalization:Get("InGame.Chat.Label.TeamMessagePrefix", "System")))
		else
			text = string.format("{%s}", data.OriginalChannel)
		end

		channelButtonToBaseMessage = Util:AddChannelButtonToBaseMessage(v, channelColor, text, data.OriginalChannel)
		local v2 = Util:GetNumberOfSpaces(text, font, textSize) + 1
		v.Text = Util:CreateLeadingSpaces(v2) .. Util:SanitizeForRichText(message)
	end

	local function GetHeightFunction(p)
		return Util:GetMessageHeight(v, baseMessage, p)
	end

	local dict = {}
	dict[v] = {
		TextTransparency = { FadedIn = 0, FadedOut = 1 },
		TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
	}

	if channelButtonToBaseMessage then
		dict[channelButtonToBaseMessage] = {
			TextTransparency = { FadedIn = 0, FadedOut = 1 },
			TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
		}
	end

	local fadeFunctions, v2, v3 = Util:CreateFadeFunctions(dict)

	return {
		[Util.KEY_BASE_FRAME] = baseMessage,
		[Util.KEY_BASE_MESSAGE] = v,
		[Util.KEY_UPDATE_TEXT_FUNC] = nil,
		[Util.KEY_GET_HEIGHT] = GetHeightFunction,
		[Util.KEY_FADE_IN] = fadeFunctions,
		[Util.KEY_FADE_OUT] = v2,
		[Util.KEY_UPDATE_ANIMATION] = v3,
	}
end

return {
	[Util.KEY_MESSAGE_TYPE] = ChatConstants.MessageTypeSystem,
	[Util.KEY_CREATOR_FUNCTION] = CreateSystemMessageLabel,
}