local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local ItemSequence = require(ViewRecycler.Core.Virtualizer.ItemSequence)
local Layout = require(ViewRecycler.Core.Layout)
local PlacementTypes = require(ViewRecycler.Core.Placement.PlacementTypes)

local v = table.freeze({
	retainedItems = table.freeze({}),
	additionalItems = table.freeze({}),
	placements = table.freeze({}),
	hasViewportRelativePlacements = false,
})

local function buildPlacementPlan(data)
	if data.activeStickyIndex == nil and data.pinnedStartItem == nil and data.pinnedEndItem == nil then
		return v
	end
	local retainedItems = {}
	local additionalItems = {}
	local placements = {}
	local length = if data.pinnedStartItem == nil then 0 else data.pinnedStartItem.length

	local activeStickyIndex = data.activeStickyIndex
	if activeStickyIndex ~= nil then
		local itemLayout = data.layout.getItemLayout(activeStickyIndex)

		local mainAxisEndLimit
		local nextStickyIndex = data.nextStickyIndex
		if nextStickyIndex ~= nil then
			local sum = data.layout.getItemLayout(nextStickyIndex).startOffset + data.contentStartOffset
			mainAxisEndLimit = sum - data.scrollOffset
		end
		local itemKey = data.itemSequence.getItemKey(activeStickyIndex)
		table.insert(retainedItems, {
			key = itemKey,
			index = activeStickyIndex,
		})
		placements[itemKey] = {
			mainAxisOffset = length,
			mainAxisLength = itemLayout.length,
			mainAxisEndLimit = mainAxisEndLimit,
			viewportRelative = true,
			zIndex = 1,
		}
	end

	for _, v2 in { data.pinnedStartItem, data.pinnedEndItem } do
		if v2 ~= nil then
			table.insert(additionalItems, {
				key = v2.key,
				identity = {
					kind = PlacementTypes.IdentityKind.Pinned,
					position = v2.position,
					revision = v2.revision,
				},
			})
			placements[v2.key] = {
				mainAxisOffset = if v2.position == PlacementTypes.PinnedPosition.Start
					then 0
					else math.max(0, data.viewportLength - v2.length),
				mainAxisLength = v2.length,
				viewportRelative = true,
				zIndex = 2,
			}
		end
	end

	return {
		retainedItems = retainedItems,
		additionalItems = additionalItems,
		placements = placements,
		hasViewportRelativePlacements = activeStickyIndex ~= nil
			or data.pinnedStartItem ~= nil
			or data.pinnedEndItem ~= nil,
	}
end

return buildPlacementPlan