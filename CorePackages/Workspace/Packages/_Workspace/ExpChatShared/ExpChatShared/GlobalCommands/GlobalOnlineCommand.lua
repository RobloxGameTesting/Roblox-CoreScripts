local TextChatService = game:GetService("TextChatService")

local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local result = require(ExpChatShared.Logger):new("ExpChat/GlobalCommand/Online")

local types = require(script.Parent.types)

local FFlagExpChatUseUpdatedUserCountStrings = require(ExpChatShared.Flags.FFlagExpChatUseUpdatedUserCountStrings)

return {
	name = script.Name,
	alias = { "/online" },
	clientRun = function(_, p, _, _)
		local success, result2 = pcall(function()
			return TextChatService:GetChatableUserCountAsync(p, "global")
		end)

		if not success then
			result:warning("GetChatableUserCountAsync ({}) failed: {}", "global", tostring(result2))
			return nil
		end

		local key
		if FFlagExpChatUseUpdatedUserCountStrings then
			key = result2 == 1 and "CoreScripts.TextChat.Online.Success.Singular3"
				or "CoreScripts.TextChat.Online.Success.Plural2"
		else
			key = result2 == 1 and "CoreScripts.TextChat.Online.Success.Singular"
				or "CoreScripts.TextChat.Online.Success.Plural"
		end

		return {
			key = key,
			metadata = "Roblox.GlobalOnline.Info",
			args = { RBX_COUNT = result2 },
		}
	end,
}