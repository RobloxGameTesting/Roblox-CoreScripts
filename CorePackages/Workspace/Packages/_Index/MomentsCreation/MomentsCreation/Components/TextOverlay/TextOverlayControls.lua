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
local Slider = Foundation.Slider
local View = Foundation.View

local useCallback = React.useCallback
local useMemo = React.useMemo
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local Constants = require(MomentsCreation.Constants)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)
local FFlagMomentsTextOverlayV2Redesign = MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign
local FFlagMomentsTextOverlayTopNav = require(MomentsCreation.Flags.FFlagMomentsTextOverlayTopNav)

local function TextOverlayControls(props)
	local controller = props.controller
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlowStrings = useCreationFlowStrings()

	local FFlagMomentsTextOverlayV2Redesign2 = FFlagMomentsTextOverlayV2Redesign
	local computed = useMemo(function()
		return Signals.createComputed(function(p)
			if FFlagMomentsTextOverlayV2Redesign2 then
				return Constants.TextOverlay.DefaultFontSize
			end
			local activeSession = controller.getActiveSession(p)
			local draft = if activeSession ~= nil then activeSession.getDraft(p) else nil
			local v = draft and draft[1]
			return if v ~= nil then v.textOverlayStyle.fontSize else Constants.TextOverlay.DefaultFontSize
		end)
	end, { controller, FFlagMomentsTextOverlayV2Redesign2 })
	local signalState = useSignalState(computed)

	local onValueChanged = useCallback(function(fontSize: number)
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local v = draft and draft[1]
		if v == nil then
			return
		end
		activeSession.update({ Dash.joinDeep(v, { textOverlayStyle = { fontSize = fontSize } }) })
	end, { controller })

	local onActivated = useCallback(function()
		controller.discardActiveTool()
	end, { controller })

	local onActivated2 = useCallback(function()
		controller.commitActiveTool()
	end, { controller })

	if FFlagMomentsTextOverlayTopNav then
		return nil
	end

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
		FontSizeSlider = if FFlagMomentsTextOverlayV2Redesign2
			then nil
			else React.createElement(Slider, {
				knob = React.createElement(Knob, { size = Foundation.Enums.InputSize.Large }),
				knobVisibility = Foundation.Enums.Visibility.Always,
				LayoutOrder = 1,
				onValueChanged = onValueChanged,
				size = Foundation.Enums.InputSize.XSmall,
				range = NumberRange.new(Constants.TextOverlay.MinFontSize, Constants.TextOverlay.MaxFontSize),
				value = math.clamp(signalState, Constants.TextOverlay.MinFontSize, Constants.TextOverlay.MaxFontSize),
				variant = Foundation.Enums.SliderVariant.Standard,
			}),

		Nav = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row flex-x-between align-x-center align-y-center gap-small size-full-0 auto-y" },
			{
				BackButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 1,
					text = creationFlowStrings.GeneralCtaBack,
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = onActivated,
					size = Foundation.Enums.InputSize.Medium,
				}),

				DoneButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 2,
					text = creationFlowStrings.GeneralCtaDone,
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = onActivated2,
					size = Foundation.Enums.InputSize.Medium,
				}),
			}
		),
	})
end

return TextOverlayControls