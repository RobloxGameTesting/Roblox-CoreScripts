local function getPageSideMargin(x): number
	if x > 600 then
		return 48
	elseif x > 320 then
		return 24
	end
	return 12
end

return getPageSideMargin