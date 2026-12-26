local parent = script.Parent.Parent
local OpenNativeClosePrompt = require(parent.Actions.OpenNativeClosePrompt)

return function(object, object2, p)
	local function getDisplayCount(): number -- 1 equivalent call inferred from this helper
		return tonumber(object2:GetItem("NativeCloseLuaPromptDisplayCount")) or 0
	end

	local function setDisplayCount(displayCount) -- 1 equivalent call inferred from this helper
		object2:SetItem("NativeCloseLuaPromptDisplayCount", tostring(displayCount))
		object2:flush()
	end

	local notificationTypeList = object:GetNotificationTypeList()

	return function(object3)
		local closingApp = object3:getState().nativeClosePrompt.closingApp
		local displayCount = getDisplayCount() -- inferred equivalent call

		if closingApp or displayCount >= p then
			object:BroadcastNotification("", notificationTypeList.NATIVE_EXIT)
		else
			object3:dispatch(OpenNativeClosePrompt())
			setDisplayCount(displayCount + 1) -- inferred equivalent call
		end
	end
end