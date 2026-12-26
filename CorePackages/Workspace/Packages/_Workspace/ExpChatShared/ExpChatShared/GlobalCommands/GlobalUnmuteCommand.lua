local Players = game:GetService("Players")

local types = require(script.Parent.types)

return {
	name = script.Name,
	alias = { "/unmute", "/um" },
	clientRun = function(_, _, text, p)
		local parts = string.split(text, " ")
		local part = parts[2]
		local flag = part ~= nil and string.sub(part, 1, 1) == "@"
		local text2 = if flag then string.sub(part, 2) else part

		if not text2 or #text2 < 3 then
			return {
				key = "CoreScripts.TextChat.Mute.Error.TargetDoesNotExist",
				args = { RBX_NAME = text2 or "" },
				metadata = "Roblox.GlobalUnmute.Error.PlayerNotFound",
			}
		end

		if not p or not p.globalMutedUsersStore then
			return {
				key = "CoreScripts.TextChat.MessageStatus.Warning.Unknown",
				args = {},
				metadata = "Roblox.GlobalUnmute.Error.ContextNotAvailable",
			}
		end

		if flag then
			local text3 = string.lower(text2)
			if Players.LocalPlayer and string.lower(Players.LocalPlayer.Name) == text3 then
				return {
					key = "CoreScripts.TextChat.Mute.Error.CannotMuteSelf",
					args = {},
					metadata = "Roblox.GlobalUnmute.Error.CannotMuteSelf",
				}
			end
			p.globalMutedUsersStore.unmuteGlobalUsername(text3)
			return {
				key = "CoreScripts.TextChat.Unmute.Success",
				args = { RBX_NAME = "@" .. text3 },
				metadata = "Roblox.GlobalUnmute.Info.Success",
			}
		end
		p.globalMutedUsersStore.unmuteGlobalDisplayName(text2)
		return {
			key = "CoreScripts.TextChat.Unmute.Success",
			args = { RBX_NAME = text2 },
			metadata = "Roblox.GlobalUnmute.Info.Success",
		}
	end,
}