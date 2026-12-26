local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local ShareSheetView = require(script.Parent.Parent.ShareSheetView)
local useShareSheetViewModel = require(script.Parent.Parent.useShareSheetViewModel)
local useUniversalShareSheetViewModel = require(script.Parent.useUniversalShareSheetViewModel)

local duration = game:DefineFastInt("ShareSheetSnackbarAutoDismissSeconds", 5)

local useOverlay = Foundation.Hooks.useOverlay
local useTokens = Foundation.Hooks.useTokens

local function UniversalShareSheetContent(p)
	local shareSheetViewModel = useShareSheetViewModel(p)
	return React.createElement(ShareSheetView, shareSheetViewModel)
end

local function UniversalShareSheetHost()
	local state, onShareSendResultSnackbar = React.useState(nil)
	local overlay = useOverlay()
	local tokens = useTokens()
	local universalShareSheetViewModel = useUniversalShareSheetViewModel()
	local callback = React.useCallback(function()
		onShareSendResultSnackbar(nil)
	end, {})
	React.useEffect(function()
		if state == nil then
			return
		end

		local thread = task.delay(duration, callback)
		return function()
			task.cancel(thread)
		end
	end, { state, callback })
	local action = if state then state.action else nil

	local action2 = if action
		then {
			onActivated = function()
				callback()
				action.onActivated()
				return nil
			end,
			text = action.text,
		}
		else nil

	return React.createElement(React.Fragment, nil, {
		ShareSheet = if universalShareSheetViewModel
			then React.createElement(UniversalShareSheetContent, {
				context = universalShareSheetViewModel.context,
				formatSuccessSnackbarText = universalShareSheetViewModel.formatSuccessSnackbarText,
				isOpen = universalShareSheetViewModel.isOpen,
				messagePlaceholder = universalShareSheetViewModel.messagePlaceholder,
				onCloseWithReason = universalShareSheetViewModel.onCloseWithReason,
				onShareSendResultSnackbar = onShareSendResultSnackbar,
				recipientSource = universalShareSheetViewModel.recipientSource,
				telemetryId = universalShareSheetViewModel.telemetryId,
				url = universalShareSheetViewModel.url,
			})
			else nil,

		ShareSendResultSnackbar = if state and overlay
			then ReactRoblox.createPortal(
				React.createElement(Foundation.Snackbar_DEPRECATED, {
					action = action2,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -tokens.Padding.XLarge),
					testId = "share-sheet-snackbar",
					title = state.title,
					ZIndex = 999,
				}),
				overlay
			)
			else nil,
	})
end

return React.memo(UniversalShareSheetHost)