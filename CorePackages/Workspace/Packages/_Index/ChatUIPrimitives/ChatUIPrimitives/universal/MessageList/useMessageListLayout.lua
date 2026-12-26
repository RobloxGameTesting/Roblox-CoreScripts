local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)
local MessageInlineItemMetrics = require(script.Parent.Inline.MessageInlineItemMetrics)

local v = table.freeze({
	accepted = false,
	geometryChanged = false,
})
local function rejectEmptyMeasurements(measured) -- 1 equivalent call inferred from this helper
	local clone = table.clone(measured)
	function clone.updateItemMeasurement(p)
		if p.length <= 0 then
			return v
		end
		return measured.updateItemMeasurement(p)
	end
	return clone
end

local function useMessageListLayout(p: number?)
	local estimatedItemLength = if p ~= nil then p else MessageInlineItemMetrics.MIN_HEIGHT
	local result = React.useMemo(function()
		return rejectEmptyMeasurements(ViewRecycler.Layout.measured({ -- inferred equivalent call
			estimatedItemLength = estimatedItemLength,
		}))
	end, { estimatedItemLength })
	React.useEffect(function()
		return function()
			result.destroy()
		end
	end, { result })
	return result
end

return useMessageListLayout