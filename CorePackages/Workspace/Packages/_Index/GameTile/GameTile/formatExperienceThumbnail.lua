local function formatExperienceThumbnail(kind: string?, p: string, flag: boolean?): string
	local v = 384
	local v2 = 216
	if flag then
		v = 768
		v2 = 432
	end

	if kind and kind ~= "0" then
		return `rbxthumb://type=Asset&id={kind}&w={v}&h={v2}`
	end
	return `rbxthumb://type=GameThumbnail&id={p}&w={v}&h={v2}`
end

return formatExperienceThumbnail