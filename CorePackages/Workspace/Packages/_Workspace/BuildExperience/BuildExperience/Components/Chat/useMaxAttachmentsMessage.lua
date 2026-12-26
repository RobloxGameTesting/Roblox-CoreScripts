local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local function useMaxAttachmentsMessage(flag: boolean)
	local state, setState = React.useState(nil)
	React.useEffect(function()
		if flag then
			setState(nil)
		end
	end, { flag })
	local show = React.useCallback(function()
		if flag then
			return
		end
		setState(function(value: number?)
			return (value or 0) + 1
		end)
	end, { flag })
	local dismiss = React.useCallback(function()
		setState(nil)
	end, {})

	return {
		count = if flag then nil else state,
		show = show,
		dismiss = dismiss,
	}
end

return useMaxAttachmentsMessage