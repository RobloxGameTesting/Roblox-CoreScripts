local getUnifiedDeferredEventStore = require(script.Parent.Store.getUnifiedDeferredEventStore)
local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)

local WIDGET_LOADED = UnifiedEventLogEnums.MarketplaceUnifiedAction.WIDGET_LOADED

local function flushDeferredWidgetLoaded()
	local unifiedDeferredEventStore = getUnifiedDeferredEventStore(false)
	unifiedDeferredEventStore.markEntered()

	local result = unifiedDeferredEventStore.takePending(WIDGET_LOADED)
	for _, fn in result do
		fn()
	end
end

return flushDeferredWidgetLoaded