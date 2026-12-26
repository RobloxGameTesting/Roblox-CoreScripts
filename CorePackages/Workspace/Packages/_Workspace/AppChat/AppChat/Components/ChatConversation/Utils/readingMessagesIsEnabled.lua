return function(p)
	if not p then
		return false
	end

	return p.getScreenProps("isVisible", false) or not p.getScreenProps("wideMode", false)
end