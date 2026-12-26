local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))
local ChatConstants = require(ClientChatModules:WaitForChild("ChatConstants"))

local ChatLocalization

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)
if ChatLocalization == nil then ChatLocalization = {} end
if not ChatLocalization.FormatMessageToSend or not ChatLocalization.LocalizeFormattedMessage then
	function ChatLocalization:FormatMessageToSend(_, p)
		return p
	end
end

local errorMessageTextColor = ChatSettings.ErrorMessageTextColor or Color3.fromRGB(245, 50, 50)
local v = { ChatColor = errorMessageTextColor }

local function Run(object)
	local Players = game:GetService("Players")

	local channel = object:AddChannel("Team")
	channel.WelcomeMessage = ChatLocalization:FormatMessageToSend(
		"GameChat_TeamChat_WelcomeMessage",
		"This is a private channel between you and your team members."
	)
	channel.Joinable = false
	channel.Leavable = false
	channel.AutoJoin = false
	channel.Private = true

	local function TeamChatReplicationFunction(p, p2, p3): boolean
		local speaker = object:GetSpeaker(p)
		local channel = object:GetChannel(p3)
		if speaker and channel then
			local player = speaker:GetPlayer()
			if player then
				for _, speaker2 in pairs(channel:GetSpeakerList()) do
					local speaker3 = object:GetSpeaker(speaker2)
					if speaker3 then
						local speakerPlayer = speaker3:GetPlayer()
						if speakerPlayer and player.Team == speakerPlayer.Team then
							local colors = {
								NameColor = player.TeamColor.Color,
								ChatColor = player.TeamColor.Color,
								ChannelColor = player.TeamColor.Color,
							}
							speaker3:SendMessage(p2, p3, p, colors)
						end
					end
				end
			end
		end

		return true
	end

	channel:RegisterProcessCommandsFunction(
		"replication_function",
		TeamChatReplicationFunction,
		ChatConstants.LowPriority
	)

	local function DoTeamCommand(p, text, p2)
		if text == nil then
			text = ""
		end

		local speaker = object:GetSpeaker(p)
		if speaker then
			local player = speaker:GetPlayer()

			if player then
				if player.Team == nil then
					speaker:SendSystemMessage(
						ChatLocalization:FormatMessageToSend(
							"GameChat_TeamChat_CannotTeamChatIfNotInTeam",
							"You cannot team chat if you are not on a team!"
						),
						p2,
						v
					)
					return
				end

				local team = object:GetChannel("Team")
				if team then
					if not speaker:IsInChannel(team.Name) then
						speaker:JoinChannel(team.Name)
					end
					if text and string.len(text) > 0 then
						speaker:SayMessage(text, team.Name)
					end
					speaker:SetMainChannel(team.Name)
				end
			end
		end
	end

	local function TeamCommandsFunction(p, text, kind: string)
		local flag = false

		if text == nil then
			error("Message is nil")
		end

		if kind == "Team" then
			return false
		end

		if string.sub(text, 1, 6):lower() == "/team " or text:lower() == "/team" then
			DoTeamCommand(p, string.sub(text, 7), kind)
			flag = true
		elseif string.sub(text, 1, 3):lower() == "/t " or text:lower() == "/t" then
			DoTeamCommand(p, string.sub(text, 4), kind)
			flag = true
		elseif string.sub(text, 1, 2):lower() == "% " or text:lower() == "%" then
			DoTeamCommand(p, string.sub(text, 3), kind)
			flag = true
		end

		return flag
	end

	object:RegisterProcessCommandsFunction("team_commands", TeamCommandsFunction, ChatConstants.StandardPriority)

	local function GetDefaultChannelNameColor()
		if ChatSettings.DefaultChannelNameColor then
			return ChatSettings.DefaultChannelNameColor
		end
		return Color3.fromRGB(35, 76, 142)
	end

	local function PutSpeakerInCorrectTeamChatState(speaker, player)
		if player.Neutral or player.Team == nil then
			speaker:UpdateChannelNameColor(channel.Name, GetDefaultChannelNameColor())

			if speaker:IsInChannel(channel.Name) then
				speaker:LeaveChannel(channel.Name)
			end
		elseif not player.Neutral and player.Team then
			speaker:UpdateChannelNameColor(channel.Name, player.Team.TeamColor.Color)

			if not speaker:IsInChannel(channel.Name) then
				speaker:JoinChannel(channel.Name)
			end
		end
	end

	object.SpeakerAdded:connect(function(p)
		local speaker = object:GetSpeaker(p)
		if speaker then
			local player = speaker:GetPlayer()
			if player then
				PutSpeakerInCorrectTeamChatState(speaker, player)
			end
		end
	end)

	local connections = {}
	Players.PlayerAdded:connect(function(player)
		local changedConnection = player.Changed:connect(function(kind)
			local speaker = object:GetSpeaker(player.Name)
			if speaker then
				if kind == "Neutral" then
					PutSpeakerInCorrectTeamChatState(speaker, player)
				elseif kind == "Team" then
					PutSpeakerInCorrectTeamChatState(speaker, player)
					if speaker:IsInChannel(channel.Name) then
						local formattedMessage = ChatLocalization:FormatMessageToSend(
							"GameChat_TeamChat_NowInTeam",
							string.format("You are now on the '%s' team.", player.Team.Name),
							"RBX_NAME",
							player.Team.Name
						)

						speaker:SendSystemMessage(formattedMessage, channel.Name)
					end
				end
			end
		end)
		connections[player] = changedConnection
	end)

	Players.PlayerRemoving:connect(function(player)
		local connection = connections[player]
		if connection then
			connection:Disconnect()
		end
		connections[player] = nil
	end)
end

return Run