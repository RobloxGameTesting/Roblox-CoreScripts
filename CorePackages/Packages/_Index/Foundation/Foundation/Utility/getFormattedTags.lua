local Foundation = script:FindFirstAncestor("Foundation")

local Flags = require(Foundation.Utility.Flags)
local Types = require(Foundation.Components.Types)
local devAssert = require(Foundation.Utility.devAssert)

local function getFormattedTags(value)
	if value ~= nil then
		if typeof(value) == "table" then
			local keys = {}
			for key, v in value do
				if v then
					table.insert(keys, key)
				end
			end
			return table.concat(keys, " ")
		elseif typeof(value) == "string" then
			return value
		end
		if Flags.FoundationDevOnlyPropAsserts then
			devAssert(false, "Invalid argument to useStyleTags. Expected a table or string, got " .. typeof(value))
		else
			assert(false, "Invalid argument to useStyleTags. Expected a table or string, got " .. typeof(value))
		end
	end

	return nil
end

return getFormattedTags