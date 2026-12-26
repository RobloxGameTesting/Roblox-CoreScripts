local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local React = require(parent3.React)
local NotificationCardContext = require(parent.NotificationCardContext)
local kind = require(parent2.type)

local function useNotificationCardState(key)
	local notificationCard = React.useContext(NotificationCardContext)
	if key then
		return notificationCard.state and notificationCard.state.visualItems and notificationCard.state.visualItems[key]
			or {}
	end
	return notificationCard.state
end

return useNotificationCardState