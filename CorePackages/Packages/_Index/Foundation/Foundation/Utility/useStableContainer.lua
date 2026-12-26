local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local function useStableContainer()
	local folder = React.useMemo(function()
		return Instance.new("Folder")
	end, {})

	React.useEffect(function()
		return function()
			folder:Destroy()
		end
	end, { folder })

	local callback = React.useCallback(function(parent)
		folder.Parent = parent
	end, { folder })

	return folder, callback
end

return useStableContainer