local function getMessageTextSize(p, flag: boolean?)
	if p == nil then
		return nil
	end
	if flag then
		return p.SpatialPanelTextSize
	end
	return p.TextSize
end

return getMessageTextSize