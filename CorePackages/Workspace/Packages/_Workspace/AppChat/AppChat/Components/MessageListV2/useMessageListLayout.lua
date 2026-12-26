local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local FIntAppChatMessageListV2EstimatedRowHeight = require(AppChat.Flags.FIntAppChatMessageListV2EstimatedRowHeight)

local v = table.freeze({
	accepted = false,
	geometryChanged = false,
})
local function rejectEmptyMeasurements(measured, callback) -- 1 equivalent call inferred from this helper
	local clone = table.clone(measured)
	function clone.updateItemMeasurement(p)
		if p.length <= 0 then
			return v
		end
		local result = measured.updateItemMeasurement(p)
		callback()
		return result
	end
	return clone
end

local function useMessageListLayout(current)
	local ref = React.useRef(current)
	ref.current = current
	local result = React.useState(function()
		local done = false
		return rejectEmptyMeasurements( -- inferred equivalent call
			ViewRecycler.Layout.measured({
				estimatedItemLength = FIntAppChatMessageListV2EstimatedRowHeight,
			}),
			function()
				if done then
					return
				end
				done = true

				task.defer(function()
					local current = ref.current
					if current ~= nil then
						current()
					end
				end)
			end
		)
	end)

	React.useEffect(function()
		return function()
			ref.current = nil
			result.destroy()
		end
	end, { result })
	return result
end

return useMessageListLayout