local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatConstants = require(ClientChatModules:WaitForChild("ChatConstants"))

local v = false
local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserAddChatThrottlingToAllChannels")
end)
if success then
	v = result
end

local flag = true
if v then
	flag = false
end

local dict = {}
local dict2 = {}

local ChatLocalization

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)
if ChatLocalization == nil then ChatLocalization = {} end

if not ChatLocalization.FormatMessageToSend or not ChatLocalization.LocalizeFormattedMessage then
	function ChatLocalization:FormatMessageToSend(_, text)
		return text
	end
end

local function EnterTimeIntoLog(list) -- 1 equivalent call inferred from this helper
	table.insert(list, tick() + 15)
end

local function Run(object)
	local function FloodDetectionProcessCommandsFunction(key, _, key2): boolean
		if dict2[key] then return false end

		local speaker = object:GetSpeaker(key)
		if not speaker then return false end
		if not speaker:GetPlayer() then return false end

		if not dict[key] then
			dict[key] = {}
		end

		local list

		if flag then
			if not dict[key][key2] then
				dict[key][key2] = {}
			end

			list = dict[key][key2]
		else
			list = dict[key]
		end

		local now = tick()
		while #list > 0 and now > list[1] do
			table.remove(list, 1)
		end

		if #list < 7 then
			EnterTimeIntoLog(list) -- inferred equivalent call
			return false
		end

		local timeLeft = math.ceil(list[1] - now)

		local formattedMessage = ChatLocalization:FormatMessageToSend(
			"GameChat_ChatFloodDetector_MessageDisplaySeconds",
			string.format(
				"You must wait %d %s before sending another message!",
				timeLeft,
				timeLeft > 1 and "seconds" or "second"
			),
			"RBX_NUMBER",
			tostring(timeLeft)
		)

		speaker:SendSystemMessage(formattedMessage, key2)

		return true
	end

	object:RegisterProcessCommandsFunction(
		"flood_detection",
		FloodDetectionProcessCommandsFunction,
		ChatConstants.LowPriority
	)

	object.SpeakerRemoved:connect(function(key)
		dict[key] = nil
	end)
end

return Run