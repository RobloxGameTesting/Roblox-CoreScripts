local function shouldRenderTextChannelInDefaultWindow(p, p2): boolean
	if p2 == nil or p2.Value ~= 1 then
		return true
	end

	if p == nil then
		return true
	end

	return p.IsDefaultTextChannel == true
end

return shouldRenderTextChannelInDefaultWindow