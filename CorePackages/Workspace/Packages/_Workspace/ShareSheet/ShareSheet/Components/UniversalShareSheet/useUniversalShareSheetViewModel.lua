local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local SignalsReact = require(parent.SignalsReact)

local useShareSheetViewModel = require(script.Parent.Parent.useShareSheetViewModel)
local GetUniversalShareSheetStore = require(ShareSheet.Stores.GetUniversalShareSheetStore)

local function useUniversalShareSheetViewModel()
	local universalShareSheetStore = GetUniversalShareSheetStore()
	local signalState = SignalsReact.useSignalState(universalShareSheetStore.getRequest)
	if signalState == nil then
		return nil
	end

	return {
		context = signalState.context,
		formatSuccessSnackbarText = signalState.formatSuccessSnackbarText,
		isOpen = true,
		messagePlaceholder = signalState.messagePlaceholder,
		onCloseWithReason = universalShareSheetStore.hide,
		recipientSource = signalState.recipientSource,
		telemetryId = signalState.telemetryId,
		url = signalState.url,
	}
end

return useUniversalShareSheetViewModel