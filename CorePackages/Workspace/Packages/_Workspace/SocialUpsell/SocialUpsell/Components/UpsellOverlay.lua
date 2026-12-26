local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local AppBlox = require(parent.AppBlox)
local Display = require(parent.Display)
local SignalsReact = require(parent.SignalsReact)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local ReactUtils = require(parent.ReactUtils)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local HttpService = game:GetService("HttpService")
local FFlagEnableAEGIS2CommsFAEUpsell = require(parent.SharedFlags).FFlagEnableAEGIS2CommsFAEUpsell
local FFlagAgeVerificationFocusNav = require(parent.SharedFlags).FFlagAgeVerificationFocusNav

local FocusNavigationUtils = if FFlagAgeVerificationFocusNav then require(parent.FocusNavigationUtils) else nil

local InputHandlers = if FFlagAgeVerificationFocusNav then require(parent.InputHandlers) else nil

local SocialUpsellAnalytics = require(SocialUpsell.Analytics.SocialUpsellAnalytics)
local UpsellEntrySurfaceType = require(SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType)
local UpsellComponent = require(SocialUpsell.Analytics.Enum.UpsellComponent)
local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)
local Constants = require(SocialUpsell.Constants)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local BannerBadge = AppBlox.BannerBadge
local EventTypes = SocialLuaAnalytics.Analytics.Enums.EventTypes
local FIntMaxDaysToShowCountDownLabel = require(SocialUpsell.Flag.FIntMaxDaysToShowCountDownLabel)
local FIntMinDaysToShowCountdownLabel = require(SocialUpsell.Flag.FIntMinDaysToShowCountdownLabel)
local useSocialUpsellOverlayController = require(SocialUpsell.Hooks.useSocialUpsellOverlayController)

local focusNavigationEventNameEnum =
	if FFlagAgeVerificationFocusNav then FocusNavigationUtils.FocusNavigationEventNameEnum else nil

local v = if FFlagAgeVerificationFocusNav
	then {
		[Enum.KeyCode.ButtonB] = focusNavigationEventNameEnum.NavigateBack,
		[Enum.KeyCode.Escape] = focusNavigationEventNameEnum.NavigateBack,
	}
	else nil

local minHeight = Responsive.BreakpointConfig.getMinHeightFor(Responsive.Keys.Medium)

local BadgeVariant = Foundation.Enums.BadgeVariant
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local IconName = Foundation.Enums.IconName
local Text = Foundation.Text
local View = Foundation.View
local Image = Foundation.Image
local useScaledValue = Foundation.Hooks.useScaledValue

local v2 = { isInExperience = true }

local function fn(deadlineUtcTimestamp: number?, localization)
	if not deadlineUtcTimestamp or deadlineUtcTimestamp == 0 then
		return nil
	end

	local now = os.time()
	local timeLeft = deadlineUtcTimestamp - now

	local daysLeft = math.floor(timeLeft / 86400)

	if daysLeft < FIntMinDaysToShowCountdownLabel or daysLeft > FIntMaxDaysToShowCountDownLabel then
		return nil
	end

	if daysLeft < 1 then
		return localization.dayLeft
	end
	return localization.daysLeft:gsub("{(.-)}", { daysLeft = tostring(daysLeft) })
end

local getViewportSize
if FFlagEnableAEGIS2CommsFAEUpsell then
	getViewportSize = Display.GetDisplayStore(false).getViewportSize
end

