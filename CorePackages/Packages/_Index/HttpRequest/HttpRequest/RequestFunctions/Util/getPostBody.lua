local HttpService = game:GetService("HttpService")

return function(value, kind)
	if kind == "POST" or kind == "PATCH" then
		if type(value) == "table" then
			return HttpService:JSONEncode(value)
		elseif type(value) == "string" then
			return value
		end
		error("Expected postBody to be a string or table")
	end

	return nil
end