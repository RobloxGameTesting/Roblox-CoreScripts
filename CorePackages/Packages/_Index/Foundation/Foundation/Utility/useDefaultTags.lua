local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Types = require(Foundation.Components.Types)

local Dash = require(parent.Dash)
local React = require(parent.React)

local function useDefaultTags(value, key: string)
	return React.useMemo(function()
		if value ~= nil then
			return if type(value) == "string" then `{key} {value}` else Dash.join(value, { [key] = true })
		end
		return key
	end, { value, key })
end

return useDefaultTags