local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AXPartialPageModal = require(AvatarExperienceCommon.Components.AXPartialPageModal.AXPartialPageModal)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusOnMountEffect = require(AvatarExperienceCommon.Hooks.useFocusOnMountEffect)

local navigateBacks = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function EnhancedAvatarHeadsFtuxPrompt(props)
	local navigation = useNavigation()
	local localization = useLocalization({
		confirmButtonText = "Feature.Avatar.Action.GotIt",
		enhancedAvatarHeadsTitle = "Feature.Avatar.Title.EnhancedAvatarHeads",
		enhancedAvatarHeadsMessage = "Feature.Avatar.Message.EnhancedAvatarHeads",
	})

	local params = navigation.state.params or {}
	local onConfirm = props.onConfirm or params.onConfirm

	local callback = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local callback2 = React.useCallback(function()
		callback()
		if onConfirm then
			onConfirm()
		end
	end, { onConfirm, callback })

	local visible, setVisible = React.useState(false)
	local ref = React.useRef(nil)

	local eventMap = ReactFocusNavigation.useEventMap(navigateBacks, ref)
	local result = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(p)
					p.cancelled = true
					callback2()
				end),
			},
		}
	end, { callback2 })
	ReactFocusNavigation.useEventHandlerMap(result, eventMap)

	React.useEffect(function()
		setVisible(true)
	end, {})

	useFocusOnMountEffect(ref, 0.15)

	local children = {
		ViewFrame = React.createElement(
			View,
			{ tag = "col align-x-left align-y-top size-full-0 auto-y padding-bottom-xxlarge" },
			{
				PromptBodyTitle = React.createElement(Text, {
					tag = "auto-xy padding-bottom-small padding-top-medium text-heading-small text-wrap text-align-x-left",
					Text = localization.enhancedAvatarHeadsTitle,
					LayoutOrder = 1,
				}),
				PromptBodyText = React.createElement(Text, {
					tag = "auto-xy text-body-large text-wrap text-align-x-left",
					Text = localization.enhancedAvatarHeadsMessage,
					LayoutOrder = 2,
				}),
			}
		),
	}

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ref = ref,
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	}, {
		Modal = React.createElement(
			AXPartialPageModal,
			{
				visible = visible,
				onBackgroundPress = callback2,
				buttonStackProps = {
					rowLayout = false,
					buttons = {
						{
							props = {
								onActivated = callback2,
								text = localization.confirmButtonText,
								variant = ButtonVariant.Emphasis,
								size = InputSize.Medium,
							},
						},
					},
				},
			},
			children
		),
	})
end

return EnhancedAvatarHeadsFtuxPrompt