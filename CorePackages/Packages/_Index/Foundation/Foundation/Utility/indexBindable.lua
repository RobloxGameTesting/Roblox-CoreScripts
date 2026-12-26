local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Types = require(Foundation.Components.Types)

local function indexBindable(object, key: string)
	if ReactIs.isBinding(object) then
		return object:map(function(value)
			return value[key]
		end)
	end

	return object[key]
end

return indexBindable