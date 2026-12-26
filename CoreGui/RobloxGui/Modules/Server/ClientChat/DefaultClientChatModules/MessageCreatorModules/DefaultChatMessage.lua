local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserIsChatTranslationEnabled2")
end)
local v = success and result

local Players = game:GetService("Players")

local parent = script.Parent.Parent
local ChatSettings = require(parent:WaitForChild("ChatSettings"))
local ChatConstants = require(parent:WaitForChild("ChatConstants"))
local Util = require(script.Parent:WaitForChild("Util"))

local result2 = utf8.char(57344)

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
	return p .. result2
end

function CreateMessageLabel(state, originalChannel, callback)
	local fromSpeaker = state.FromSpeaker

	local v2
	if ChatSettings.PlayerDisplayNamesEnabled and state.SpeakerDisplayName then
		v2 = state.SpeakerDisplayName
	else
		v2 = fromSpeaker
	end

	local speakerUserId = state.SpeakerUserId
	if IsPlayerVerified(speakerUserId) then
		v2 = AppendVerifiedBadge(v2)
	end

	local _message = state.Message

	local extraData = state.ExtraData or {}
	local font = extraData.Font or ChatSettings.DefaultFont
	local textSize = extraData.TextSize or ChatSettings.ChatWindowTextSize
	local nameColor = extraData.NameColor or ChatSettings.DefaultNameColor
	local chatColor = extraData.ChatColor or ChatSettings.DefaultMessageColor
	local channelColor = extraData.ChannelColor or chatColor
	local tags = extraData.Tags or {}

	local text = string.format("[%s]:", v2)
	local _stringTextBounds = Util:GetStringTextBounds(text, font, textSize)
	local v3 = Util:GetNumberOfSpaces(text, font, textSize) + 1

	local baseMessage, guiObject = Util:CreateBaseMessage("", font, textSize, chatColor)
	local nameButtonToBaseMessage = Util:AddNameButtonToBaseMessage(guiObject, nameColor, text, fromSpeaker)
	local channelButtonToBaseMessage

	local udim = UDim2.new(0, 0, 0, 0)

	if originalChannel ~= state.OriginalChannel then
		local text2 = string.format("{%s}", state.OriginalChannel)
		channelButtonToBaseMessage = Util:AddChannelButtonToBaseMessage(
			guiObject,
			channelColor,
			text2,
			state.OriginalChannel
		)
		udim = UDim2.new(
			0,
			channelButtonToBaseMessage.Size.X.Offset + Util:GetStringTextBounds(" ", font, textSize).X,
			0,
			0
		)
		v3 = v3 + Util:GetNumberOfSpaces(text2, font, textSize) + 1
	end

	local tagLabelToBaseMessages = {}
	for _, tag in pairs(tags) do
		local tagColor = tag.TagColor or Color3.fromRGB(255, 0, 255)
		local tagText = tag.TagText or "???"
		local text2 = string.format("[%s] ", tagText)
		local tagLabelToBaseMessage = Util:AddTagLabelToBaseMessage(guiObject, tagColor, text2)
		tagLabelToBaseMessage.Position = udim

		v3 += Util:GetNumberOfSpaces(text2, font, textSize)
		udim += UDim2.new(0, tagLabelToBaseMessage.Size.X.Offset, 0, 0)

		table.insert(tagLabelToBaseMessages, tagLabelToBaseMessage)
	end

	nameButtonToBaseMessage.Position = udim

	local flag = false
	local translationButtonToBaseMessage
	if v then
		pcall(function()
			translationButtonToBaseMessage = Util:AddTranslationButtonToBaseMessage(guiObject)
			udim += UDim2.new(0, nameButtonToBaseMessage.Size.X.Offset + 2, 0, 0)
			translationButtonToBaseMessage.Position = udim
		end)
	end

	local function useOriginalText(data)
		flag = false
		if state.IsFiltered then
			guiObject.Text = Util:CreateLeadingSpaces(v3) .. Util:SanitizeForRichText(data.Message)
		else
			local messageLengthUtf8 = data.MessageLengthUtf8 or data.MessageLength
			guiObject.Text = Util:CreateLeadingSpaces(v3) .. string.rep("_", messageLengthUtf8)
		end
	end

	local function useTranslatedText(data) -- 2 equivalent calls inferred from this helper
		if translationButtonToBaseMessage == nil then
			return
		end

		if translationButtonToBaseMessage.Visible == false then
			v3 += 6
		end

		translationButtonToBaseMessage.Visible = true
		flag = true

		if data.TranslatedMessage == "" then
			useOriginalText(data)
			return
		end

		guiObject.Text = Util:CreateLeadingSpaces(v3) .. Util:SanitizeForRichText(data.TranslatedMessage)
	end

	local function UpdateTextFunction_Chat(data) -- 1 equivalent call inferred from this helper
		state.TranslatedMessage = data.TranslatedMessage
		if data.TranslatedMessage then
			useTranslatedText(data) -- inferred equivalent call
		else
			useOriginalText(data)
		end
	end

	local function UpdateTextFunction(data)
		if v then
			UpdateTextFunction_Chat(data) -- inferred equivalent call
		elseif state.IsFiltered then
			guiObject.Text = Util:CreateLeadingSpaces(v3) .. Util:SanitizeForRichText(data.Message)
		else
			local messageLengthUtf8 = data.MessageLengthUtf8 or data.MessageLength
			guiObject.Text = Util:CreateLeadingSpaces(v3) .. string.rep("_", messageLengthUtf8)
		end
	end

	local function toggleTranslation() -- 1 equivalent call inferred from this helper
		if not flag and state.TranslatedMessage then
			useTranslatedText(state) -- inferred equivalent call
		else
			useOriginalText(state)
		end
		if callback then
			callback()
		end
	end

	if v and translationButtonToBaseMessage ~= nil then
		local mouseButton1ClickConnection = translationButtonToBaseMessage.MouseButton1Click:connect(function()
			toggleTranslation() -- inferred equivalent call
		end)

		local changedConnection
		changedConnection = translationButtonToBaseMessage.Changed:connect(function(kind)
			if kind == "Parent" then
				mouseButton1ClickConnection:Disconnect()
				changedConnection:Disconnect()
			end
		end)
	end

	UpdateTextFunction(state)

	local function GetHeightFunction(p)
		return Util:GetMessageHeight(guiObject, baseMessage, p)
	end

	local dict = {}
	dict[nameButtonToBaseMessage] = {
		TextTransparency = { FadedIn = 0, FadedOut = 1 },
		TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
	}

	if v and translationButtonToBaseMessage ~= nil then
		dict[translationButtonToBaseMessage] = {
			ImageTransparency = { FadedIn = 0, FadedOut = 1 },
		}
	end

	dict[guiObject] = {
		TextTransparency = { FadedIn = 0, FadedOut = 1 },
		TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
	}

	for k, tagLabelToBaseMessage in pairs(tagLabelToBaseMessages) do
		local _ = string.format("Tag%d", k)
		dict[tagLabelToBaseMessage] = {
			TextTransparency = { FadedIn = 0, FadedOut = 1 },
			TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
		}
	end

	if channelButtonToBaseMessage then
		dict[channelButtonToBaseMessage] = {
			TextTransparency = { FadedIn = 0, FadedOut = 1 },
			TextStrokeTransparency = { FadedIn = 0.75, FadedOut = 1 },
		}
	end

	local fadeFunctions, v4, v5 = Util:CreateFadeFunctions(dict)

	return {
		[Util.KEY_BASE_FRAME] = baseMessage,
		[Util.KEY_BASE_MESSAGE] = guiObject,
		[Util.KEY_UPDATE_TEXT_FUNC] = UpdateTextFunction,
		[Util.KEY_GET_HEIGHT] = GetHeightFunction,
		[Util.KEY_FADE_IN] = fadeFunctions,
		[Util.KEY_FADE_OUT] = v4,
		[Util.KEY_UPDATE_ANIMATION] = v5,
	}
end

return {
	[Util.KEY_MESSAGE_TYPE] = ChatConstants.MessageTypeDefault,
	[Util.KEY_CREATOR_FUNCTION] = CreateMessageLabel,
}