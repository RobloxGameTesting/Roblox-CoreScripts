local checkListConsistency = require(script.Parent.checkListConsistency)

local function recursiveToString(items, value: string?)
	value = value or ""

	if type(items) == "table" then
		local text = ""
		if not checkListConsistency(items) then
			text ..= "-- WARNING: this table fails the list consistency test\n"
		end
		text ..= "{\n"
		for k, item in pairs(items) do
			if type(k) == "string" then
				text ..= "  " .. value .. tostring(k) .. " = " .. recursiveToString(item, "  " .. value) .. ";\n"
			end

			if type(k) == "number" then
				text ..= "  " .. value .. recursiveToString(item, "  " .. value) .. ",\n"
			end
		end
		return text .. value .. "}"
	end

	return tostring(items)
end

return recursiveToString