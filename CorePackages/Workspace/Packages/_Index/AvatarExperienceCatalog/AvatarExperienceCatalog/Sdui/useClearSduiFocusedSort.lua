local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local function useClearSduiFocusedSort(p)
	local dispatch = useDispatch()
	return React.useCallback(function(p2: string?)
		if not p2 then
			return
		end

		dispatch(p.ClearWidgetInfo(nil, p2))
	end, { dispatch, p.ClearWidgetInfo })
end

return useClearSduiFocusedSort