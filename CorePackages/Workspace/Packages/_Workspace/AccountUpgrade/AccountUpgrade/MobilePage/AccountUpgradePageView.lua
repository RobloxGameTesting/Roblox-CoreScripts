local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local FullscreenPageWithSafeArea = require(parent.AppBlox).FullscreenPageWithSafeArea
local legalTextWithLinks = require(parent.AuthCommon).Components.LegalTextWithLinks

local AccountUpgradeFields = require(AccountUpgrade.Components.AccountUpgradeFields)
local AccountUpgradeFieldError = require(AccountUpgrade.Components.AccountUpgradeFieldError)
local CloseConfirmationDialog = require(AccountUpgrade.Components.CloseConfirmationDialog)
local MarketingConsentCheckbox = require(AccountUpgrade.Components.MarketingConsentCheckbox)
local AccountUpgradeField = require(AccountUpgrade.AccountUpgradeField)
local FFlagAccountUpgradeOAuthDialogFitsContent = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthDialogFitsContent)
local FFlagAccountUpgradeOAuthTelemetry = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthTelemetry)
local BirthdaySheet = require(script.Parent.BirthdaySheet)
local FFlagAccountUpgradeFullPageInOverlay = require(script.Parent.FFlagAccountUpgradeFullPageInOverlay)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local ScrollView = Foundation.ScrollView
local HeaderBar = Foundation.HeaderBar

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local IconName = Foundation.Enums.IconName
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function noop() end

local function sinkPress() end

local function OverlayPageLayer(props)
	return ReactRoblox.createPortal(
		React.createElement(
			View,
			{ tag = "size-full", ZIndex = 100, testId = "AccountUpgradePageLayer" },
			{
				Background = React.createElement(View, {
					tag = "position-center-center anchor-center-center bg-surface-0",
					Size = UDim2.fromScale(2, 2),
					ZIndex = 1,
					stateLayer = { affordance = StateLayerAffordance.None },
					selection = { Selectable = false },
					onActivated = sinkPress,
					testId = "AccountUpgradePageBackground",
				}),
				Content = React.createElement(
					View,
					{ tag = "size-full", ZIndex = 2 },
					props.children
				),
			}
		),
		props.overlay
	)
end

local function AccountUpgradePageView(props)
	local tokens = Foundation.Hooks.useTokens()

	local isDisabled = not props.isSaveEnabled and not props.isSubmitting
	local onClose = props.onClose
	local onSignOut = props.onSignOut
	local isFocus = useLastInputMode() == "Focus"
	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					if onClose then
						onClose()
					end
					object:cancel()
				end),
			},
		}
	end, { onClose })

	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isFocusable = not (props.isBirthdayPickerOpen or props.isCloseConfirmationOpen),
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	local overlay
	if FFlagAccountUpgradeFullPageInOverlay then
		overlay = Foundation.Hooks.useOverlay()
	end

	local v = FullscreenPageWithSafeArea

	local props2 = {
		includeStatusBar = true,
		BackgroundTransparency = 0,
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
	}
	if overlay ~= nil then
		v = OverlayPageLayer
		props2 = { overlay = overlay }
	end

	return React.createElement(v, props2, {
		Page = React.createElement(View, {
			ref = ref,
			tag = "col size-full bg-surface-0",
			selectionGroup = {
				SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
				SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
				SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
				SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			},
			testId = "AccountUpgradePage",
		}, {
			Header = React.createElement(HeaderBar.Root, {
				LayoutOrder = 1,
				testId = "AccountUpgradePageHeader",
			}, {
				Leading = React.createElement(HeaderBar.Leading),
				Content = React.createElement(HeaderBar.Content, nil, {
					Title = React.createElement(Text, {
						Text = props.titleText,
						tag = "auto-xy text-heading-medium content-emphasis",
						testId = "AccountUpgradePageTitle",
					}),
				}),
				Trailing = React.createElement(HeaderBar.Trailing, nil, {
					Actions = if onClose and not isFocus
						then React.createElement(HeaderBar.Actions, {
							actions = {
								{
									id = "close",
									icon = IconName.X,
									onActivated = onClose,
								},
							},
						})
						else nil,
				}),
			}),

			Scroll = React.createElement(ScrollView, {
				tag = "fill size-full-0",
				LayoutOrder = 2,
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromScale(1, 0),
					ScrollingDirection = Enum.ScrollingDirection.Y,
					scrollBarVisibility = ScrollBarVisibility.Auto,
				},
				testId = "AccountUpgradePageScroll",
			}, {
				Content = React.createElement(
					View,
					{ tag = "col gap-xxlarge size-full-0 auto-y padding-x-large padding-y-medium" },
					{
						Subtitle = React.createElement(Text, {
							Text = props.subtitleText,
							tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
							LayoutOrder = 1,
							testId = "AccountUpgradeSubtitle",
						}),
						Fields = React.createElement(AccountUpgradeFields, {
							form = props,
							size = InputSize.Large,
							boldLabels = true,
							LayoutOrder = 2,
						}),
						MarketingConsent = if props.marketingConsentText ~= nil
							then React.createElement(MarketingConsentCheckbox, {
								text = props.marketingConsentText,
								isChecked = props.isMarketingConsentChecked == true,
								isDisabled = props.isSubmitting or props.isMarketingConsentDisabled == true,
								onToggled = props.onMarketingConsentToggled or noop,

								size = InputSize.Small,
								smallGap = true,
								LayoutOrder = 3,
							})
							else nil,

						Actions = React.createElement(
							View,
							{
								tag = "col gap-small size-full-0 auto-y",
								LayoutOrder = 4,
								testId = "AccountUpgradePageActions",
							},
							{
								Save = React.createElement(Button, {
									text = props.saveText,
									variant = if isDisabled then ButtonVariant.Standard else ButtonVariant.Emphasis,
									size = InputSize.Large,
									width = UDim.new(1, 0),
									onActivated = props.onSaveActivated,
									isDisabled = isDisabled,
									isLoading = props.isSubmitting,
									LayoutOrder = 1,
									testId = "AccountUpgradePageSaveButton",
								}),
								Error = React.createElement(AccountUpgradeFieldError, {
									text = props.submitError,
									LayoutOrder = 2,
									testId = "AccountUpgradeSubmitError",
								}),
								LegalText = if FFlagAccountUpgradeOAuthDialogFitsContent and props.legalText
									then React.createElement(legalTextWithLinks, {
										text = props.legalText,
										onLinkActivated = props.onLegalLinkActivated,
										LayoutOrder = 3,
										testId = "AccountUpgradeLegalText",
									})
									else nil,
							}
						),
					}
				),
			}),

			BirthdayPicker = if props.fieldStates[AccountUpgradeField.Birthday] ~= nil
				then React.createElement(BirthdaySheet, {
					isOpen = props.isBirthdayPickerOpen,
					birthday = props.birthday,
					onClose = props.onBirthdayPickerClosed,
					onConfirm = props.onBirthdayConfirmed,
					onAllPicked = if FFlagAccountUpgradeOAuthTelemetry then props.onBirthdayPickerAllPicked else nil,
				})
				else nil,

			CloseConfirmation = if props.isCloseConfirmationOpen and onSignOut
				then React.createElement(CloseConfirmationDialog, {
					onBack = props.onCloseConfirmationBack,
					onSignOut = onSignOut,
				})
				else nil,
		}),
	})
end

return AccountUpgradePageView