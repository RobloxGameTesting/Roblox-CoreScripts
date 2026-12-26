local function assetIdAsContent(text)
	if typeof(text) == "string" and text:find("^.+://") then
		return text
	end

	return `rbxassetid://{text}`
end

return assetIdAsContent