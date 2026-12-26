local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)

local getSafeAreaSize = require(parent.InputUi).getSafeAreaSize
local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild
local Constants = require(parent.AppSystemBar).Constants

local FullscreenPageWithSafeArea = Roact.PureComponent:extend("FullscreenPageWithSafeArea")
local useSignalState = require(parent.SignalsReact).useSignalState
local Display = require(parent.Display)
local Cryo = require(parent.Cryo)

local FFlagExtendScrollingFramesBySafeInsets = require(parent.SharedFlags).FFlagExtendScrollingFramesBySafeInsets
local defineFastFlag = game:DefineFastFlag("FixFullscreenPageDeviceSafePadding", false)

function FullscreenPageWithSafeArea:render()
	local statusBarHeight = self.props.statusBarHeight
	local screenSize = self.props.screenSize
	local globalGuiInset = self.props.globalGuiInset

	local backgroundColor3 = self.props.BackgroundColor3
	local backgroundTransparency = self.props.BackgroundTransparency
	local includeStatusBar = self.props.includeStatusBar
	local includeBottomBar = self.props.includeBottomBar
	local countSystemBarsOnce = if defineFastFlag then self.props.countSystemBarsOnce else nil
	local renderFullscreenBackground = self.props.renderFullscreenBackground
	local children = self.props[Roact.Children]
	local buttonRef = self.props.buttonRef

	local deviceSafePadding = if FFlagExtendScrollingFramesBySafeInsets then self.props.deviceSafePadding else nil

	if screenSize.X == 0 or screenSize.Y == 0 then
		return nil
	end

	local vector = getSafeAreaSize(screenSize, globalGuiInset)

	if
		FFlagExtendScrollingFramesBySafeInsets
		and defineFastFlag
		and countSystemBarsOnce
		and Display.shouldUseDeviceSafeInsets
	then
		vector = UDim2.fromOffset(
			screenSize.X - globalGuiInset.left - deviceSafePadding.left - deviceSafePadding.right,
			screenSize.Y - globalGuiInset.top - deviceSafePadding.top - deviceSafePadding.bottom
		)
	end

	local top = globalGuiInset.top
	local yOffset = top + (FFlagExtendScrollingFramesBySafeInsets and deviceSafePadding.top or 0)

	local useFullScalePage = self.props.useFullScalePage or IsVRAppBuild()

	if includeStatusBar then
		vector = UDim2.new(0, vector.X.Offset, 0, vector.Y.Offset - statusBarHeight)
		yOffset += statusBarHeight
	end

	if includeBottomBar then
		vector = UDim2.new(0, vector.X.Offset, 0, vector.Y.Offset - Constants.BOTTOM_BAR_SIZE)
	end

	return Roact.createElement("Frame", {
		Position = if useFullScalePage
			then UDim2.new(0, 0, 0, 0)
			else UDim2.new(
				0,
				-globalGuiInset.left - (FFlagExtendScrollingFramesBySafeInsets and deviceSafePadding.left or 0),
				0,
				-globalGuiInset.top - (FFlagExtendScrollingFramesBySafeInsets and deviceSafePadding.top or 0)
			),
		Size = if useFullScalePage then UDim2.new(1, 0, 1, 0) else UDim2.new(0, screenSize.X, 0, screenSize.Y),
		BackgroundColor3 = backgroundColor3,
		BackgroundTransparency = backgroundTransparency,
		Active = true,
		BorderSizePixel = 0,
		ClipsDescendants = not FFlagExtendScrollingFramesBySafeInsets,
		[Roact.Ref] = buttonRef,
	}, {
		Background = renderFullscreenBackground and renderFullscreenBackground(yOffset),
		SafeAreaFrame = Roact.createElement("Frame", {
			Position = if useFullScalePage
				then UDim2.new(0, 0, 0, 0)
				else UDim2.new(
					0,
					globalGuiInset.left + (FFlagExtendScrollingFramesBySafeInsets and deviceSafePadding.left or 0),
					0,
					yOffset
				),
			Size = if useFullScalePage then UDim2.new(1, 0, 1, 0) else vector,
			BackgroundTransparency = 1,
			ZIndex = if renderFullscreenBackground then 2 else 1,
		}, children),
	})
end

local result = RoactRodux.connect(function(data, _)
	return {
		statusBarHeight = data.TopBar.statusBarHeight,
		screenSize = data.ScreenSize,
		globalGuiInset = data.GlobalGuiInset,
	}
end)(FullscreenPageWithSafeArea)

if FFlagExtendScrollingFramesBySafeInsets then
	local function FullscreenPageWithSafeAreaFunctional(p)
		local deviceSafePadding = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)
		local joined = Cryo.Dictionary.join(p, { deviceSafePadding = deviceSafePadding })
		return Roact.createElement(result, joined)
	end
	return FullscreenPageWithSafeAreaFunctional
end
return result