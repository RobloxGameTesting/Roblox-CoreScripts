local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local FFlagExpChatUniverseChatPresetEnabled = require(ExpChat.Flags.FFlagExpChatUniverseChatPresetEnabled)

local function getRBXGeneralChannel(): Instance? -- 1 equivalent call inferred from this helper
	local rbxGeneral = TextChatService:FindFirstChild("RBXGeneral", true)
	if rbxGeneral and rbxGeneral:IsA("TextChannel") then
		return rbxGeneral
	end
	return nil
end

local function sendPreset(p: string, p2)
	local v = p2

	if v ~= nil and v.Name ~= "RBXGeneral" then
		v = getRBXGeneralChannel() -- inferred equivalent call
	end

	if not v then
		if not FFlagExpChatUniverseChatPresetEnabled then
			return "NoChannel"
		end
		local success = pcall(function()
			TextChatService:SendUniverseChatPresetAsync(p)
		end)
		return success and "Sent" or "SendFailed"
	end

	local success = pcall(function()
		v:SendPresetAsync(p)
	end)
	return success and "Sent" or "SendFailed"
end

return sendPreset