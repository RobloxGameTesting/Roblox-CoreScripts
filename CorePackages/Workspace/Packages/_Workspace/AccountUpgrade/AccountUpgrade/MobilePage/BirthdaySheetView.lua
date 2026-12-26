local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)
local AuthSignup = require(parent.AuthSignup)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)

local AccountUpgradeDialogActions = require(AccountUpgrade.SuccessModal.AccountUpgradeDialogActions)

local BirthdayPicker = AuthSignup.Components.BirthdayPicker
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local View = Foundation.View
local Text = Foundation.Text
local IconButton = Foundation.IconButton
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function BirthdaySheetView(props)
	local tokens = Foundation.Hooks.useTokens()
	local overlay = Foundation.Hooks.useOverlay()
	local large = tokens.Radius.Large
	local backdrop = tokens.Color.Common.Backdrop
	local slideProgress = props.slideProgress
	local isCentered = props.isCentered
	local onDismiss = props.onDismiss

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onDismiss()
					object:cancel()
				end),
			},
		}
	end, { onDismiss })

	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	local element = React.createElement(View, {
		ref = ref,
		tag = "size-full",
		ZIndex = 200,
		selectionGroup = {
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
		},
		testId = "account-upgrade-birthday-sheet",
	}, {
		Backdrop = React.createElement(View, {
			tag = "position-center-center anchor-center-center",
			Size = UDim2.fromScale(2, 2),

			backgroundStyle = slideProgress:map(function(value: number)
				return {
					Color3 = backdrop.Color3,
					Transparency = math.lerp(1, backdrop.Transparency, value),
				}
			end),
			stateLayer = { affordance = StateLayerAffordance.None },
			onActivated = props.onDismiss,
			testId = "account-upgrade-birthday-sheet--backdrop",
		}),

		Panel = React.createElement(View, {
			tag = "col gap-medium size-full-0 auto-y radius-large bg-surface-100",
			AnchorPoint = slideProgress:map(function(value: number)
				return Vector2.new(0.5, if isCentered then 0.5 else value)
			end),
			Position = slideProgress:map(function(value: number): UDim2
				if isCentered then
					return UDim2.fromScale(0.5, 1.5 - value)
				end
				return UDim2.new(0.5, 0, 1, large * value)
			end),
			ZIndex = 2,
			padding = {
				top = UDim.new(0, tokens.Padding.Large),
				left = UDim.new(0, tokens.Padding.Large),
				right = UDim.new(0, tokens.Padding.Large),
				bottom = UDim.new(0, if isCentered then tokens.Padding.Large else large + tokens.Padding.Large),
			},
			stateLayer = { affordance = StateLayerAffordance.None },

			onActivated = function() end,
			testId = "account-upgrade-birthday-sheet--panel",
		}, {
			SizeConstraint = if isCentered
				then React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(540, math.huge),
				})
				else nil,

			Header = React.createElement(
				View,
				{ tag = "row align-y-center gap-small size-full-0 auto-y", LayoutOrder = 1 },
				{
					Title = React.createElement(Text, {
						Text = props.titleText,
						tag = "fill auto-y text-heading-small text-align-x-left content-emphasis",
						LayoutOrder = 1,
					}),
					Close = React.createElement(IconButton, {
						icon = IconName.X,
						size = InputSize.Medium,
						onActivated = props.onDismiss,
						LayoutOrder = 2,
						testId = "account-upgrade-birthday-sheet--close",
					}),
				}
			),
			Picker = React.createElement(
				View,
				{ tag = "col size-full-0 auto-y", LayoutOrder = 2 },
				{
					Wheels = React.createElement(BirthdayPicker, {
						layoutOrder = 1,
						minAgeAllowed = props.minAgeAllowed,
						requireManualSelection = props.requireManualSelection,
						updateBirthday = props.updateBirthday,
						initialMonth = props.initialMonth,
						initialDay = props.initialDay,
						initialYear = props.initialYear,
					}),
				}
			),
			AgeSummary = if props.ageSummaryText
				then React.createElement(Text, {
					Text = props.ageSummaryText,
					tag = "size-full-0 auto-y text-label-medium text-wrap text-align-x-center content-default",
					LayoutOrder = 3,
					testId = "account-upgrade-birthday-sheet--age-summary",
				})
				else nil,

			Actions = React.createElement(AccountUpgradeDialogActions, {
				LayoutOrder = 4,
				testId = "account-upgrade-birthday-sheet-actions",
				buttons = {
					{
						text = props.confirmText,
						variant = ButtonVariant.Emphasis,
						onActivated = props.onConfirmActivated,
						isDisabled = not props.isConfirmEnabled,
					},
				},
			}),
		}),
	})

	if overlay == nil then
		return element
	end
	return ReactRoblox.createPortal(element, overlay)
end

return BirthdaySheetView