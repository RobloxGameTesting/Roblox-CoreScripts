local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Types = require(Foundation.Components.Types)

local function useProgressBinding(object)
	if ReactIs.isBinding(object) then
		local mapped = object:map(function(value: number)
			return math.clamp(value / 100, 0, 1)
		end)

		return mapped, object == nil
	end
	return if object ~= nil then math.clamp(object / 100, 0, 1) else nil, object == nil
end

return useProgressBinding