local Responsive = require(script.Responsive)
local React = require(script.Parent.React)
local StandardBreakpoints = require(script.CommonConfigs.StandardBreakpoints)
local ContainerRef = require(script.Context.ContainerRef)
local FindFirstAncestorWithTag = require(script.FindFirstAncestorWithTag)
local useResponsiveImpl = require(script.Hooks.useResponsiveImpl)
local InputMode = require(script.InputMode)
local UIScaleOptions = require(script.UIScaleOptions)
local HardwareSafeAreaInsets = require(script.HardwareSafeAreaInsets)
local useDeviceInsets = require(script.Hooks.useDeviceInsets)
local GetInputModeStore = require(script.Stores.GetInputModeStore)

local useIsInFullScreen = require(script.Hooks.useIsInFullScreen)
local useIsSpatial = require(script.Hooks.useIsSpatial)
local useLastInput = require(script.Hooks.useLastInput)
local usePreferredInput = require(script.Hooks.usePreferredInput)

local getVirtualResolutionScale = require(script.getVirtualResolutionScale)
local getIsCompactTouch = require(script.getIsCompactTouch)

function breakpointCompare(a, b): boolean
	local keyIndex = StandardBreakpoints.keyIndex
	if a == Responsive.DefaultKey or b == Responsive.DefaultKey or keyIndex[a] == nil or keyIndex[b] == nil then
		return false
	end
	return keyIndex[a] >= keyIndex[b]
end

function ResponsiveProvider(props)
	local ref = React.useRef(nil)
	return React.createElement(ContainerRef.Provider, { value = ref }, props.children)
end

local function ResponsiveContainerFrame(props)
	local containerRef = React.useContext(ContainerRef)
	return React.createElement("Frame", {
		ZIndex = if props and props.ZIndex then props.ZIndex else -100,
		Size = if props and props.Size then props.Size else UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ref = containerRef,
	})
end

return {
	UIScaleOptions = UIScaleOptions,
	HardwareSafeAreaInsets = HardwareSafeAreaInsets,
	useDeviceInsets = useDeviceInsets,
	Keys = StandardBreakpoints.Enum,
	Input = InputMode.Enum,
	BreakpointConfig = StandardBreakpoints,
	DefaultKey = Responsive.DefaultKey,
	ContainerRef = ContainerRef,
	ResponsiveProvider = ResponsiveProvider,
	ResponsiveContainerFrame = ResponsiveContainerFrame,
	FindFirstAncestorWithTag = FindFirstAncestorWithTag,
	useBreakpointX = useResponsiveImpl,
	useBreakpointXOrLarger = function(p)
		return useResponsiveImpl(function(p2)
			return breakpointCompare(p2, p)
		end, nil)
	end,
	useBreakpointXOrSmaller = function(p)
		return useResponsiveImpl(function(p2)
			return breakpointCompare(p, p2)
		end, nil)
	end,
	useBreakpointY = function()
		return useResponsiveImpl(nil, nil, "Y")
	end,
	useBreakpointYOrLarger = function(p)
		return useResponsiveImpl(function(p2)
			return breakpointCompare(p2, p)
		end, nil, "Y")
	end,
	useBreakpointYOrSmaller = function(p)
		return useResponsiveImpl(function(p2)
			return breakpointCompare(p, p2)
		end, nil, "Y")
	end,
	useOrientation = function()
		return useResponsiveImpl(nil, nil, "Orientation")
	end,
	useResponsive = function(p)
		return useResponsiveImpl(nil, p)
	end,
	usePreferredInput = usePreferredInput,
	useLastInput = useLastInput,
	useIsInFullScreen = useIsInFullScreen,
	useIsSpatial = useIsSpatial,
	bindContainer = Responsive.bindContainer,
	["jest.config"] = script["jest.config"],
	getVirtualResolutionScale = getVirtualResolutionScale,
	GetInputModeStore = GetInputModeStore,
	getIsCompactTouch = getIsCompactTouch,
}