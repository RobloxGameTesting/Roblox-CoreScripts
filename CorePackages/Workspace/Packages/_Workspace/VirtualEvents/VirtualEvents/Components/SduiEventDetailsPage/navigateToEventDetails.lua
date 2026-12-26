local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local fetchEventDetailsPage = require(script.Parent.fetchEventDetailsPage)

local function navigateToEventDetails(p, eventId: string, universeId: string?, referralSource: string?)
	local loadTimer = SduiLoadTimer.createLoadTimer(AppPage.EventDetails)
	loadTimer.start("navigate")

	fetchEventDetailsPage(eventId, loadTimer)

	p.navigate(AppPage.EventDetails, {
		extraProps = {
			eventId = eventId,
			pageTimer = loadTimer,
			universeId = universeId,
			referralSource = referralSource,
		},
	})
end

return navigateToEventDetails