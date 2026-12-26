local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local View = Foundation.View
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local Provider = FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider

local TopBarChip = require(InExperienceShop.Components.TopBarChip)
local submitFreeTrialTopBarChip = require(InExperienceShop.submitFreeTrialTopBarChip)
local FFlagEnableFreeTrialChipReveal = require(InExperienceShop.Flags.FFlagEnableFreeTrialChipReveal)
local FFlagFreeTrialChipBuyAnimation = require(InExperienceShop.Flags.FFlagFreeTrialChipBuyAnimation)
local getCloseButtonPosition = require(script.Parent.getCloseButtonPosition)
local useFreeTrialChipDismiss = require(script.Parent.useFreeTrialChipDismiss)

local useFreeTrialChipReveal =
	if FFlagEnableFreeTrialChipReveal then require(script.Parent.useFreeTrialChipReveal) else nil

game:DefineFastInt("FreeTrialChipTopBarRightPadding", 100)

local function readHostShown(hostVisible) -- 1 equivalent call inferred from this helper
	if typeof(hostVisible) == "boolean" then
		return hostVisible
	end
	if hostVisible == nil then
		return true
	end
	return hostVisible:getValue()
end

local function assignRef(focusRoot, current) -- 1 equivalent call inferred from this helper
	if type(focusRoot) == "function" then
		focusRoot(current)
	elseif focusRoot ~= nil then
		focusRoot.current = current
	end
end

local function FreeTrialChipRevealFrame(props)
	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = false,
	})
	local ref = React.useCallback(function(current)
		props.revealRef.current = current
		assignRef(focusRoot, current) -- inferred equivalent call
	end, { props.revealRef, focusRoot })

	local maxWidth = props.maxWidth
	return React.createElement("Frame", {
		AutomaticSize = if maxWidth ~= nil then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		ClipsDescendants = maxWidth ~= nil,

		Position = UDim2.fromScale(1, 0),
		ref = ref,
		Size = if maxWidth ~= nil then UDim2.fromOffset(maxWidth, 0) else UDim2.fromScale(0, 0),

		Visible = props.hostShown,
		ZIndex = 100,
	}, { Chip = props.chip })
end

local function FreeTrialChipRevealPortal(props)
	local focusNavigationService = React.useMemo(function()
		return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end, {})

	React.useEffect(function()
		return function()
			focusNavigationService:teardown()
		end
	end, { focusNavigationService })

	return React.createElement(
		ReactFocusNavigation.FocusNavigationContext.Provider,
		{ value = focusNavigationService },
		{
			Registry = React.createElement(Provider, nil, {
				Reveal = ReactRoblox.createPortal({
					FreeTrialChipReveal = React.createElement(FreeTrialChipRevealFrame, {
						revealRef = props.revealRef,
						chip = props.chip,
						maxWidth = props.maxWidth,
						hostShown = props.hostShown,
					}),
				}, props.revealLayer),
			}),
		}
	)
end

