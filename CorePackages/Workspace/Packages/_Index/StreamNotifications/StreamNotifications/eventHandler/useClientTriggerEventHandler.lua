local parent = script:FindFirstAncestor("StreamNotifications").Parent
local React = require(parent.React)

local useTCStreamNotificationEventHandler = require(parent.TrustedContacts).EventHandlers.useTCStreamNotificationEventHandler

local function useClientTriggerEventHandler()
	local tcStreamNotificationEventHandler = useTCStreamNotificationEventHandler()

	local callback = React.useCallback(function(kind: string?, p)
		if kind == "TrustedContactsDoubleOptInModal" then
			tcStreamNotificationEventHandler({
				clientEventsPayload = p.clientEventsPayload,
				callback = p.callback,
			})
		end
	end, { tcStreamNotificationEventHandler })

	return callback
end

return useClientTriggerEventHandler