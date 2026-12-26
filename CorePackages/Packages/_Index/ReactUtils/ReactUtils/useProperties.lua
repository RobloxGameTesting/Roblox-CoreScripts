local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)

local usePropertiesBase = require(script.Parent.usePropertiesBase)

local function useProperties(a, b, ...)
	return usePropertiesBase(a, b, false, ...)
end

return useProperties