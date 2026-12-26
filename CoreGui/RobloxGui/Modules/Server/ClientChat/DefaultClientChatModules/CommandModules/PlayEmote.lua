local Chat = game:GetService("Chat")
local Players = game:GetService("Players")

local parent = script.Parent
local Util = require(parent:WaitForChild("Util"))

local ChatLocalization
pcall(function() ChatLocalization = require(Chat.ClientChatModules.ChatLocalization) end)
if ChatLocalization == nil then ChatLocalization = { Get = function(self, _, p) return p end } end

local LocalPlayer = Players.LocalPlayer

local nameSet = {
	wave = true,
	point = true,
	dance = true,
	dance2 = true,
	dance3 = true,
	laugh = true,
	cheer = true,
}

local _ = {
	NotSupported = "InGame.Chat.Response.EmotesNotSupported",
	R15Only = "InGame.Chat.Response.EmotesWrongAvatarType",
	SwitchToR15 = "InGame.Chat.ErrorMessageSwitchToR15",
	NoMatchingEmote = "InGame.Chat.Response.EmoteNotAvailable",
	TemporarilyUnavailable = "InGame.Chat.Response.EmotesTemporarilyUnavailable",
	AnimationPlaying = "InGame.Chat.ErrorMessageAnimationPlaying",
}

local dict = {
	["InGame.Chat.Response.EmotesNotSupported"] = "You can't use Emotes here.",
	["InGame.Chat.Response.EmotesWrongAvatarType"] = "Only R15 avatars can use Emotes.",
	["InGame.Chat.ErrorMessageSwitchToR15"] = "Switch to your R15 avatar to play Emote.",
	["InGame.Chat.Response.EmoteNotAvailable"] = "You can't use that Emote.",
	["InGame.Chat.Response.EmotesTemporarilyUnavailable"] = "You can't use Emotes right now.",
	["InGame.Chat.ErrorMessageAnimationPlaying"] = "You cannot play Emotes during this action.",
}

local color = Color3.fromRGB(245, 50, 50)

local function getEmoteName(text): string? -- 1 equivalent call inferred from this helper
	if string.sub(text, 1, 3) == "/e " then
		return string.sub(text, 4)
	elseif string.sub(text, 1, 7) == "/emote " then
		return string.sub(text, 8)
	end

	return nil
end

local function sendErrorMessage(currentChannel, key) -- 9 equivalent calls inferred from this helper
	local result = ChatLocalization:Get(key, dict[key])
	local v = { ChatColor = color }

	Util:SendSystemMessageToSelf(result, currentChannel, v)
end

local function ProcessMessage(text, object, _): boolean
	local name = getEmoteName(text) -- inferred equivalent call
	if not name then
		return false
	end

	if nameSet[name] then
		return true
	end

	local currentChannel = object:GetCurrentChannel()
	if not currentChannel then
		return true
	end

	local character = LocalPlayer.Character
	if not character then
		sendErrorMessage(currentChannel, "InGame.Chat.Response.EmotesTemporarilyUnavailable") -- inferred equivalent call
		return true
	end

	local animate = character:FindFirstChild("Animate")
	if not animate then
		sendErrorMessage(currentChannel, "InGame.Chat.Response.EmotesNotSupported") -- inferred equivalent call
		return true
	end

	local playEmote = animate:FindFirstChild("PlayEmote")
	if not playEmote then
		sendErrorMessage(currentChannel, "InGame.Chat.Response.EmotesNotSupported") -- inferred equivalent call
		return true
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		sendErrorMessage(currentChannel, "InGame.Chat.Response.EmotesTemporarilyUnavailable") -- inferred equivalent call
		return true
	end

	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		sendErrorMessage(currentChannel, "InGame.Chat.Response.EmotesWrongAvatarType") -- inferred equivalent call
		return true
	end

	local humanoidDescription = humanoid:FindFirstChildOfClass("HumanoidDescription")
	if not humanoidDescription then
		sendErrorMessage(currentChannel, "InGame.Chat.Response.EmotesTemporarilyUnavailable") -- inferred equivalent call
		return true
	end

	local textsByLowerText = {}

	local emotes = humanoidDescription:GetEmotes()
	for text2, _ in pairs(emotes) do
		textsByLowerText[string.lower(text2)] = text2
	end

	local slot = tonumber(name)
	if slot then
		local equippedEmotes = humanoidDescription:GetEquippedEmotes()
		for _, equippedEmote in pairs(equippedEmotes) do
			if equippedEmote.Slot == slot then
				name = equippedEmote.Name
			end
		end
	end

	local text2 = textsByLowerText[string.lower(name)]

	if not text2 then
		sendErrorMessage(currentChannel, "InGame.Chat.Response.EmoteNotAvailable") -- inferred equivalent call
		return true
	end

	spawn(function()
		local success, result = pcall(function() return humanoid:PlayEmote(text2) end)

		if not success then
			sendErrorMessage(currentChannel, "InGame.Chat.Response.EmotesNotSupported") -- inferred equivalent call
		elseif not result then
			sendErrorMessage(currentChannel, "InGame.Chat.Response.EmotesTemporarilyUnavailable") -- inferred equivalent call
		end
	end)

	return true
end

return {
	[Util.KEY_COMMAND_PROCESSOR_TYPE] = Util.COMPLETED_MESSAGE_PROCESSOR,
	[Util.KEY_PROCESSOR_FUNCTION] = ProcessMessage,
}