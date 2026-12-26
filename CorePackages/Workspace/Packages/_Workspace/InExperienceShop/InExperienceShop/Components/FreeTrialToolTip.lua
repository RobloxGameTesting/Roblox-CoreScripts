local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagEnableExperienceShopGlobalIcon = require(InExperienceShop.Flags.FFlagEnableExperienceShopGlobalIcon)
local FFlagEnableNotificationsBuyModalSurface = require(InExperienceShop.Flags.FFlagEnableNotificationsBuyModalSurface)
local FFlagFixFreeTrialTooltipLocalization = require(InExperienceShop.Flags.FFlagFixFreeTrialTooltipLocalization)
local GetShopGlobalIconStore = require(InExperienceShop.Stores.GetShopGlobalIconStore)
local submitFreeTrialTooltips = require(InExperienceShop.submitFreeTrialTooltips)

local EducationalTooltip = Foundation.EducationalTooltip
local OverlayProvider = Foundation.OverlayProvider
local ButtonVariant = Foundation.Enums.ButtonVariant
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local function createShownTooltip(anchorRef, title: string, text: string, onActivated, dismiss)
	return React.createElement(OverlayProvider, nil, {
		Tooltip = React.createElement(EducationalTooltip, {
			anchorRef = anchorRef,
			title = title .. string.rep(" ", 10),
			side = PopoverSide.Bottom,
			align = PopoverAlign.Start,
			isOpen = true,

			actions = {
				{
					text = text,
					variant = ButtonVariant.Emphasis,
					onActivated = onActivated,
					width = UDim.new(1, 0),
				},
			},
			onClose = function()
				dismiss("user")
			end,
			onPressedOutside = function()
				dismiss("user")
			end,
			testId = "trial-available-tooltip",
		}),
	})
end

local function ShownFreeTrialToolTip(data)
	local localization = useLocalization({
		title = data.titleKey,
		actionText = data.actionTextKey,
	})
	return createShownTooltip(
		data.anchorRef,
		localization.title,
		localization.actionText,
		data.onActionActivated,
		data.dismiss
	)
end

local function FreeTrialToolTip(props)
	local signalState = SignalsReact.useSignalState(submitFreeTrialTooltips.getActiveTooltip)

	local current = SignalsReact.useSignalState(function(p)
		if not FFlagEnableExperienceShopGlobalIcon then
			return nil
		end
		return GetShopGlobalIconStore(p).getIconInstance(p)
	end)
	local ref = React.useRef(current)
	ref.current = current

	local flag = signalState ~= nil and signalState.slot == "EducationTooltipOnShopIcon"
	local anchorRef = if flag then ref else props.anchorRef

	local state, setState = React.useState(false)
	React.useEffect(function()
		setState(anchorRef ~= nil and anchorRef.current ~= nil)
	end, { anchorRef, current, props.anchorRef })

	local state2, setState2 = React.useState(false)
	local dismiss = React.useCallback(function(p: string)
		setState2(true)
		submitFreeTrialTooltips.dismiss(p)
	end, {})

	local action = if signalState ~= nil then signalState.action else nil
	local gamePassId = if signalState ~= nil then signalState.gamePassId else nil
	local onActionActivated = React.useCallback(function()
		submitFreeTrialTooltips.reportActivated()
		dismiss("activated")
		if action == "promptGamePassPurchase" and gamePassId ~= nil then
			local initiateShopItemPurchase = require(InExperienceShop.initiateShopItemPurchase)
			initiateShopItemPurchase(
				gamePassId,
				"GamePass",
				nil,
				nil,
				if FFlagEnableNotificationsBuyModalSurface then require(parent.PurchasePromptLite).Enums.ProductPurchaseSurface.Tooltip else nil
			)

			return
		end
		props.onOpenShop()
	end, { dismiss, props.onOpenShop, action, gamePassId })

	local title = ""
	local actionText = ""
	if not FFlagFixFreeTrialTooltipLocalization then
		local title2 = if signalState ~= nil then signalState.title else ""
		local actionText2 = if signalState ~= nil then signalState.actionText else ""
		local localization = useLocalization({
			title = title2,
			actionText = actionText2,
		})
		title = localization.title
		actionText = localization.actionText
	end

	local v = signalState ~= nil and state and not state2

	local v2 = if flag then v and current ~= nil else v and props.visible == true

	local tooltipQueue = props.tooltipQueue
	local current2 = tooltipQueue ~= nil and tooltipQueue.isCurrentTooltip("TRIAL_AVAILABLE_TOOLTIP") == true

	local ref2 = React.useRef(tooltipQueue)
	React.useEffect(function()
		ref2.current = tooltipQueue
	end, { tooltipQueue })

	local delayMs = if signalState ~= nil then signalState.delayMs else 0
	local durationMs = if signalState ~= nil then signalState.durationMs else 0
	React.useEffect(function()
		local current = ref2.current
		if not v2 or current == nil or props.priority == nil then
			return
		end
		current.registerTooltip("TRIAL_AVAILABLE_TOOLTIP", props.priority, delayMs, durationMs)
		return function()
			current.unregisterTooltip("TRIAL_AVAILABLE_TOOLTIP")
		end
	end, { v2, props.priority, delayMs, durationMs })

	local ref3 = React.useRef(false)
	React.useEffect(function()
		if ref3.current and not current2 and v2 then
			dismiss("timeout")
		end
		ref3.current = current2
	end, { current2, v2, dismiss })

	local v3 = v2 == true and current2
	React.useEffect(function()
		if not v3 then
			return
		end
		submitFreeTrialTooltips.reportMounted()
		submitFreeTrialTooltips.reportViewed()
	end, { v3 })

	if not v3 or signalState == nil then
		return nil
	end

	if FFlagFixFreeTrialTooltipLocalization then
		if signalState.title == "" or signalState.actionText == "" then
			return nil
		end
		return React.createElement(ShownFreeTrialToolTip, {
			anchorRef = anchorRef,
			titleKey = signalState.title,
			actionTextKey = signalState.actionText,
			onActionActivated = onActionActivated,
			dismiss = dismiss,
		})
	end
	return createShownTooltip(anchorRef, title, actionText, onActionActivated, dismiss)
end

return React.memo(FreeTrialToolTip)