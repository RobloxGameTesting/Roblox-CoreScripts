local TextChatService = game:GetService("TextChatService")

local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local isDirectChatChannel = require(TextChannelWindow.isDirectChatChannel)
local FFlagExpChatUniverseChatPresetEnabled = require(TextChannelWindow.Flags.FFlagExpChatUniverseChatPresetEnabled)

local FFlagExpChatTextChannelWindowQuickWordsNonDirect = require(TextChannelWindow.Flags.FFlagExpChatTextChannelWindowQuickWordsNonDirect)
local Logger = require(TextChannelWindow.Logger)

local function getRBXGeneralChannel(): Instance? -- 1 equivalent call inferred from this helper
	local rbxGeneral = TextChatService:FindFirstChild("RBXGeneral", true)
	if rbxGeneral and rbxGeneral:IsA("TextChannel") then
		return rbxGeneral
	end
	return nil
end

local function sendPreset(p: string, p2): string
	local v = p2

	if FFlagExpChatTextChannelWindowQuickWordsNonDirect then
		if v ~= nil and isDirectChatChannel(v) then
			return "DirectChat"
		end
	elseif v ~= nil and v.Name ~= "RBXGeneral" then
		v = getRBXGeneralChannel() -- inferred equivalent call
	end

	if not v then
		if not FFlagExpChatUniverseChatPresetEnabled then
			return "NoChannel"
		end
		local success, result = pcall(function()
			TextChatService:SendUniverseChatPresetAsync(p)
		end)
		if not success then
			Logger:warning("SendUniverseChatPresetAsync failed: {}", tostring(result))
			return "SendFailed"
		end
		return "Sent"
	end

	local success, result = pcall(function()
		v:SendPresetAsync(p)
	end)
	if not success then
		Logger:warning("SendPresetAsync failed: {}", tostring(result))
		return "SendFailed"
	end

	return "Sent"
end

return sendPreset