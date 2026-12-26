local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetLibraryStore = require(BuildExperience.Stores.GetLibraryStore)
local WorldTouchControlsView = require(script.Parent.WorldTouchControlsView)
local createWorldTouchInput = require(BuildExperience.WorldTouchControls.createWorldTouchInput)
local useWorldTouchControlsViewModel = require(script.Parent.useWorldTouchControlsViewModel)

local function toRect(screen): Rect? -- 1 equivalent call inferred from this helper
	if screen == nil then
		return nil
	end
	return Rect.new(screen.AbsolutePosition, screen.AbsolutePosition + screen.AbsoluteSize)
end

local function getControlsArea(
	signalState: Rect?,
	signalState2: number?,
	signalState3: number?,
	screenRect: Rect?
): Rect?
	if signalState == nil then
		return nil
	end
	local v = if screenRect ~= nil then screenRect.Min else Vector2.zero
	local y = math.max(signalState.Min.Y, if screenRect ~= nil then screenRect.Min.Y else -math.huge)
	local x = math.max(signalState.Min.X, if screenRect ~= nil then screenRect.Min.X else -math.huge)
	local min = math.min(
		signalState.Max.X,
		signalState3 or math.huge,
		if screenRect ~= nil then screenRect.Max.X else math.huge
	)
	local min2 = math.min(
		signalState.Max.Y,
		signalState2 or math.huge,
		if screenRect ~= nil then screenRect.Max.Y else math.huge
	)
	local vector2 = Vector2.new(x, y)
	local vector2_2 = Vector2.new(math.max(x, min), math.max(y, min2))
	return Rect.new(vector2 - v, vector2_2 - v)
end

local function useScreenRect(screen)
	local state, setState = React.useState((toRect(screen))) -- inferred equivalent call
	React.useEffect(function()
		if screen == nil then
			setState(nil)
			return nil
		end
		local function update() -- 1 equivalent call inferred from this helper
			setState(toRect(screen))
		end
		update() -- inferred equivalent call
		local connections = {
			screen:GetPropertyChangedSignal("AbsolutePosition"):Connect(update),
			screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(update),
		}
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { screen })
	return state
end

local function WorldTouchControlsContainer(props)
	local libraryStore = GetLibraryStore()
	local signalState = SignalsReact.useSignalState(libraryStore.getIsOpen)
	local signalState2 = SignalsReact.useSignalState(libraryStore.getWorldViewportRect)
	local signalState3 = SignalsReact.useSignalState(libraryStore.getWorldChatTop)
	local signalState4 = SignalsReact.useSignalState(libraryStore.getWorldChatLeft)

	local signalState5 = SignalsReact.useSignalState(libraryStore.getWorldCutoutTransitioning)
	local signalState6 = SignalsReact.useSignalState(libraryStore.getWorldCameraSettling)
	local screenRect = useScreenRect(props.screen)
	local userInputService = props.userInputService or game:GetService("UserInputService")
	local v = not signalState
		and userInputService.TouchEnabled
		and signalState2 ~= nil
		and not signalState5
		and not signalState6
	local worldTouchControlsViewModel = useWorldTouchControlsViewModel({
		touchInput = props.touchInput,
		isVisible = v,
		stickRadius = 56,
		userInputService = props.userInputService,
	})

	return React.createElement(FocusNavigationUtils.FocusRoot, {
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		isFocusable = v,
	}, {
		Controls = React.createElement(WorldTouchControlsView, {
			isVisible = v,
			area = getControlsArea(signalState2, signalState3, signalState4, screenRect),
			stickRadius = 56,
			knobOffset = worldTouchControlsViewModel.knobOffset,
			opacity = worldTouchControlsViewModel.opacity,
			onStickInputBegan = worldTouchControlsViewModel.onStickInputBegan,
			onRaiseInputBegan = worldTouchControlsViewModel.onRaiseInputBegan,
			onLowerInputBegan = worldTouchControlsViewModel.onLowerInputBegan,
		}),
	})
end

return WorldTouchControlsContainer