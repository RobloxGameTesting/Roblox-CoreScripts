local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players.ChildAdded:wait()
	localPlayer = Players.LocalPlayer
end

local parent = script.Parent.Parent
local ChatSettings = require(parent:WaitForChild("ChatSettings"))
local ChatConstants = require(parent:WaitForChild("ChatConstants"))
local Util = require(script.Parent:WaitForChild("Util"))

local result = utf8.char(57344)

local ChatLocalization

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)

function IsPlayerVerified(userId)
	local player = Players:GetPlayerByUserId(userId)

	if not player then
		return false
	end

	local success, result = pcall(function()
		return player.HasVerifiedBadge
	end)

	return if success then result else false
end

function AppendVerifiedBadge(p)
	return p .. result
end

function CreateMessageLabel(data, originalChannel)
	local fromSpeaker = data.FromSpeaker

	local v
	if ChatSettings.PlayerDisplayNamesEnabled and data.SpeakerDisplayName then
		v = data.SpeakerDisplayName
	else
		v = fromSpeaker
	end

	local speakerUserId = data.SpeakerUserId
	if IsPlayerVerified(speakerUserId) then
		v = AppendVerifiedBadge(v)
	end

	local _message = data.Message

	local extraData = data.ExtraData or {}
	local font = extraData.Font or ChatSettings.DefaultFont
	local textSize = extraData.TextSize or ChatSettings.ChatWindowTextSize
	local nameColor = extraData.NameColor or ChatSettings.DefaultNameColor
	local chatColor = extraData.ChatColor or ChatSettings.DefaultMessageColor
	local channelColor = extraData.ChannelColor or chatColor

	local text = string.format("[%s]:", v)
	local _stringTextBounds = Util:GetStringTextBounds(text, font, textSize)
	local v2 = Util:GetNumberOfSpaces(text, font, textSize) + 1

	local baseMessage, guiObject = Util:CreateBaseMessage("", font, textSize, chatColor)
	local nameButtonToBaseMessage = Util:AddNameButtonToBaseMessage(guiObject, nameColor, text, fromSpeaker)
	local channelButtonToBaseMessage

	if originalChannel ~= data.OriginalChannel then
		local originalChannel2 = data.OriginalChannel
		if data.FromSpeaker ~= localPlayer.Name then
			originalChannel2 = string.format("From %s", data.FromSpeaker)
		end

		if ChatLocalization.tryLocalize then
			originalChannel2 = ChatLocalization:tryLocalize(originalChannel2)
		end

		local text2 = string.format("{%s}", originalChannel2)
		channelButtonToBaseMessage = Util:AddChannelButtonToBaseMessage(
			guiObject,
			channelColor,
			text2,
			data.OriginalChannel
		)
		nameButtonToBaseMessage.Position = UDim2.new(
			0,
			channelButtonToBaseMessage.Size.X.Offset + Util:GetStringTextBounds(" ", font, textSize).X,
			0,
			0
		)
		v2 = v2 + Util:GetNumberOfSpaces(text2, font, textSize) + 1
	end

	local function UpdateTextFunction(data2)
		if data.IsFiltered then
			guiObject.Text = Util:CreateLeadingSpaces(v2) .. Util:SanitizeForRichText(data2.Message)
		else
			local messageLengthUtf8 = data2.MessageLengthUtf8 or data2.MessageLength
			guiObject.Text = Util:CreateLeadingSpaces(v2) .. string.rep("_", messageLengthUtf8)
		end
	end

	UpdateTextFunction(data)

	local function GetHeightFunction(p)
		return Util:GetMessageHeight(guiObject, baseMessage, p)
	end

	local dict = {}
	dict[nameButtonToBaseMessage] = {
		TextTransparency = { FadedIn = 0, FadedOut = 1 },
		TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
	}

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

	local fadeFunctions, v3, v4 = Util:CreateFadeFunctions(dict)

	return {
		[Util.KEY_BASE_FRAME] = baseMessage,
		[Util.KEY_BASE_MESSAGE] = guiObject,
		[Util.KEY_UPDATE_TEXT_FUNC] = UpdateTextFunction,
		[Util.KEY_GET_HEIGHT] = GetHeightFunction,
		[Util.KEY_FADE_IN] = fadeFunctions,
		[Util.KEY_FADE_OUT] = v3,
		[Util.KEY_UPDATE_ANIMATION] = v4,
	}
end

return {
	[Util.KEY_MESSAGE_TYPE] = ChatConstants.MessageTypeWhisper,
	[Util.KEY_CREATOR_FUNCTION] = CreateMessageLabel,
}