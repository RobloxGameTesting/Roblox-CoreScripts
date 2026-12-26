local Chat = game:GetService("Chat")
local Players = game:GetService("Players")
local FriendService = game:GetService("FriendService")

local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))
require(ClientChatModules:WaitForChild("ChatConstants"))

local v = false

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserHandleFriendJoinNotifierOnClient")
end)
if success then
	v = result
end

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

local white = Color3.fromRGB(255, 255, 255)
local v2 = { ChatColor = white }

local function Run(object)
	local function ShowFriendJoinNotification() -- 1 equivalent call inferred from this helper
		if v == false and ChatSettings.ShowFriendJoinNotification ~= nil then
			return ChatSettings.ShowFriendJoinNotification
		end

		return false
	end

	local function SendFriendJoinNotification(player, player2)
		local speaker = object:GetSpeaker(player.Name)
		if speaker then
			local name = player2.Name
			if ChatSettings.PlayerDisplayNamesEnabled then
				name = player2.DisplayName
			end

			local formattedMessage = ChatLocalization:FormatMessageToSend(
				"GameChat_FriendChatNotifier_JoinMessage",
				string.format("Your friend %s has joined the game.", name),
				"RBX_NAME",
				name
			)
			speaker:SendSystemMessage(formattedMessage, "System", v2)
		end
	end

	local function TrySendFriendNotification(player, player2) -- 1 equivalent call inferred from this helper
		if player ~= player2 then
			coroutine.wrap(function()
				if player:IsFriendsWith(player2.UserId) then
					SendFriendJoinNotification(player, player2)
				end
			end)()
		end
	end

	if ShowFriendJoinNotification() then -- inferred equivalent call
		Players.PlayerAdded:connect(function(player)
			local players = Players:GetPlayers()
			for i = 1, #players do
				TrySendFriendNotification(players[i], player) -- inferred equivalent call
			end
		end)
	end
end

return Run