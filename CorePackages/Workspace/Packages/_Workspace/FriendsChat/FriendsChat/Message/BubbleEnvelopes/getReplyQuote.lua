local function getReplyQuote(value, p)
	local v = p or value
	if v == nil then
		return nil
	end
	if v.type == "system" or v.visibility == "hidden" then
		return nil
	end
	if v.status == "Moderated" or v.status == "Failed" then
		return nil
	end
	local content = v.content
	if type(content) ~= "string" or content == "" then
		return nil
	end
	return content
end

return getReplyQuote