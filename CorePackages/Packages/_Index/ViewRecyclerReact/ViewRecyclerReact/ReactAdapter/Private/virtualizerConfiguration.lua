local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecyclerRoblox = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox)

local function toCorePinnedItem(data) -- 2 equivalent calls inferred from this helper
	if data == nil then
		return nil
	end
	return {
		key = data.key,
		value = data.value,
		itemViewType = data.itemType,
		estimatedLength = if FFlagViewRecyclerReact084 then data.estimatedLength else nil,
	}
end

local function virtualizerConfiguration(p, p2)
	local clone = table.clone(p)
	clone.scrollingFrame = p2.scrollingFrame
	clone.viewportOverlay = p2.viewportOverlay
	clone.pinnedStartItem = toCorePinnedItem(p.pinnedStartItem) -- inferred equivalent call
	clone.pinnedEndItem = toCorePinnedItem(p.pinnedEndItem) -- inferred equivalent call
	return clone
end

return virtualizerConfiguration