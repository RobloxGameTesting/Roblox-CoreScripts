local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)

local function useToggleState(p)
	local enabled, setEnabled = React.useState(p or false)

	local enable = React.useCallback(function()
		setEnabled(true)
	end, {})

	local disable = React.useCallback(function()
		setEnabled(false)
	end, {})

	local toggle = React.useCallback(function()
		setEnabled(function(flag)
			return not flag
		end)
	end, {})

	return {
		enabled = enabled,
		enable = enable,
		disable = disable,
		toggle = toggle,
		set = setEnabled,
	}
end

return useToggleState