local function FreeTrialTopBarSlot(props)
	local isVisible = SignalsReact.useSignalState(
		if FFlagFreeTrialChipBuyAnimation then submitFreeTrialTopBarChip.isPresented else submitFreeTrialTopBarChip.isShowing
	)
	local signalState = SignalsReact.useSignalState(submitFreeTrialTopBarChip.image)
	local signalState2 = SignalsReact.useSignalState(submitFreeTrialTopBarChip.textKey)
	local signalState3 = SignalsReact.useSignalState(submitFreeTrialTopBarChip.isEmphasis)
	local isEmphasis = if props.isEmphasis ~= nil then props.isEmphasis else signalState3
	local localization = useLocalization({ label = signalState2 })
	local hostVisible = props.hostVisible
	local state, setState = React.useState(readHostShown(hostVisible))

	local ref = React.useRef(hostVisible)
	ref.current = hostVisible

	React.useEffect(function()
		if typeof(hostVisible) == "boolean" or hostVisible == nil then
			setState(readHostShown(hostVisible))
			return function() end
		end
		local function applyVisible(flag: boolean) -- 1 equivalent call inferred from this helper
			setState(flag)
		end
		applyVisible(hostVisible:getValue()) -- inferred equivalent call
		return React.__subscribeToBinding(hostVisible, applyVisible)
	end, { hostVisible })
	local ref2 = React.useRef(nil)

	local signalState4
	if FFlagFreeTrialChipBuyAnimation then
		signalState4 = SignalsReact.useSignalState(submitFreeTrialTopBarChip.handle)
	end

	local freeTrialChipReveal = if FFlagEnableFreeTrialChipReveal
		then useFreeTrialChipReveal(isVisible, if FFlagFreeTrialChipBuyAnimation then signalState4 else nil)
		else nil

	local freeTrialChipDismiss = useFreeTrialChipDismiss({
		isVisible = isVisible,
		isSettled = not FFlagEnableFreeTrialChipReveal or freeTrialChipReveal == nil or freeTrialChipReveal.isSettled,
		revealLayer = if FFlagEnableFreeTrialChipReveal and freeTrialChipReveal ~= nil
			then freeTrialChipReveal.revealLayer
			else nil,
		chipRef = ref2,
	})
	local image = signalState or ""

	local freeTrialChipTopBarRightPadding = game:GetFastInt("FreeTrialChipTopBarRightPadding")
	local maxWidth = props.maxWidth

	local state2, setState2 = React.useState(0)
	local ref3 = React.useRef(0)
	local ref4 = React.useRef(signalState2)
	local ref5 = React.useRef(freeTrialChipTopBarRightPadding)
	if ref4.current ~= signalState2 or ref5.current ~= freeTrialChipTopBarRightPadding then
		ref4.current = signalState2
		ref5.current = freeTrialChipTopBarRightPadding
		if ref3.current ~= 0 then
			ref3.current = 0
			setState2(0)
		end
	end
	local function onSlotAbsoluteSizeChanged(current)
		if maxWidth == nil then
			return
		end
		if freeTrialChipReveal ~= nil then
			if FFlagFreeTrialChipBuyAnimation and not freeTrialChipReveal.revealSizeIsOwnRef.current then
				return
			end
			local placeholderRefCurrent = freeTrialChipReveal.placeholderRef.current

			local absoluteSize = if placeholderRefCurrent ~= nil then placeholderRefCurrent.AbsoluteSize else nil
			if absoluteSize ~= nil and (absoluteSize.X <= 0 or absoluteSize.Y <= 0) then
				return
			end
		end
		local x = current.AbsoluteSize.X
		local refCurrent = ref3.current
		if x <= 0 or x == refCurrent then
			return
		end
		if refCurrent > 0 and x < refCurrent and x <= maxWidth then
			return
		end
		ref3.current = x
		setState2(x)
	end

	React.useEffect(function()
		submitFreeTrialTopBarChip()
	end, { submitFreeTrialTopBarChip })
	local function reportMountedAndViewed()
		if not isVisible then
			return
		end
		submitFreeTrialTopBarChip.reportMounted()

		if state and readHostShown(ref.current) then -- inferred equivalent call
			submitFreeTrialTopBarChip.reportViewed()
		end
	end
	if FFlagFreeTrialChipBuyAnimation then
		React.useEffect(reportMountedAndViewed, { isVisible, signalState2, signalState4, state })
	else
		React.useEffect(reportMountedAndViewed, { isVisible, signalState2, state })
	end

	if FFlagFreeTrialChipBuyAnimation then
		local isSettled = if FFlagEnableFreeTrialChipReveal and freeTrialChipReveal ~= nil
			then freeTrialChipReveal.isSettled
			else false
		local sampleOnSettleRef = if freeTrialChipReveal ~= nil then freeTrialChipReveal.sampleOnSettleRef else nil
		local slotRef = if freeTrialChipReveal ~= nil then freeTrialChipReveal.slotRef else nil
		React.useLayoutEffect(function()
			if not isSettled or maxWidth == nil or sampleOnSettleRef == nil or not sampleOnSettleRef.current then
				return
			end
			sampleOnSettleRef.current = false
			if ref3.current ~= 0 or slotRef == nil then
				return
			end
			local current = slotRef.current
			if current ~= nil then
				onSlotAbsoluteSizeChanged(current)
			end
		end, { isSettled, maxWidth, sampleOnSettleRef, slotRef })
	end

	local function onChipActivated()
		if freeTrialChipDismiss.consumeSuppressedActivation() then
			return
		end
		if submitFreeTrialTopBarChip.promptsPurchase(false) then
			submitFreeTrialTopBarChip.promptPurchase()
			return
		end
		submitFreeTrialTopBarChip.reportActivated()
		if props.onActivated ~= nil then
			props.onActivated()
		end
	end

	if not isVisible then
		return nil
	end

	local flag = maxWidth ~= nil and state2 > 0 and maxWidth < state2
	local freeTrialChipTopBarRightPadding2 = if flag then 0 else freeTrialChipTopBarRightPadding
	local v = if flag then math.max(0, state2 - freeTrialChipTopBarRightPadding) else state2
	local autoyclip = maxWidth ~= nil and maxWidth < v
	local maxWidth2 = if autoyclip then maxWidth else nil
	local chip = React.createElement(TopBarChip, {
		text = localization.label,
		image = image,
		chipRef = ref2,
		onActivated = onChipActivated,
		onStateChanged = if freeTrialChipDismiss.pointerDismiss then freeTrialChipDismiss.onChipStateChanged else nil,
		isEmphasis = isEmphasis,
		testId = "FreeTrialTopBarSlot",
		maxWidth = maxWidth2,
	})
	local v2 = freeTrialChipDismiss.pointerDismiss and freeTrialChipDismiss.hovered
	if FFlagEnableFreeTrialChipReveal and freeTrialChipReveal ~= nil then
		v2 = v2 and freeTrialChipReveal.isSettled
	end

	local close
	if v2 then
		close = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -freeTrialChipTopBarRightPadding2, 1, 0),
			ZIndex = 2,
		}, {
			Button = React.createElement(View, {
				Position = getCloseButtonPosition(),
				onActivated = freeTrialChipDismiss.onCloseActivated,
				onStateChanged = freeTrialChipDismiss.onCloseStateChanged,
				tag = "align-x-center align-y-center anchor-top-right size-500 radius-circle bg-surface-0",
				testId = "FreeTrialTopBarSlot--close",
			}, {
				Icon = React.createElement(Icon, {
					name = "x",
					size = IconSize.XSmall,
				}),
			}),
		})
	end

	local props2 = {
		tag = {
			["auto-y clip"] = autoyclip,
			["auto-xy"] = not autoyclip,
		},
		LayoutOrder = props.LayoutOrder,
		ZIndex = 100,
		padding = if freeTrialChipTopBarRightPadding2 > 0
			then {
				right = UDim.new(0, freeTrialChipTopBarRightPadding2),
			}
			else nil,

		onAbsoluteSizeChanged = if maxWidth ~= nil then onSlotAbsoluteSizeChanged else nil,
		Size = if autoyclip then UDim2.fromOffset(maxWidth, 0) else nil,
		sizeConstraint = if autoyclip then { MaxSize = Vector2.new(maxWidth, math.huge) } else nil,
		ref = nil,
		testId = nil,
	}

	if not FFlagEnableFreeTrialChipReveal or freeTrialChipReveal == nil then
		return React.createElement(View, props2, {
			Chip = chip,
			Close = close,
		})
	end

	props2.ref = freeTrialChipReveal.slotRef
	props2.testId = "FreeTrialTopBarSlot--slot"
	return React.createElement(View, props2, {
		SlideContainer = if freeTrialChipReveal.isSettled
			then React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0, 0),
			}, {
				Slide = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(0, 0),
				}, { Chip = chip }),
			})
			else React.createElement("Frame", {
				BackgroundTransparency = 1,
				ref = freeTrialChipReveal.placeholderRef,
				Size = if freeTrialChipReveal.revealChipSize ~= nil
					then UDim2.fromOffset(freeTrialChipReveal.revealChipSize.X, freeTrialChipReveal.revealChipSize.Y)
					else UDim2.fromScale(0, 0),
			}),
		Reveal = if not freeTrialChipReveal.isSettled and freeTrialChipReveal.revealLayer ~= nil
			then React.createElement(FreeTrialChipRevealPortal, {
				revealLayer = freeTrialChipReveal.revealLayer,
				revealRef = freeTrialChipReveal.revealRef,

				chip = chip,
				maxWidth = maxWidth2,
				hostShown = props.hostVisible == nil or props.hostVisible,
			})
			else nil,

		Close = close,
	})
end

return FreeTrialTopBarSlot