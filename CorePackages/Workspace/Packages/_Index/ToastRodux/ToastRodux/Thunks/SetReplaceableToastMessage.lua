local ToastRodux = script:FindFirstAncestor("ToastRodux")
local parent = ToastRodux.Parent

local SharedFlags = require(parent.SharedFlags)

local RemoveCurrentToastMessage = require(ToastRodux.Actions.RemoveCurrentToastMessage)
local SetCurrentToastMessage = require(ToastRodux.Actions.SetCurrentToastMessage)

local object = setmetatable({}, { __mode = "k" })

return function(toastMessage, flag: boolean)
	return function(object2)
		if flag then
			local entry = object[object2]
			if entry ~= nil then
				entry.toastMessage = toastMessage
				return
			end

			local currentToastMessage = object2:getState().CurrentToastMessages.currentToastMessage
			if
				currentToastMessage ~= nil
				and currentToastMessage.toastMessage == toastMessage.toastMessage
				and currentToastMessage.isLocalized == toastMessage.isLocalized
			then
				object2:dispatch(RemoveCurrentToastMessage())
				local v = { toastMessage = toastMessage }
				object[object2] = v

				local duration = math.max(0, SharedFlags.FIntMomentsLinkCopiedReplaceGapMs) / 1000
				task.delay(duration, function()
					object[object2] = nil
					object2:dispatch(SetCurrentToastMessage(v.toastMessage))
				end)
				return
			end
		end
		object2:dispatch(SetCurrentToastMessage(toastMessage))
	end
end