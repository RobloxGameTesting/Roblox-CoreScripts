local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RecycledFeedTypes = require(parent.AvatarExperienceUIKit.RecycledFeedTypes)

local WidgetListInfoViewModel = require(script.Parent.Parent.WidgetListInfoViewModel)
local useCatalogViewRecyclerViewModel = require(script.Parent.useCatalogViewRecyclerViewModel)

local function useSeeAllScrollAnchor(p, callback)
	local ref = React.useRef(nil)

	local callback2 = React.useCallback(function(p2)
		local current = p.current
		if current then
			ref.current = current:captureScrollAnchorSnapshot()
		end
		callback(p2)
	end, { p, callback })

	local callback3 = React.useCallback(function()
		local current = ref.current
		local current2 = p.current
		if current == nil or current2 == nil then
			return false
		end
		return current2:restoreScrollAnchorSnapshot(current)
	end, { p })

	return callback2, callback3
end

return useSeeAllScrollAnchor