local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local AppNavBar = require(parent2.AppNavBar)
local Foundation = require(parent2.Foundation)
local React = require(parent2.React)
local Responsive = require(parent2.Responsive)
local SignalsReact = require(parent2.SignalsReact)

local SharedFlags = require(parent2.SharedFlags)
local FFlagSplitPaneFixClassicThemeHeader = SharedFlags.FFlagSplitPaneFixClassicThemeHeader
local FFlagClassicThemeHeaderGradientFromTokens = require(parent.Flags.FFlagClassicThemeHeaderGradientFromTokens)

local SplitPane = if FFlagSplitPaneFixClassicThemeHeader then require(parent2.SplitPane) else nil
local splitPaneStore = if FFlagSplitPaneFixClassicThemeHeader then SplitPane.SplitPaneStore else nil

local useNavBarPlacement = AppNavBar.useNavBarPlacement
local useNavBarSize = AppNavBar.useNavBarSize
local Placement = AppNavBar.Placement

local useTokens = Foundation.Hooks.useTokens
local Image = Foundation.Image
local View = Foundation.View

local function getScreenWidth() -- 1 equivalent call inferred from this helper
	local currentCamera = Workspace.CurrentCamera
	return if currentCamera then currentCamera.ViewportSize.X else GuiService:GetScreenResolution().X
end

local function AppHeaderBarClassicThemeBackground(props)
	local tokens = useTokens()

	local deviceInsets = Responsive.useDeviceInsets()

	local navBarPlacement = useNavBarPlacement()
	local navBarSize = useNavBarSize()
	local navBarSize2 = if navBarPlacement == Placement.Left then navBarSize else 0

	local isNormal
	local signalState
	if FFlagSplitPaneFixClassicThemeHeader then
		local store = splitPaneStore.getStore()
		isNormal = SignalsReact.useSignalState(store.getSupportPaneModeIfActive) == SplitPane.SupportPaneMode.Normal

		signalState = SignalsReact.useSignalState(store.getContentRegionRect)
	end

	local position, setPosition = React.useBinding(UDim2.fromOffset(0, 0))
	local size, setSize = React.useBinding(UDim2.fromOffset(0, 0))

	local ref = React.useRef(nil)

	local ref2 = React.useCallback(
		function(current)
			if not current then
				return
			end

			ref.current = current

			local containerRefCurrent = props.containerRef.current
			if not containerRefCurrent then
				return
			end

			local vector2 = Vector2.new(-deviceInsets.left + navBarSize2, -deviceInsets.top)
			local vector = vector2 - current.AbsolutePosition

			local xOffset
			if FFlagSplitPaneFixClassicThemeHeader and isNormal and signalState then
				xOffset = signalState.Max.X - vector2.X
			else
				xOffset = getScreenWidth() + deviceInsets.left + deviceInsets.right - navBarSize2 -- inferred equivalent call
			end

			local yOffset = containerRefCurrent.AbsolutePosition.Y + containerRefCurrent.AbsoluteSize.Y - vector2.Y

			setPosition(
				UDim2.fromOffset(current.Position.X.Offset + vector.X, current.Position.Y.Offset + vector.Y)
			)
			setSize(UDim2.fromOffset(xOffset, yOffset))
		end,
		{
			navBarSize2,
			props.containerRef,
			deviceInsets.left,
			deviceInsets.top,
			deviceInsets.right,
			if FFlagSplitPaneFixClassicThemeHeader then isNormal else nil,
			if FFlagSplitPaneFixClassicThemeHeader then signalState else nil,
		}
	)

	React.useEffect(function()
		ref2(ref.current)

		local list = {}

		local currentCamera = Workspace.CurrentCamera
		if currentCamera then
			table.insert(list, currentCamera:GetPropertyChangedSignal("ViewportSize"))
		end

		local current = props.containerRef.current
		if current then
			table.insert(list, current:GetPropertyChangedSignal("AbsolutePosition"))
			table.insert(list, current:GetPropertyChangedSignal("AbsoluteSize"))
		end

		local connections = {}
		for _, item in list do
			local connection = item:Connect(function()
				ref2(ref.current)
			end)
			table.insert(connections, connection)
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { props.containerRef, ref2 })

	return React.createElement(
		View,
		{ tag = "size-0", ZIndex = -1 },
		{
			Background = React.createElement(View, {
				tag = "clip",
				Position = position,
				Size = size,
				backgroundStyle = tokens.Color.Extended.White.White_100,
				ref = ref2,
				testId = "--app-header-bar-classic-theme-background",
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(
							0,
							if FFlagClassicThemeHeaderGradientFromTokens then tokens.Color.Common.NavigationBar.Color3 else props.config.gradientColor
						),
						ColorSequenceKeypoint.new(
							0.33,
							if FFlagClassicThemeHeaderGradientFromTokens then tokens.Color.Common.NavigationBar.Color3 else props.config.gradientColor
						),
						ColorSequenceKeypoint.new(1, tokens.Color.Surface.Surface_0.Color3),
					}),
				}),
				CenterImage = React.createElement(Image, {
					tag = "position-top-center anchor-top-center size-full",
					Image = props.config.centerImage,
					ScaleType = Enum.ScaleType.Stretch,
					sizeConstraint = {
						MinSize = Vector2.new(960, 0),
						MaxSize = Vector2.new(1920, math.huge),
					},
				}),
			}),
		}
	)
end

return React.memo(AppHeaderBarClassicThemeBackground)