local Players = game:GetService("Players")

local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local EventNames = MomentsCommon.Analytics.EventNames

local function fireVoiceCoachmarkFtuxEvent(p: string)
	fireAnalyticsEvent(p, {
		userId = tostring(if Players.LocalPlayer then Players.LocalPlayer.UserId else 0),
		timestamp = tostring(os.time()),
		identifier = "moments_tts_voice",
	})
end

local EducationalTooltip = Foundation.EducationalTooltip
local Icon = Foundation.Icon
local Loading = Foundation.Loading
local Text = Foundation.Text
local View = Foundation.View

local GradientBackdrop = MomentsCommon.Components.GradientBackdrop
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration
local GetFFlagMomentsCoachmarkPersistence = MomentsCommon.Flags.GetFFlagMomentsCoachmarkPersistence
local GetFIntMomentsCoachmarkMaxImpressions = MomentsCommon.Flags.GetFIntMomentsCoachmarkMaxImpressions
local GetFIntMomentsCoachmarkAutoDismissSeconds = MomentsCommon.Flags.GetFIntMomentsCoachmarkAutoDismissSeconds

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local CreationController = require(MomentsCreation.CreationController)
local useCreationController = CreationController.useCreationController

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function VoiceCoachmark(props)
	local creationController = useCreationController()
	local localization = useLocalization({
		title = props.titleKey,
		text = props.textKey,
	})
	local state, setState = React.useState(function()
		return not creationController.getVoiceCoachmarkDismissed(false)
	end)

	local ref = React.useRef(false)
	React.useEffect(function()
		if state and not ref.current then
			ref.current = true
			fireVoiceCoachmarkFtuxEvent(EventNames.FTUXTooltipImpression)
		end
	end, { state })

	if not state then
		return props.children
	end

	return React.createElement(EducationalTooltip, {
		LayoutOrder = props.layoutOrder,
		isOpen = not props.hidden,
		onClose = function()
			fireVoiceCoachmarkFtuxEvent(EventNames.FTUXTooltipDismissed)
			creationController.dismissVoiceCoachmark()
			setState(false)
		end,
		side = Foundation.Enums.PopoverSide.Bottom,
		align = Foundation.Enums.PopoverAlign.End,
		title = localization.title,
		text = localization.text,
	}, props.children)
end

local function PersistentToolCoachmark(props)
	local creationController = useCreationController()
	local localization = useLocalization({
		title = props.titleKey,
		text = props.textKey,
	})

	local PersistentCoachmark = require(parent.MomentsCommon.PersistentCoachmark)

	return React.createElement(PersistentCoachmark, {
		layoutOrder = props.layoutOrder,
		title = localization.title,
		text = localization.text,
		impressionCache = props.impressionCache,
		maxImpressions = props.maxImpressions,
		autoDismissSeconds = props.autoDismissSeconds,
		isSessionHandled = creationController.getVoiceCoachmarkDismissed(false),
		onSessionHandled = creationController.dismissVoiceCoachmark,
		onImpression = function()
			fireVoiceCoachmarkFtuxEvent(EventNames.FTUXTooltipImpression)
		end,
		onDismissed = function()
			fireVoiceCoachmarkFtuxEvent(EventNames.FTUXTooltipDismissed)
		end,
		side = Foundation.Enums.PopoverSide.Bottom,
		align = Foundation.Enums.PopoverAlign.End,
		hidden = props.hidden,
	}, props.children)
end

local function EditCTABar(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()

	local isLoadingMap = props.isLoadingMap
	local isDisabledMap = props.isDisabledMap

	local scale = tokens.Size.Size_600 / tokens.Size.Size_1200

	local localizationKeys = {}
	for _, tool in props.tools do
		localizationKeys[tool.cta.localizationKey] = tool.cta.localizationKey
	end
	local localization = useLocalization(localizationKeys)

	local size, setSize = React.useBinding(UDim2.fromScale(1, 0))

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setSize(UDim2.new(0, 1.5 * guiObject.AbsoluteSize.X, 1, 0))
	end, {})

	local children = {}

	local coachmark = props.coachmark

	for k, tool in props.tools do
		local kind = tool.kind
		local flag = isLoadingMap ~= nil and isLoadingMap[kind] == true
		local flag2 = isDisabledMap ~= nil and isDisabledMap[kind] == true

		local children2 = React.createElement(View, {
			LayoutOrder = tool.cta.order or k,
			onActivated = if flag then nil
				elseif flag2 then (if props.onDisabledToolActivated ~= nil then function()
					props.onDisabledToolActivated(kind)
				end else nil)
				else function()
					props.onToolSelected(kind)
				end,
			tag = "row align-x-right align-y-center gap-medium auto-xy padding-xsmall radius-medium",
		}, {
			Icon = if flag
				then (if GetFFlagEnableMomentTextGeneration() then React.createElement(View, {
					LayoutOrder = 2,
					tag = "auto-xy",
					scale = scale,
				}, {
					Loading = React.createElement(Loading, {
						size = Foundation.Enums.IconSize.Large,
					}),
				}) else React.createElement(Loading, {
					LayoutOrder = 2,
					size = Foundation.Enums.IconSize.Small,
				}))
				else React.createElement(Icon, {
					name = tool.cta.icon,
					LayoutOrder = 2,
					size = Foundation.Enums.IconSize.Large,
				}),

			Text = if props.showText
				then React.createElement(Text, {
					LayoutOrder = 1,
					tag = "auto-xy text-label-medium content-emphasis",
					Text = localization[tool.cta.localizationKey],
				})
				else nil,
		})

		if coachmark ~= nil and coachmark.kind == kind then
			if GetFFlagMomentsCoachmarkPersistence() and coachmark.impressionCache ~= nil then
				children["Tool_" .. kind] = React.createElement(PersistentToolCoachmark, {
					layoutOrder = tool.cta.order or k,
					titleKey = coachmark.titleKey,
					textKey = coachmark.textKey,
					impressionCache = coachmark.impressionCache,
					maxImpressions = coachmark.maxImpressions or GetFIntMomentsCoachmarkMaxImpressions(),
					autoDismissSeconds = coachmark.autoDismissSeconds or GetFIntMomentsCoachmarkAutoDismissSeconds(),
					hidden = props.hidden,
				}, children2)
			else
				children["Tool_" .. kind] = React.createElement(VoiceCoachmark, {
					layoutOrder = tool.cta.order or k,
					titleKey = coachmark.titleKey,
					textKey = coachmark.textKey,
					hidden = props.hidden,
				}, children2)
			end
		else
			children["Tool_" .. kind] = children2
		end
	end

	return React.createElement(View, {
		tag = "position-center-right anchor-center-right size-0-full auto-x",
		Visible = not props.hidden,
		ZIndex = props.zIndex,
	}, {
		GradientBackdrop = React.createElement(GradientBackdrop, {
			color3 = tokens.Color.Common.Scrim.Color3,
			rotation = 180,
			size = size,
		}),

		EditCTABar = React.createElement(View, {
			tag = "col align-x-right align-y-center gap-small position-center-right anchor-center-right size-0-full auto-x",
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			padding = {
				left = UDim.new(0, tokens.Padding.Large),
				right = UDim.new(0, deviceInsets.right + tokens.Padding.Large),
			},
		}, children),
	})
end

return EditCTABar