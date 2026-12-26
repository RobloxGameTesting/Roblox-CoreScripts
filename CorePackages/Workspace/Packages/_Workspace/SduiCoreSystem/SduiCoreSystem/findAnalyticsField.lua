local function findAnalyticsField(key: string, dict, p)
	if not dict then
		return nil
	end
	if dict and dict[key] ~= nil then
		return dict[key]
	end
	if p ~= nil then
		return p
	end
	return nil
end

return findAnalyticsField