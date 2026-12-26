local function shouldSuppressUnreadForTabMetadata(text: string?): boolean
	if text == nil or text == "" then
		return false
	end
	return string.sub(text, 1, 18) == "Roblox.ChatEnabled"
		or string.sub(text, 1, 14) == "Roblox.Welcome"
		or string.sub(text, 1, 14) == "Roblox.Summary"
		or string.sub(text, 1, 22) == "Roblox.Whisper.Welcome"
end

return shouldSuppressUnreadForTabMetadata