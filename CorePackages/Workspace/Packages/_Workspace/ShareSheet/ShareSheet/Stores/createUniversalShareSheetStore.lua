local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Signals = require(parent.Signals)
local RecipientSource = require(ShareSheet.Recipients.RecipientSource)
local ShareSheetTelemetry = require(ShareSheet.telemetry.ShareSheetTelemetry)

local function createUniversalShareSheetStore()
	local signal, setIsPeoplePickerDisplayed = Signals.createSignal(false)

	local signal2, fn = Signals.createSignal(nil)

	local function hide(closeReason)
		setIsPeoplePickerDisplayed(false)
		local result = signal2(false)
		if result == nil then
			return
		end

		fn(nil)
		ShareSheetTelemetry.logLifecycle({
			context = result.context,
			telemetryId = result.telemetryId or "",
			lifecycleType = ShareSheetTelemetry.LifecycleType.Close,
			closeReason = closeReason or ShareSheetTelemetry.CloseReason.Programmatic,
			recipientSource = result.recipientSource,
		})
		if result.onHidden then
			result.onHidden()
		end
	end

	local function show(data)
		if data.recipientSource ~= nil and not RecipientSource.isValidRecipientSource(data.recipientSource) then
			error(`Invalid recipient source {data.recipientSource}`)
		end
		hide(ShareSheetTelemetry.CloseReason.Replaced)
		fn(table.clone(data))
		ShareSheetTelemetry.logLifecycle({
			context = data.context,
			telemetryId = data.telemetryId or "",
			lifecycleType = ShareSheetTelemetry.LifecycleType.Open,
			recipientSource = data.recipientSource,
		})

		if data.onShown then
			data.onShown()
		end
	end

	return {
		getIsPeoplePickerDisplayed = signal,
		getRequest = signal2,
		setIsPeoplePickerDisplayed = setIsPeoplePickerDisplayed,
		show = show,
		hide = hide,
	}
end

return createUniversalShareSheetStore