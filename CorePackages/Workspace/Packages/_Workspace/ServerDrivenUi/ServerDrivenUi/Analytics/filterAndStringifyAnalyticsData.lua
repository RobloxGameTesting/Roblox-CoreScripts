local function filterAndStringifyAnalyticsData(items)
	if not items or type(items) ~= "table" then
		return nil
	end

	local texts = {}

	for k, item in items do
		if type(k) == "string" and (type(item) == "string" or type(item) == "number" or type(item) == "boolean") then
			texts[k] = tostring(item)
		end
	end

	if not next(texts) then
		return nil
	end

	return texts
end

return filterAndStringifyAnalyticsData