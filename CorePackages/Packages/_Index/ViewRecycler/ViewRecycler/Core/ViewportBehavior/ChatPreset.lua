local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local AutoScrollPolicy = require(ViewRecycler.Core.Enums.AutoScrollPolicy)
local ReachedThreshold = require(ViewRecycler.Core.ViewportBehavior.ReachedThreshold)
local ScrollAlignment = require(ViewRecycler.Core.Enums.ScrollAlignment)

local ChatPreset = {}

function ChatPreset.create(options)
	local startReachedThreshold = if options == nil then 0 else options.startReachedThreshold or 0
	local endReachedThreshold = if options == nil then 1 else options.endReachedThreshold or 1
	ReachedThreshold.validate(startReachedThreshold, "ChatPreset: startReachedThreshold")
	local autoScrollThreshold = if options == nil then 1 else options.autoScrollThreshold or 1
	ReachedThreshold.validate(endReachedThreshold, "ChatPreset: endReachedThreshold")
	ReachedThreshold.validate(autoScrollThreshold, "ChatPreset: autoScrollThreshold")
	return table.freeze({
		initialScrollAlignment = ScrollAlignment.End,
		contentAlignment = ScrollAlignment.End,
		autoScrollOnChange = AutoScrollPolicy.WhenAtEnd,
		autoScrollThreshold = autoScrollThreshold,
		preserveScrollPositionOnChange = true,
		startReachedThreshold = startReachedThreshold,
		endReachedThreshold = endReachedThreshold,
	})
end

return table.freeze(ChatPreset)