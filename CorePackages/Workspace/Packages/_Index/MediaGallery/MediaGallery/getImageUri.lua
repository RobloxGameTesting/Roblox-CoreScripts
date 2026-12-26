local function getImageUri(text: string?): string?
	if text == nil or text == "" then
		return ""
	end

	local start = string.find(text, "http://www.roblox.com/asset/?id=", 1, true)
	if start and start == 1 then
		local text2 = string.sub(text, 33)
		return `rbxthumb://type=Asset&id={text2}&w=768&h=432`
	end
	if tonumber(text) then
		return `rbxthumb://type=Asset&id={text}&w=768&h=432`
	end
	return text
end

return getImageUri