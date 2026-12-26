local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)

local function useFirstSeenImpressionFilter(p)
	local ref = React.useRef({})

	React.useEffect(function()
		ref.current = {}
	end, { p })

	return React.useCallback(function(key: number): boolean
		if ref.current[key] then
			return false
		end
		ref.current[key] = true
		return true
	end, {})
end

return useFirstSeenImpressionFilter