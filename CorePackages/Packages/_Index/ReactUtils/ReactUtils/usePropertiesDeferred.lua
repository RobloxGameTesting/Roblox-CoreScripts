local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)
local usePropertiesBase = require(script.Parent.usePropertiesBase)

local function usePropertiesDeferred(a, b, ...)
	return usePropertiesBase(a, b, true, ...)
end

return usePropertiesDeferred