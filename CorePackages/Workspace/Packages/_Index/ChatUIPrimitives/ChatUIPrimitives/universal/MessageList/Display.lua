local function getMode(p, p2: string?)
	return if p ~= nil then p.mode else p2
end

local function shouldShowInlineAvatars(p): boolean
	return p ~= nil and p.mode == "inline" and p.showAvatars == true
end

return {
	getMode = getMode,
	shouldShowInlineAvatars = shouldShowInlineAvatars,
}