local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Types = require(Foundation.Components.Types)

local function joinBindables(items, callback)
	local dict = {}
	local dict2 = {}
	local flag = false

	for k, item in items do
		if ReactIs.isBinding(item) then
			dict[k] = item
			flag = true
		else
			dict2[k] = item
		end
	end

	if not flag then
		return callback(dict2)
	end

	return React.joinBindings(dict):map(function(items)
		local clone = table.clone(dict2)
		for k, item in items do
			clone[k] = item
		end
		return callback(clone)
	end)
end

return joinBindables