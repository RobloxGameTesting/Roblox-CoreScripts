local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View

local useMemo = React.useMemo
local useSignalState = SignalsReact.useSignalState
local useTokens = Foundation.Hooks.useTokens
local useFormFactor = MomentsCommon.Hooks.useFormFactor

local FormFactor = MomentsCommon.Enums.FormFactor
local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local FFlagMomentsTextOverlayV2Redesign = MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign

local Constants = require(MomentsCreation.Constants)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local colors = {
	Color3.fromHex("000000"),
	Color3.fromHex("E75750"),
	Color3.fromHex("F57630"),
	Color3.fromHex("DBA61F"),
	Color3.fromHex("0C9B5A"),
	Color3.fromHex("16A9C7"),
	Color3.fromHex("528BFF"),
	Color3.fromHex("A766F5"),
	Color3.fromHex("D540F5"),
	Color3.fromHex("E74E90"),
}

local function TextColorSwatchRow(props)
	local controller = props.controller
	local tokens = useTokens()
	local isWide = useFormFactor() == FormFactor.Wide

	local computed = useMemo(function()
		return Signals.createComputed(function(p)
			local activeSession = controller.getActiveSession(p)
			local draft = if activeSession ~= nil then activeSession.getDraft(p) else nil
			local v = draft and draft[1]
			return if v ~= nil then v.textOverlayStyle.fontColor else Color3.new(0, 0, 0)
		end)
	end, { controller })
	local signalState = useSignalState(computed)

	local function onSwatchActivated(fontColor: Color3, buttonIndex: number)
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local v = draft and draft[1]
		if v == nil then
			return
		end
		activeSession.update({ Dash.joinDeep(v, { textOverlayStyle = { fontColor = fontColor } }) })

		if FFlagMomentsTextOverlayV2Redesign then
			fireAnalyticsEvent(
				EventNames.EditingFlowTextOverlayColorSelected,
				makeCreationEventFields.makeTextOverlayEventFields({
					buttonIndex = tostring(buttonIndex),
					color = "#" .. fontColor:ToHex(),
				})
			)
		end
	end

	local children = {}
	for layoutOrder, color in colors do
		local flag = signalState == color
		children["Swatch" .. layoutOrder] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = "radius-circle",
			Size = UDim2.fromOffset(32, 32),
			backgroundStyle = { Color3 = color },
			onActivated = function()
				onSwatchActivated(color, layoutOrder)
			end,

			stroke = {
				Color = tokens.Color.System.Contrast.Color3,
				Thickness = 3,
				Transparency = if flag then 0 else 0.8,
			},
		})
	end

	return React.createElement(Foundation.ScrollView, {
		LayoutOrder = props.LayoutOrder,

		Size = UDim2.new(1, 0, 0, Constants.TextOverlay.PickerRowHeight),
		scroll = {
			scrollBarVisibility = Foundation.Enums.Visibility.None,
			ScrollingDirection = Enum.ScrollingDirection.X,
			AutomaticCanvasSize = Enum.AutomaticSize.X,
		},
	}, {
		Row = React.createElement(View, {
			tag = {
				["row align-y-center gap-medium size-0-full auto-x padding-x-large"] = true,
				["position-top-center anchor-top-center"] = isWide,
			},
		}, children),
	})
end

return TextColorSwatchRow