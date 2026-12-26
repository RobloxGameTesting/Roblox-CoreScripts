local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local VideoUtils = require(parent.VideoUtils)

local FFlagLuaAppSduiSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSduiSuppressVideoDetectorDuringScroll

local function useFeedVideoScrollCallbacks(object)
	local callback = React.useCallback(function()
		if object then
			object:onScrollStart()
			if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll and object.suppressDetectorsDuringScroll then
				object.setDetectorsUnmounted(true)
			end
		end
	end, { object })
	local callback2 = React.useCallback(function(p: number)
		if object then
			if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll and object.suppressDetectorsDuringScroll then
				object.setDetectorsUnmounted(false)
			end
			object:onScrollSettled("Y", p)
		end
	end, { object })
	return callback, callback2
end

return useFeedVideoScrollCallbacks