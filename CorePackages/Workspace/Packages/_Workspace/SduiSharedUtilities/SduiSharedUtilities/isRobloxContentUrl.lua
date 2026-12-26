local function isRobloxContentUrl(text): boolean
	return type(text) == "string"
		and (string.match(text, "^rbxthumb://") ~= nil or string.match(text, "^rbxasset") ~= nil)
end

return isRobloxContentUrl