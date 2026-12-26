return function(p, text: string)
	local v = p
	if not v then
		return nil
	end
	for _, key in ipairs(text:split(".")) do
		if v[key] == nil then
			return nil
		end

		v = v[key]
	end

	return v
end