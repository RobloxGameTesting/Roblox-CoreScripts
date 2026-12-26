local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local React = require(parent.React)

local AppLinking = require(parent.RoactServiceTags).AppLinking
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useLocalization = require(parent.Localization).Hooks.useLocalization

local UIBlox = require(parent.UIBlox)
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images

local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local AuthAnalytics = require(parent.AuthAnalytics)
local authButtonClick = AuthAnalytics.Events.authButtonClick

local FFlagAgeVerificationFocusNav = require(parent.SharedFlags).FFlagAgeVerificationFocusNav

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useDefaultFocusBehavior = ReactFocusNavigation.useDefaultFocusBehavior

local FocusNavigationUtils = if FFlagAgeVerificationFocusNav then require(parent.FocusNavigationUtils) else nil

local InputHandlers = if FFlagAgeVerificationFocusNav then require(parent.InputHandlers) else nil

local focusNavigableSurfaceIdentifierEnum =
	if FFlagAgeVerificationFocusNav then FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum else nil

local focusNavigationEventNameEnum =
	if FFlagAgeVerificationFocusNav then FocusNavigationUtils.FocusNavigationEventNameEnum else nil

local useFocusRoot = if FFlagAgeVerificationFocusNav then FocusNavigationUtils.useFocusRoot else nil

local eventMap = if FFlagAgeVerificationFocusNav
	then {
		[Enum.KeyCode.ButtonB] = focusNavigationEventNameEnum.NavigateBack,
		[Enum.KeyCode.Escape] = focusNavigationEventNameEnum.NavigateBack,
	}
	else nil

local function FAEDirectLinkUpsell(props)
	local webLink = props.webLink
	local onCancel = props.onCancel
	local sessionId = props.sessionId
	local entryPointEventCtx = props.entryPointEventCtx

	local screenSize = useScreenSize()
	local tokens = useTokens()
	local roactService = useRoactService(AppLinking)

	local localization = useLocalization({
		title = "Amp.FAEUpsell.Modal.ExternalLink.Title",
		bodyText = "Amp.FAEUpsell.Modal.ExternalLink.Text",
		startBtn = "Amp.FAEUpsell.Modal.ExternalLink.ButtonStart",
		cancelBtn = "Amp.FAEUpsell.Modal.ExternalLink.ButtonCancel",
	})

	local onActivated = React.useCallback(function()
		authButtonClick(entryPointEventCtx, "startFaeNonNative", sessionId)
		roactService:openURL(webLink)
	end, { roactService, webLink, sessionId, entryPointEventCtx })

	local callback = React.useCallback(function()
		authButtonClick(entryPointEventCtx, "cancelFaeNonNative", sessionId)
		onCancel()
	end, { onCancel, sessionId, entryPointEventCtx })

	local ref, defaultFocusBehavior
	if FFlagAgeVerificationFocusNav then
		local eventHandlers = React.useMemo(function()
			return {
				[focusNavigationEventNameEnum.NavigateBack] = {
					handler = InputHandlers.onRelease(function(object)
						callback()
						object:cancel()
					end),
				},
			}
		end, { callback })

		local focusRoot = useFocusRoot({
			surfaceIdentifier = focusNavigableSurfaceIdentifierEnum.PopUp,
			shouldRestoreFocus = false,
			eventMap = eventMap,
			eventHandlers = eventHandlers,
		})
		defaultFocusBehavior, ref = useDefaultFocusBehavior(focusRoot)
	end

	local modal = React.createElement(PartialPageModal, {
		title = localization.title,
		screenSize = screenSize,
		onCloseClicked = callback,
		buttonStackProps = {
			forcedFillDirection = Enum.FillDirection.Vertical,
			disableGamepadRefs = if FFlagAgeVerificationFocusNav then true else nil,
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = callback,
						text = localization.cancelBtn,
					},
				},
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						icon = Images["icons/navigation/externallink_medium"],
						onActivated = onActivated,
						text = localization.startBtn,
						buttonRef = if FFlagAgeVerificationFocusNav then defaultFocusBehavior else nil,
					},
				},
			},
		},
	}, {
		ViewFrame = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			OuterPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, tokens.Padding.XXLarge),
				PaddingBottom = UDim.new(0, tokens.Padding.XXLarge),
			}),
			BodyText = React.createElement(Text, {
				tag = "auto-y grow size-full-0 text-align-x-left text-wrap",
				Text = localization.bodyText,
				LayoutOrder = 1,
			}),
		}),
	})

	if FFlagAgeVerificationFocusNav then
		return React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			SelectionGroup = true,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			ref = ref,
		}, { Modal = modal })
	end

	return modal
end

return FAEDirectLinkUpsell