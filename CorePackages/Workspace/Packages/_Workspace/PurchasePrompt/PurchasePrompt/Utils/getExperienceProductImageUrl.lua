local function getExperienceProductImageUrl(kind: string?, p): string?
	if kind and kind ~= "" then
		return kind
	end
	return string.format("rbxthumb://type=GameIcon&id=%s&w=150&h=150", tostring(p))
end

return getExperienceProductImageUrl