local parent = script.Parent.Parent
local ChatSettings = require(parent:WaitForChild("ChatSettings"))
local ChatConstants = require(parent:WaitForChild("ChatConstants"))
local Util = require(script.Parent:WaitForChild("Util"))

function CreateMeCommandMessageLabel(data, originalChannel)
	local _message = data.Message
	local extraData = data.ExtraData or {}
	local font = extraData.Font or Enum.Font.SourceSansItalic
	local textSize = extraData.TextSize or ChatSettings.ChatWindowTextSize
	local white = Color3.new(1, 1, 1)
	local channelColor = extraData.ChannelColor or white
	local v = 0

	local baseMessage, guiObject = Util:CreateBaseMessage("", font, textSize, white)
	local channelButtonToBaseMessage

	if originalChannel ~= data.OriginalChannel then
		local text = string.format("{%s}", data.OriginalChannel)
		channelButtonToBaseMessage = Util:AddChannelButtonToBaseMessage(
			guiObject,
			channelColor,
			text,
			data.OriginalChannel
		)
		v = Util:GetNumberOfSpaces(text, font, textSize) + 1
	end

	local function UpdateTextFunction(data2)
		if data.IsFiltered then
			guiObject.Text = Util:CreateLeadingSpaces(v)
				.. Util:SanitizeForRichText(data2.FromSpeaker .. " " .. string.sub(data2.Message, 5))
		else
			local messageLengthUtf8 = data2.MessageLengthUtf8 or data2.MessageLength
			local count = utf8.len(utf8.nfcnormalize(data2.FromSpeaker)) + messageLengthUtf8 - 4
			guiObject.Text = Util:CreateLeadingSpaces(v) .. string.rep("_", count)
		end
	end

	UpdateTextFunction(data)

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

	local fadeFunctions, v2, v3 = Util:CreateFadeFunctions(dict)

	return {
		[Util.KEY_BASE_FRAME] = baseMessage,
		[Util.KEY_BASE_MESSAGE] = guiObject,
		[Util.KEY_UPDATE_TEXT_FUNC] = UpdateTextFunction,
		[Util.KEY_GET_HEIGHT] = GetHeightFunction,
		[Util.KEY_FADE_IN] = fadeFunctions,
		[Util.KEY_FADE_OUT] = v2,
		[Util.KEY_UPDATE_ANIMATION] = v3,
	}
end

return {
	[Util.KEY_MESSAGE_TYPE] = ChatConstants.MessageTypeMeCommand,
	[Util.KEY_CREATOR_FUNCTION] = CreateMeCommandMessageLabel,
}