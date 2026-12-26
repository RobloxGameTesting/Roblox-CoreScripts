local parent = script.Parent.Parent
local ChatSettings = require(parent:WaitForChild("ChatSettings"))
local ChatConstants = require(parent:WaitForChild("ChatConstants"))
local Util = require(script.Parent:WaitForChild("Util"))

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)

function CreateWelcomeMessageLabel(data, originalChannel)
	local message = data.Message
	if ChatLocalization and ChatLocalization.LocalizeFormattedMessage then
		message = ChatLocalization:LocalizeFormattedMessage(message)
	end
	local extraData = data.ExtraData or {}
	local font = extraData.Font or ChatSettings.DefaultFont
	local fontSize = extraData.FontSize or ChatSettings.ChatWindowTextSize
	local chatColor = extraData.ChatColor or ChatSettings.DefaultMessageColor
	local channelColor = extraData.ChannelColor or chatColor

	local baseMessage, guiObject = Util:CreateBaseMessage(message, font, fontSize, chatColor)
	local channelButtonToBaseMessage

	if originalChannel ~= data.OriginalChannel then
		local originalChannel2 = data.OriginalChannel
		if ChatLocalization.tryLocalize then
			originalChannel2 = ChatLocalization:tryLocalize(data.OriginalChannel)
		end
		local text = string.format("{%s}", originalChannel2)
		channelButtonToBaseMessage = Util:AddChannelButtonToBaseMessage(
			guiObject,
			channelColor,
			text,
			data.OriginalChannel
		)
		local v = Util:GetNumberOfSpaces(text, font, fontSize) + 1
		guiObject.Text = Util:CreateLeadingSpaces(v) .. Util:SanitizeForRichText(message)
	end

	local function GetHeightFunction(p)
		return Util:GetMessageHeight(guiObject, baseMessage, p)
	end

	local dict = {}
	dict[guiObject] = {
		TextTransparency = { FadedIn = 0, FadedOut = 1 },
		TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
	}

	if channelButtonToBaseMessage then
		dict[channelButtonToBaseMessage] = {
			TextTransparency = { FadedIn = 0, FadedOut = 1 },
			TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
		}
	end

	local fadeFunctions, v, v2 = Util:CreateFadeFunctions(dict)

	return {
		[Util.KEY_BASE_FRAME] = baseMessage,
		[Util.KEY_BASE_MESSAGE] = guiObject,
		[Util.KEY_UPDATE_TEXT_FUNC] = nil,
		[Util.KEY_GET_HEIGHT] = GetHeightFunction,
		[Util.KEY_FADE_IN] = fadeFunctions,
		[Util.KEY_FADE_OUT] = v,
		[Util.KEY_UPDATE_ANIMATION] = v2,
	}
end

return {
	[Util.KEY_MESSAGE_TYPE] = ChatConstants.MessageTypeWelcome,
	[Util.KEY_CREATOR_FUNCTION] = CreateWelcomeMessageLabel,
}