local defineFastString = game:DefineFastString("SduiNonGameTopicIds", "300000000, 600000000, 100000010")
local set = {}
for match in defineFastString:gmatch("(%w+)") do
	set[match] = true
end

local function isSduiGameOmniFeedItem(kind: string, p): boolean
	if kind ~= "sdui" then
		return false
	end

	if p == nil then
		return false
	end

	return not set[tostring(p)]
end

return isSduiGameOmniFeedItem