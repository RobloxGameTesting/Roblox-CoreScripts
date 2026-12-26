local function parseXmlAttributes(text: string)
	local result = text:gmatch('%s*([A-Za-z0-9_-]+)="([^"]*)"%s*')
	local result2 = text:gmatch("%s*([A-Za-z0-9_-]+)='([^']*)'%s*")

	local xmlAttributes = {}
	for k, v in result do
		xmlAttributes[k] = v or ""
	end
	for k, v in result2 do
		xmlAttributes[k] = v or ""
	end
	return xmlAttributes
end

return parseXmlAttributes