local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Types = require(Foundation.Components.Types)

local function getBindableValue(object)
	if ReactIs.isBinding(object) then
		return object:getValue()
	end
	return object
end

return getBindableValue