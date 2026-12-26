local parent = script:FindFirstAncestor("Markdown").Parent
local Dash = require(parent.Dash)
local forEachArgs = Dash.forEachArgs
local concat = table.concat

local function joinTags(...): string
	local list = {}
	forEachArgs(function(value)
		if typeof(value) == "string" then
			table.insert(list, value)
		elseif typeof(value) == "table" then
			for k, v in value do
				if v then
					table.insert(list, k)
				end
			end
		end
	end, ...)

	return concat(list, " ")
end

return joinTags