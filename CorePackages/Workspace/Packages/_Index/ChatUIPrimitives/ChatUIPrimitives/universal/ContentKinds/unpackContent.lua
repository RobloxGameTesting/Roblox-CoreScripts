local Types = require(script.Parent.Parent.Types)

local function unpackContent(items)
	if type(items) ~= "table" then
		return nil, nil
	end
	local key, value = next(items)
	if type(key) ~= "string" or value == nil or next(items, key) ~= nil then
		return nil, nil
	end
	return key, value
end

return unpackContent