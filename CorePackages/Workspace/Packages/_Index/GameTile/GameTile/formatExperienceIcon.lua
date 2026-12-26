local function formatExperienceIcon(p: string?, p2: string): string?
	if p then
		return p
	end
	return `rbxthumb://type=GameIcon&id={p2}&w=150&h=150`
end

return formatExperienceIcon