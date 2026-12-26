local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local PageContext = require(parent.AppPageShell).PageContext
local FFlagSduiPageListContent = require(parent.SharedFlags).FFlagSduiPageListContent

local Impressions = require(parent.Impressions)
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local UnifiedLogging = require(parent.UnifiedLogging)
local sendSduiFeedImpressions = UnifiedLogging.sendSduiFeedImpressions

local function SduiFeedImpressionsDetector(props)
	local ref = React.useRef(props.feedItems)
	ref.current = props.feedItems
	local sduiContext = props.sduiContext

	local sendImpressions = React.useCallback(function(list)
		if not list or #list == 0 then
			return
		end

		local current = ref.current

		local list2 = {}
		local texts = {}
		local texts2 = {}

		for _, item in list do
			if item <= 0 then
				continue
			end

			local v = current and current[item]
			if v == nil then
				sduiContext.dependencies.logger.reportError(SduiErrorType.FailedToLogFeedImpressions, {
					name = "SduiFeedImpressionsDetector",
					message = `feed item index {item} detected with no matching componentConfig`,
				}, sduiContext.appPage)
			else
				local analyticsField = findAnalyticsField("componentType", v.analyticsData)
					or SduiBuilder.getComponentType(v, sduiContext)
					or "unknown"

				local analyticsField2 = findAnalyticsField("collectionId", v.analyticsData)
				local text = if analyticsField2 ~= nil then tostring(analyticsField2) else ""

				table.insert(list2, item)
				table.insert(texts, text)
				table.insert(texts2, tostring(analyticsField))
			end
		end
		if #list2 > 0 then
			sendSduiFeedImpressions(list2, texts, texts2, sduiContext.appPage)
		end
	end, { sduiContext })

	local parentRef = props.parentRef
	local scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal
	if FFlagSduiPageListContent then
		local page = React.useContext(PageContext)

		parentRef = parentRef or page.verticalScrollingFrameRef
		scrollViewPositionChangedSignal = scrollViewPositionChangedSignal or page.scrollViewPositionChangedSignal
	end

	return React.createElement(ScreenSizeImpressionsTracker, {
		pageContext = sduiContext.routeName or sduiContext.appPage,
		parentRef = parentRef,
		impressionsTag = props.impressionsTag,
		scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
		sendImpressions = sendImpressions,
		dataUpdatedTimestamp = sduiContext.dataUpdatedTimestamp,
	})
end

return SduiFeedImpressionsDetector