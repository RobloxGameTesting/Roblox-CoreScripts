local ExpChat = script:FindFirstAncestor("ExpChat")
local GetFFlagExpChatEnableVoiceReverseNudge = require(ExpChat.Flags.GetFFlagExpChatEnableVoiceReverseNudge)

return function(kind, p: number, p2: string, flag: boolean)
	if kind == "Connecting" then
		return "icons/controls/voice/" .. p2 .. "_0_dark"
	end

	local text

	if kind == "Muted" or kind == "LOCAL_MUTED" then
		text = "icons/controls/voice/" .. p2 .. "_off_light"
	elseif kind == "Inactive" or kind == "Connecting" then
		text = "icons/controls/voice/" .. p2 .. "_0_light"
	elseif kind == "Talking" then
		local v = math.floor(p * 5 + 0.5) * 20
		text = "icons/controls/voice/" .. p2 .. "_" .. tostring(v) .. "_light"

		if GetFFlagExpChatEnableVoiceReverseNudge() then
			local text2 = flag and "red_" or ""
			text = "icons/controls/voice/" .. text2 .. p2 .. "_" .. tostring(v) .. "_light"
		end
	else
		text = "icons/controls/voice/" .. p2 .. "_error_light"
	end

	return text
end