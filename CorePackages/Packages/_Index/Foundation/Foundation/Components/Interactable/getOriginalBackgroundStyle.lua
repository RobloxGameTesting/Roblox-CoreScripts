local Foundation = script:FindFirstAncestor("Foundation")

local parent = Foundation.Parent
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Types = require(Foundation.Components.Types)

local function getOriginalBackgroundStyle(color, transparency)
	if ReactIs.isBinding(color) and ReactIs.isBinding(transparency) then
		return React.joinBindings({
			Color3 = color,
			Transparency = transparency,
		})
	end
	if ReactIs.isBinding(color) then
		return color:map(function(color)
			return { Color3 = color, Transparency = transparency }
		end)
	end
	if ReactIs.isBinding(transparency) then
		return transparency:map(function(transparency)
			return { Color3 = color, Transparency = transparency }
		end)
	end
	return { Color3 = color, Transparency = transparency }
end

return getOriginalBackgroundStyle