local TextChatService = game:GetService("TextChatService")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local ExpChatShared = script:FindFirstAncestor("ExpChatShared")

local parent = ExpChatShared.Parent
local Dictionary = require(parent.llama).Dictionary
local result = require(ExpChatShared.Logger):new("ExpChat/Command/Whisper")

local Actions = ExpChatShared.Actions
local ChatInputBarActivatedWhisperMode = require(Actions.ChatInputBarActivatedWhisperMode)

local Commands = script:FindFirstAncestor("Commands")
local getAutocompletePlayersFromString = require(Commands.getAutocompletePlayersFromString)
local getNameFromWhisper = require(Commands.Whisper.getNameFromWhisper)
local types = require(Commands.types)

return {
	name = script.Name,
	alias = { "/whisper", "/w" },
	clientRun = function(object, p: number, p2: string)
		local autoCastCommand = object:getState().AutoCastCommands[script.Name]
		local name = getNameFromWhisper(p2, autoCastCommand)

		if name then
			local players = object:getState().Players
			local joined = Dictionary.join(players, {
				byUserId = Dictionary.removeKey(players.byUserId, tostring(p)),
			})

			local autocompletePlayers = getAutocompletePlayersFromString(joined, name)
			if #autocompletePlayers == 0 then
				result:debug("Autocomplete: No matches!")

				local entry = players.byUserId[tostring(p)]
				if entry and (name == entry.displayName or name == "@" .. entry.username) then
					return {
						key = "InGame.UnknownNamespace.GameChat_PrivateMessaging_CannotWhisperToSelf",
						args = nil,
						metadata = "Roblox.Whisper.Error.CannotWhisperToSelf",
					}
				end

				return {
					key = "CoreScripts.TextChat.Mute.Error.TargetDoesNotExist",
					args = { RBX_NAME = name or "" },
					metadata = "Roblox.Whisper.Error.TargetDoesNotExist",
				}
			elseif #autocompletePlayers == 1 then
				local autocompletePlayer = autocompletePlayers[1]

				local userId = tonumber(autocompletePlayer.userId)
				if userId then
					local childName = string.format(
						"RBXWhisper:%d_%d",
						userId > p and p or userId,
						userId < p and p or userId
					)

					local child = TextChatService:FindFirstChild(childName, true)
					if not child then
						local experienceChat = RobloxReplicatedStorage:FindFirstChild("ExperienceChat")
						if experienceChat then
							local whisperChat = experienceChat:FindFirstChild("WhisperChat")
							if whisperChat and whisperChat:IsA("RemoteFunction") then
								child = whisperChat:InvokeServer(autocompletePlayer.userId)

								if not child then
									result:error("Could not create whisper channel for some reason.")
									return {
										key = "CoreScripts.TextChat.Whisper.Error.CannotChat",
										args = nil,
										metadata = "Roblox.Whisper.Error.Unknown",
									}
								end
							else
								result:error(
									"Could not create whisper channel because WhisperChat RemoteFunction is missing."
								)
								return {
									key = "",
									metadata = "Roblox.Whisper.Error.Unknown",
								}
							end
						else
							result:error(
								"Could not create whisper channel because RobloxReplicatedStorage.ExperienceChat is missing."
							)
							return {
								key = "",
								metadata = "Roblox.Whisper.Error.Unknown",
							}
						end
					end

					object:dispatch(ChatInputBarActivatedWhisperMode(nil, child))

					return {
						key = "CoreScripts.TextChat.Notification.WhisperChat.Created",
						args = { RBX_NAME = name },
						metadata = "Roblox.Whisper.Info.Success",
					}
				end
			else
				result:debug("Autocomplete: Too many matches!")
				return {
					key = "CoreScripts.TextChat.Whisper.Error.CannotChat",
					metadata = "Roblox.Whisper.Error.TooManyMatches",
				}
			end
		end

		return { key = "", metadata = "Roblox.Whisper.Error.Unknown" }
	end,
}