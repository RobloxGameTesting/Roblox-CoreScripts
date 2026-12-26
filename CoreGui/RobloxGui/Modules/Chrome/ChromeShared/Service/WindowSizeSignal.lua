local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal

local Chrome = require(CorePackages.Workspace.Packages.Chrome)

local ViewportUtil = require(ChromeShared.Service.ViewportUtil)
local Constants = require(ChromeShared.Unibar.Constants)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagChromeWindowSignalConstraintsToggle = SharedFlags.FFlagChromeWindowSignalConstraintsToggle
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local function getConstrainedWindowSize(p: number, p2: number, flag: boolean?): UDim2
	local mobileDeviceValue = ViewportUtil.mobileDevice:get()
	local screenSizeValue = ViewportUtil.screenSize:get()
	local flag2 = screenSizeValue.Y > screenSizeValue.X

	local xOffset = p
	local yOffset = p2

	if mobileDeviceValue and (not FFlagChromeWindowSignalConstraintsToggle or not flag) then
		if flag2 then
			yOffset = math.min(p2, Constants.MAX_HEIGHT_PORTRAIT)
			xOffset = math.min(p, Constants.MAX_WIDTH_PORTRAIT)
		elseif not flag2 then
			yOffset = math.min(p2, Constants.MAX_HEIGHT_LANDSCAPE)
			xOffset = math.min(p, Constants.MAX_WIDTH_LANDSCAPE)
		end
	end

	return UDim2.new(0, xOffset, 0, yOffset)
end

local WindowSizeSignal = {}
WindowSizeSignal.__index = WindowSizeSignal

function WindowSizeSignal.new(p: number?, xOffset: number?, isLarge: boolean?, yOffset: boolean?)
	local self = {
		_state = if FFlagChromeWindowSignalConstraintsToggle
			then getConstrainedWindowSize(
				p or Constants.DEFAULT_WIDTH,
				xOffset or Constants.DEFAULT_HEIGHT,
				yOffset or false
			)
			else getConstrainedWindowSize(
				p or Constants.DEFAULT_WIDTH,
				xOffset or Constants.DEFAULT_HEIGHT
			),
		_isLarge = isLarge or false,
		_ignoreConstraints = if FFlagChromeWindowSignalConstraintsToggle then yOffset or false else nil,
		_changeSignal = Signal.new(),
	}
	return setmetatable(self, WindowSizeSignal)
end

function WindowSizeSignal:connect(onChange)
	return self._changeSignal:connect(onChange)
end

function WindowSizeSignal:requestSize(xOffset: number, yOffset: number, requestIgnoreConstraints: boolean?)
	if FFlagKeepSideSheetOpenBesideMenu then
		self._requestIgnoreConstraints = requestIgnoreConstraints == true
	end

	local state
	if FFlagKeepSideSheetOpenBesideMenu and requestIgnoreConstraints == true then
		state = UDim2.new(0, xOffset, 0, yOffset)
	elseif FFlagChromeWindowSignalConstraintsToggle then
		state = getConstrainedWindowSize(xOffset, yOffset, self._ignoreConstraints)
	else
		state = getConstrainedWindowSize(xOffset, yOffset)
	end

	if self._state ~= state then
		self._state = state
		self._changeSignal:fire(state)
	end
end

function WindowSizeSignal:toggleIsLarge()
	local isLarge = not self._isLarge
	self._isLarge = isLarge
	self._changeSignal:fire(isLarge)
end

function WindowSizeSignal:get()
	return self._state
end

function WindowSizeSignal:getIsLarge()
	return self._isLarge
end

function WindowSizeSignal:updateConstraints()
	self:requestSize(
		self._state.Width.Offset,
		self._state.Height.Offset,
		if FFlagKeepSideSheetOpenBesideMenu then self._requestIgnoreConstraints else nil
	)
end

return WindowSizeSignal