return function(p)
	local v3 = p or v2
	local socialUpsellOverlayController = useSocialUpsellOverlayController(v3.isInExperience)
	local ref = React.useRef(nil)
	local vector2 = Vector2.new(useScaledValue(320), useScaledValue(180))
	local ref2, v4 = ReactFocusNavigation.useDefaultFocusBehavior()
	local ref3 = React.useRef(nil)
	local composedRef = ReactUtils.useComposedRef(v4, ref3)

	React.useEffect(function()
		if ref3.current then
			local scrollingFrame = ref3.current:FindFirstChildWhichIsA("ScrollingFrame", true)
			if scrollingFrame then
				scrollingFrame.Selectable = false
			end
		end
	end, {})

	local impressionId = React.useMemo(
		function()
			return v3.impressionId or HttpService:GenerateGUID(false)
		end,
		{
			v3.impressionId,
			v3.upsellEntrySurface,
			v3.upsellPurpose,
			v3.upsellEntryComponent,
		}
	)

	local upsellStage = React.useMemo(function()
		return SocialUpsellAnalytics.evaluateUpsellStage(
			v3.upsellEntrySurface,
			UpsellComponent.Modal,
			v3.upsellEntryComponent
		)
	end, { v3.upsellEntrySurface, v3.upsellEntryComponent })

	local localization = useLocalization({
		daysLeft = "Feature.FAE.Label.DaysLeft",
		dayLeft = "Feature.FAE.Label.DayLeft",
	})

	local result = React.useMemo(function()
		if v3.countDownBadge then
			return fn(v3.countDownBadge.deadlineUtcTimestamp, localization)
		end
		return nil
	end, { v3.countDownBadge, localization })

	local text = React.useMemo(function()
		if v3.countDownBadge then
			if v3.countDownBadge.text then
				return v3.countDownBadge.text
			end
			return result
		end

		return nil
	end, { result, v3.countDownBadge })

	local v5 = if FFlagEnableAEGIS2CommsFAEUpsell
		then SignalsReact.useSignalState(getViewportSize)
		else useSelector(function(p)
			return p.ScreenSize
		end)

	local flag = v5.Y >= minHeight

	React.useEffect(
		function()
			if impressionId and ref.current ~= impressionId then
				SocialUpsellAnalytics.logUpsellEvent(EventTypes.SocialUpsellShown, {
					upsellPurpose = v3.upsellPurpose,
					upsellEntrySurface = v3.upsellEntrySurface,
					upsellStage = upsellStage,
					upsellImpressionId = impressionId,
					upsellComponent = UpsellComponent.Modal,
					upsellEntryComponent = v3.upsellEntryComponent,
				})

				ref.current = impressionId
			end
		end,
		{
			v3.upsellEntrySurface,
			v3.upsellPurpose,
			impressionId,
			upsellStage,
			v3.upsellEntryComponent,
		}
	)

	local callback = React.useCallback(
		function(btn: string)
			SocialUpsellAnalytics.logUpsellEvent(EventTypes.SocialUpsellButtonClick, {
				upsellPurpose = v3.upsellPurpose,
				upsellEntrySurface = v3.upsellEntrySurface,
				upsellStage = upsellStage,
				upsellImpressionId = impressionId,
				upsellComponent = UpsellComponent.Modal,
				btn = btn,
				upsellEntryComponent = v3.upsellEntryComponent,
			})
		end,
		{
			v3.upsellEntrySurface,
			v3.upsellPurpose,
			impressionId,
			upsellStage,
			v3.upsellEntryComponent,
		}
	)

	local onActivated = React.useCallback(
		function()
			callback(Constants.UPSELL_OVERLAY_BUTTON_ACTION.Primary)
			v3.primaryAction.onActivated()
		end,
		{
			v3.primaryAction,
			callback,
		}
	)

	local onClose = React.useCallback(
		function()
			callback(Constants.UPSELL_OVERLAY_BUTTON_ACTION.Dismiss)
			socialUpsellOverlayController.closeSocialOverlay()
			if v3.onClose then
				v3.onClose()
			end
		end,
		{
			callback,
			v3.onClose,
			socialUpsellOverlayController.closeSocialOverlay,
		}
	)

	local ref4 = v4
	if FFlagAgeVerificationFocusNav then
		local result2 = React.useMemo(function()
			return InputHandlers.onRelease(function(object)
				onClose()
				object:cancel()
			end)
		end, { onClose })
		local eventMap = ReactFocusNavigation.useEventMap(v)
		local eventHandler = ReactFocusNavigation.useEventHandler(
			focusNavigationEventNameEnum.NavigateBack,
			result2,
			nil,
			eventMap
		)
		ref4 = ReactUtils.useComposedRef(v4, eventHandler)
	end

	local actions = React.useMemo(
		function()
			local list = {}
			table.insert(list, {
				text = v3.primaryAction.text,
				variant = ButtonVariant.Emphasis,
				onActivated = onActivated,
				ref = ref2,
			})

			return list
		end,
		{
			onActivated,
			v3.primaryAction,
			ref2,
		}
	)

	local dialog = React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		hasBackdrop = true,
		closeOnClickOutside = true,
		onClose = onClose,
		ref = if FFlagAgeVerificationFocusNav then ref3 else composedRef,
	}, {
		DialogContent = React.createElement(Dialog.Content, {}, {
			Content = React.createElement(
				View,
				{ tag = "col auto-y size-full-0 gap-medium padding-top-xlarge", LayoutOrder = 1 },
				{
					Image = if v3.imageId and flag
						then React.createElement(Image, {
							tag = "size-full-full self-center content-emphasis",
							Image = v3.imageId,
							aspectRatio = 16 / 9,
							sizeConstraint = { MaxSize = vector2 },
						})
						else nil,

					Badge = if text
						then React.createElement(BannerBadge, {
							LayoutOrder = 1,
							icon = {
								variant = Foundation.Enums.IconVariant.Filled,
								position = Foundation.Enums.IconPosition.Left,
								name = IconName.Clock,
							},
							text = text,
							variant = BadgeVariant.Neutral,
						})
						else nil,

					TextContainer = React.createElement(
						View,
						{
							tag = "col gap-medium size-full-0 auto-y padding-right-xxlarge padding-bottom-xsmall",
							LayoutOrder = 2,
						},
						{
							Title = if v3.title
								then React.createElement(
									View,
									{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
									{
										TitleText = React.createElement(Text, {
											Text = v3.title,
											tag = "size-full-0 auto-y content-emphasis text-wrap text-align-x-left text-heading-medium",
										}),
									}
								)
								else nil,

							BodyText = if v3.bodyText
								then React.createElement(Text, {
									tag = "size-full-0 auto-y text-wrap text-align-x-left text-body-medium",
									Text = v3.bodyText,
									LayoutOrder = 3,
								})
								else nil,
						}
					),
				}
			),
		}),

		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = if text then 3 else 4,
			actions = actions,
		}),
	})

	if FFlagAgeVerificationFocusNav then
		return React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ref = ref4,
		}, { Dialog = dialog })
	end

	return dialog
end