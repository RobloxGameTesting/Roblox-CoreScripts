local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Button = Foundation.Button
local Knob = Foundation.Knob
local ScrollView = Foundation.ScrollView
local Slider = Foundation.Slider
local View = Foundation.View

local useCallback = React.useCallback
local useMemo = React.useMemo
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local FormFactor = MomentsCommon.Enums.FormFactor
local ReactionType = MomentsCommon.Enums.ReactionType
local ReactionAssets = MomentsCommon.Components.ReactionAssets

local EventNames = MomentsCommon.Analytics.EventNames
local SessionManager = MomentsCommon.Analytics.SessionManager
local FunnelEventNames = MomentsCommon.Analytics.FunnelEventNames

local Constants = require(MomentsCreation.Constants)
local StickerPickerItem = require(MomentsCreation.Components.StickerOverlay.StickerPickerItem)
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local makeDefaultStickerOverlayEdit = require(MomentsCreation.Utils.makeDefaultStickerOverlayEdit)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local function StickerOverlayControls(props)
	local controller = props.controller
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlowStrings = useCreationFlowStrings()

	local computed = useMemo(function()
		return Signals.createComputed(function(p)
			local activeSession = controller.getActiveSession(p)
			local draft = if activeSession ~= nil then activeSession.getDraft(p) else nil
			local v = draft and draft[1]
			return if v ~= nil then v.stickerSize else Constants.StickerOverlay.DefaultStickerSize
		end)
	end, { controller })
	local signalState = useSignalState(computed)

	local onValueChanged = useCallback(function(stickerSize: number)
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local v = draft and draft[1]
		if v == nil then
			return
		end
		activeSession.update({ Dash.joinDeep(v, { stickerSize = stickerSize }) })
	end, { controller })

	local onActivated = useCallback(function()
		controller.discardActiveTool()
	end, { controller })

	local onActivated2 = useCallback(function()
		controller.commitActiveTool()
	end, { controller })

	local onStickerSelected = useCallback(function(stickerURI: string)
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local v = draft and draft[1]

		if v ~= nil and v.stickerURI == stickerURI then
			activeSession.update({ Dash.join(v, { stickerURI = Dash.None }) })
			return
		end

		local v2 = v or makeDefaultStickerOverlayEdit()
		activeSession.update({
			Dash.join(v2, { stickerURI = stickerURI }),
		})

		local dict = { stickerURI = stickerURI }
		for k, v3 in makeCreationEventFields.makeToolFieldFromKind("sticker") do
			dict[k] = v3
		end
		local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
		for k, creationBaseField in makeCreationEventFields.makeCreationBaseFields(sessionId) do
			dict[k] = creationBaseField
		end
		fireAnalyticsEvent(EventNames.EditingFlowStickerSelected, dict)
	end, { controller })

	local isWide = useFormFactor() == FormFactor.Wide

	local children = useMemo(function()
		local children = {}
		local layoutOrder = 0
		for _, key in ReactionType do
			local stickerImageUri = ReactionAssets.getStickerImageUri(key)
			if stickerImageUri == nil then
				continue
			end
			layoutOrder += 1
			table.insert(
				children,
				React.createElement(StickerPickerItem, {
					key = key,
					layoutOrder = layoutOrder,
					stickerURI = stickerImageUri,
					onStickerSelected = onStickerSelected,
				})
			)
		end

		return children
	end, { onStickerSelected })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col align-x-center align-y-bottom gap-large position-bottom-center anchor-bottom-center size-full-0 auto-y",
		padding = {
			top = UDim.new(0, tokens.Padding.Small),
			bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Small)),
			left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		},
	}, {
		StickerSizeSlider = React.createElement(Slider, {
			knob = React.createElement(Knob, { size = Foundation.Enums.InputSize.Large }),
			knobVisibility = Foundation.Enums.Visibility.Always,
			LayoutOrder = 1,
			onValueChanged = onValueChanged,
			size = Foundation.Enums.InputSize.XSmall,
			range = NumberRange.new(Constants.StickerOverlay.MinStickerSize, Constants.StickerOverlay.MaxStickerSize),
			value = math.clamp(
				signalState or Constants.StickerOverlay.DefaultStickerSize,
				Constants.StickerOverlay.MinStickerSize,
				Constants.StickerOverlay.MaxStickerSize
			),

			variant = Foundation.Enums.SliderVariant.Standard,
		}),

		Nav = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row flex-x-between align-x-center align-y-center gap-medium size-full-0 auto-y" },
			{
				BackButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 1,
					text = creationFlowStrings.GeneralCtaBack,
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = onActivated,
					size = Foundation.Enums.InputSize.Medium,
				}),

				StickerRow = React.createElement(ScrollView, {
					LayoutOrder = 2,
					flexItem = { FlexMode = Enum.UIFlexMode.Fill },
					Size = UDim2.fromOffset(0, tokens.Size.Size_1000),
					layout = {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment =
							if isWide then Enum.HorizontalAlignment.Center else Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, tokens.Padding.Small),
						SortOrder = Enum.SortOrder.LayoutOrder,
					},
					scroll = {
						ScrollingDirection = Enum.ScrollingDirection.X,
						AutomaticCanvasSize = Enum.AutomaticSize.X,
						CanvasSize = UDim2.fromOffset(0, 0),
						scrollBarVisibility =
							if isWide then Foundation.Enums.Visibility.None else Foundation.Enums.Visibility.Auto,
					},
				}, children),

				DoneButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 3,
					text = creationFlowStrings.GeneralCtaDone,
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = onActivated2,
					size = Foundation.Enums.InputSize.Medium,
				}),
			}
		),
	})
end

return StickerOverlayControls