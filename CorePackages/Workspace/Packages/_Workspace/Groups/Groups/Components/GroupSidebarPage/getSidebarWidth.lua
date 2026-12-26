local function getSidebarWidth(x: number): number
	if x < 700 then
		return 216
	elseif x < 1140 then
		return 256
	end
	return 327
end

return getSidebarWidth