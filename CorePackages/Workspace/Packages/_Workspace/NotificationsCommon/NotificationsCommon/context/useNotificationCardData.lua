local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local React = require(parent3.React)
local NotificationCardContext = require(parent.NotificationCardContext)

local function useNotificationCardData()
	local notificationCard = React.useContext(NotificationCardContext)
	return notificationCard
end

return useNotificationCardData