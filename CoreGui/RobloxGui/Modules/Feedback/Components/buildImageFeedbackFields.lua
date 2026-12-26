local function parseAsset(text: string?) -- 2 equivalent calls inferred from this helper
	if text == nil then
		return nil, ""
	end
	local result = string.match(text, "rbxassetid://(%d+)")
	if result == nil then
		return nil, ""
	end
	return result, string.match(text, "version=(%d+)") or ""
end

return function(p: number, text: string?, text2: string?)
	local asset, v = parseAsset(text) -- inferred equivalent call
	if asset == nil then
		return nil
	end
	local asset2, v2 = parseAsset(text2) -- inferred equivalent call
	local translation = if asset2 ~= nil then asset2 .. "#" .. v2 else ""

	return {
		identifier = p .. "#" .. asset .. "#" .. v,
		source = asset .. "#" .. v,
		translation = translation,
	}
end