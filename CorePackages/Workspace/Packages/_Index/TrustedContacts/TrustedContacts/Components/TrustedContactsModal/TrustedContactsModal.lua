local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusOnMount = FocusNavigationUtils.useFocusOnMount
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useMostRecentOrDefaultFocusBehavior = ReactFocusNavigation.useMostRecentOrDefaultFocusBehavior

local Responsive = require(parent.Responsive)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local Text = Foundation.Text
local Button = Foundation.Button
local View = Foundation.View
local Sheet = Foundation.Sheet
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior

local SocialMetadataSection = require(TrustedContacts.Components.SocialMetadataSection)
local defineFastInt = game:DefineFastInt("TCMountMinLoadingTimeMs", 0)
local FFlagTCLearnMoreLink = require(TrustedContacts.Flags.FFlagTCLearnMoreLink)

local FFlagTrustedContactsModalFixFocusNavigation = require(TrustedContacts.Flags.FFlagTrustedContactsModalFixFocusNavigation)
local FFlagTrustedContactsSheetFocusNavigation = require(TrustedContacts.Flags.FFlagTrustedContactsSheetFocusNavigation)

local useModalButtonActions = require(script.Parent.useModalButtonActions)

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function TrustedContactsModal(props)
	local isVerticallyConstrained = props.isVerticallyConstrained
	local orientation = Responsive.useOrientation()
	local onCloseModal = props.onCloseModal

	local eventHandlers = if FFlagTrustedContactsModalFixFocusNavigation
		then React.useMemo(function()
			local byNavigateBack = {}
			byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onCloseModal()
					object:cancel()
				end),
			}
			return byNavigateBack
		end, { onCloseModal })
		else nil
	local isFocusable = FFlagTrustedContactsSheetFocusNavigation and FFlagTrustedContactsModalFixFocusNavigation
	local mostRecentOrDefaultFocusBehavior, v
	if FFlagTrustedContactsSheetFocusNavigation then
		local focusRoot = useFocusRoot({
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			eventMap = eventMap,
			eventHandlers = eventHandlers,
			isAutoFocusRoot = true,
			isFocusable = isFocusable,
			shouldRestoreFocus = false,
		})
		mostRecentOrDefaultFocusBehavior, v = useMostRecentOrDefaultFocusBehavior(focusRoot)
	end

	local ref
	if FFlagTrustedContactsModalFixFocusNavigation then
		ref = useFocusOnMount(if isFocusable then mostRecentOrDefaultFocusBehavior else nil)
	end

	local isDefaultKey = orientation == Responsive.DefaultKey
	local state, setState = React.useState(isDefaultKey)
	local ref2 = React.useRef(os.clock())
	React.useEffect(function()
		if not isDefaultKey then
			local elapsed = os.clock() - ref2.current
			local duration = defineFastInt / 1000

			if elapsed < duration then
				delay(duration - elapsed, function()
					setState(false)
				end)
			else
				setState(false)
			end
		end
	end, { isDefaultKey, setState })

	if state then
		return React.createElement(Loading, {
			size = IconSize.Large,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
		})
	end

	local modalButtonAction = props.modalButtonActions and props.modalButtonActions[1] or nil
	local modalButtonAction2 = props.modalButtonActions and props.modalButtonActions[2] or nil

	local modal = React.createElement(Sheet.Root, {
		onClose = props.onCloseModal,
		preferCenterSheet = true,
		ref = if isFocusable then v else nil,
	}, {
		Header = React.createElement(Sheet.Header, nil, {
			Title = React.createElement(Text, {
				tag = "auto-xy text-heading-small text-align-x-left content-default",
				Text = props.headerText,
			}),
		}),
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				TextIntro = if FFlagTCLearnMoreLink
					then React.createElement(
						View,
						{ LayoutOrder = 1, tag = "col gap-small size-full-0 auto-y" },
						{
							Text = React.createElement(Text, {
								LayoutOrder = 1,
								tag = "size-full-0 auto-y text-wrap text-align-x-left",
								Text = props.descriptionText,
							}),
							LearnMore = React.createElement(Text, {
								LayoutOrder = 2,
								tag = "size-0 auto-xy text-wrap text-align-x-left",
								Text = `<u>{props.learnMoreText}</u>`,
								onActivated = props.onLearnMoreClick,
								RichText = true,
							}),
						}
					)
					else React.createElement(Text, {
						LayoutOrder = 1,
						tag = "size-full-0 auto-y text-wrap text-align-x-left",
						Text = props.descriptionText,
					}),
				Insights = React.createElement(SocialMetadataSection, {
					userId = props.userId,
					layoutOrder = 2,
					isVerticallyConstrained = isVerticallyConstrained,
				}),
			}
		),
		Actions = if modalButtonAction or modalButtonAction2
			then React.createElement(Sheet.Actions, nil, {
				First = modalButtonAction and React.createElement(Button, {
					LayoutOrder = 1,
					text = modalButtonAction.text or "",
					onActivated = modalButtonAction.onActivated,
					icon = modalButtonAction.icon,
					isLoading = modalButtonAction.isLoading,
					variant = ButtonVariant.Emphasis,
					fillBehavior = FillBehavior.Fill,
					width = UDim.new(1, 0),
					ref = ref,
					isDisabled = modalButtonAction.isDisabled,
				}) or nil,
				Second = modalButtonAction2 and React.createElement(Button, {
					LayoutOrder = 2,
					text = modalButtonAction2.text or "",
					onActivated = modalButtonAction2.onActivated,
					icon = modalButtonAction2.icon,
					isLoading = modalButtonAction2.isLoading,
					variant = ButtonVariant.Standard,
					fillBehavior = FillBehavior.Fill,
					width = UDim.new(1, 0),
					isDisabled = modalButtonAction2.isDisabled,
				}) or nil,
			})
			else nil,
	})

	if isFocusable then
		return modal
	end

	if FFlagTrustedContactsModalFixFocusNavigation then
		return React.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			isAutoFocusRoot = true,
			isIsolated = true,
			eventHandlers = eventHandlers,
		}, { Modal = modal })
	end

	return modal
end

return TrustedContactsModal