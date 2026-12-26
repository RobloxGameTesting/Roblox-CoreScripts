local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useCallback = React.useCallback
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local useSignalState = SignalsReact.useSignalState
local useTokens = Foundation.Hooks.useTokens
local useFormFactor = MomentsCommon.Hooks.useFormFactor

local FormFactor = MomentsCommon.Enums.FormFactor
local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local FFlagMomentsTextOverlayV2Redesign = MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local function useTextFontRowState(p)
	local tokens = useTokens()
	local isWide = useFormFactor() == FormFactor.Wide

	local computed = useMemo(function()
		return Signals.createComputed(function(p2)
			local activeSession = p.getActiveSession(p2)
			local draft = if activeSession ~= nil then activeSession.getDraft(p2) else nil
			local v = draft and draft[1]
			return if v ~= nil then v.textOverlayStyle.font else Enum.Font.BuilderSansMedium
		end)
	end, { p })
	local font = useSignalState(computed)

	local onChipActivated = useCallback(function(font, buttonIndex: number)
		local activeSession = p.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local v = draft and draft[1]
		if v == nil then
			return
		end
		activeSession.update({ Dash.joinDeep(v, { textOverlayStyle = { font = font } }) })

		if FFlagMomentsTextOverlayV2Redesign then
			fireAnalyticsEvent(
				EventNames.EditingFlowTextOverlayFontSelected,
				makeCreationEventFields.makeTextOverlayEventFields({
					buttonIndex = tostring(buttonIndex),
					font = font.Name,
				})
			)
		end
	end, { p })

	local ref = useRef(nil)
	local state, setState = useState(false)
	local state2, setState2 = useState(false)

	local onScrollViewportChanged = useCallback(function(scrollingFrame)
		if scrollingFrame.AbsoluteWindowSize.X == 0 then
			return
		end
		setState(scrollingFrame.CanvasPosition.X > 0)
		setState2(
			scrollingFrame.AbsoluteWindowSize.X + scrollingFrame.CanvasPosition.X < scrollingFrame.AbsoluteCanvasSize.X - 1
		)
	end, {})

	local motor = ReactOtter.useMotor(0, function(x)
		local current = ref.current
		if current == nil then
			return
		end
		current.CanvasPosition = Vector2.new(x, 0)
	end)

	local callback = useCallback(function(x: number)
		local current = ref.current
		if current == nil then
			return
		end
		local dx = math.max(current.AbsoluteCanvasSize.X - current.AbsoluteWindowSize.X, 0)
		local v = current.AbsoluteWindowSize.X * 0.8

		local x2 = math.clamp(current.CanvasPosition.X + x * v, 0, dx)
		motor(ReactOtter.ease(x2, {
			duration = tokens.Time.Time_200,
			easingStyle = Enum.EasingStyle.Quad,
			startingValue = current.CanvasPosition.X,
		}))
	end, { tokens, motor })

	local onLeftChevronActivated = useCallback(function()
		callback(-1)
	end, { callback })

	local onRightChevronActivated = useCallback(function()
		callback(1)
	end, { callback })

	return {
		font = font,
		onChipActivated = onChipActivated,
		scrollingFrameRef = ref,
		onScrollViewportChanged = onScrollViewportChanged,
		showLeftChevron = isWide and state,
		showRightChevron = isWide and state2,
		onLeftChevronActivated = onLeftChevronActivated,
		onRightChevronActivated = onRightChevronActivated,
	}
end

return useTextFontRowState