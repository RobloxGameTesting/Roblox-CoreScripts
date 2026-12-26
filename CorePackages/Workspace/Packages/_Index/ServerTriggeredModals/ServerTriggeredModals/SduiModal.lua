local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local ServerDrivenUi = require(parent.ServerDrivenUi)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local React = require(parent.React)
local reportModalImpression = require(ServerTriggeredModals.reportModalImpression)
local sendModalImpressionEvent = require(parent.ServerTriggeredModalImpressions).sendModalImpressionEvent
local RoactServiceTags = require(parent.RoactServiceTags)
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local AppPage = RobloxAppEnums.AppPage
local useSduiContext = ServerDrivenUi.useSduiContext
local SduiComponent = ServerDrivenUi.SduiComponent

local function fn(props)
	local roactService = useRoactService(RoactServiceTags.RoactNetworking)
	local sduiContext = useSduiContext({
		appPage = AppPage.Home,
		dataUpdatedTimestamp = os.time(),
	})
	local modalId = props.modalId
	local modalType = props.modalType

	React.useEffect(function()
		reportModalImpression(roactService, modalId, modalType)
		sendModalImpressionEvent(modalId, modalType)
	end, {})

	return React.createElement(SduiComponent, {
		debugName = "SduiModal",
		componentConfig = props.sduiComponentConfig,
		sduiContext = sduiContext,
	})
end

return React.memo(fn)