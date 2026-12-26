local GuiService = game:GetService("GuiService")

local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local Signals = require(parent.Signals)
local AppCommonLib = require(parent.AppCommonLib)
local VRConstants = require(parent.VrCompatibility.VRConstants)

local getGlobalGuiInset = require(Package.getGlobalGuiInset)

local FIntLuaAppSmallScreenDesignWidth = require(Package.Flags.FIntLuaAppSmallScreenDesignWidth)
local FFlagDisableLuaAppConsoleScale = require(Package.Flags.FFlagDisableLuaAppConsoleScale)
local enableDisplaySize = game:GetEngineFeature("EnableDisplaySize")
local defineFastFlag = game:DefineFastFlag("FFlagLuaAppEnableWindowsHandheldScale", false)
local defineFastFlag2 = game:DefineFastFlag("DebugLuaAppEnableScale", false)

local v = defineFastFlag2 or defineFastFlag and enableDisplaySize
local FFlagDebugForceConsoleSafeInsets = require(parent.SharedFlags).FFlagDebugForceConsoleSafeInsets
local v2 = if FFlagDisableLuaAppConsoleScale then 1 else 1.5
local tenFootInterface = AppCommonLib.isTenFootInterface()

local function forceConsoleSafeInsets(vector: Vector2)
	local messageBus = require(parent.MessageBus).MessageBus
	local t = require(parent.t)

	local v = {
		mid = messageBus.getMessageId("Screen", "safeAreaInsets"),
		validateParams = t.strictInterface({
			left = t.number,
			top = t.number,
			right = t.number,
			bottom = t.number,
		}),
	}

	local v3 = {
		left = vector.X * 0.05 / v2,
		top = vector.Y * 0.05 / v2,
		right = vector.X * 0.05 / v2,
		bottom = vector.Y * 0.05 / v2,
	}
	messageBus.publish(v, v3)
end

return function()
	local signal, fn = Signals.createSignal(workspace.CurrentCamera)
	local currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		fn(workspace.CurrentCamera)
	end)

	local signal2, fn2 = Signals.createSignal(AppCommonLib.isSpatial())
	local connection = AppCommonLib.connectToIsSpatialChanged(function(flag: boolean)
		fn2(flag)
	end)

	local function calculateDeviceSafePadding()
		local insetArea = GuiService:GetInsetArea(Enum.ScreenInsets.None)
		local guiServiceInsetArea = GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets)
		return {
			left = guiServiceInsetArea.Min.X - insetArea.Min.X,
			top = guiServiceInsetArea.Min.Y - insetArea.Min.Y,
			right = insetArea.Max.X - guiServiceInsetArea.Max.X,
			bottom = insetArea.Max.Y - guiServiceInsetArea.Max.Y,
		}
	end
	local signal3, fn3 = Signals.createSignal(calculateDeviceSafePadding())

	local vector2 = Vector2.new(1, 1)
	local result = signal(false)
	if result then
		vector2 = result.ViewportSize
	end
	local signal4, fn4 = Signals.createSignal(vector2)
	local viewportSizeChangedConnection
	local effect = Signals.createEffect(function(p)
		local instance = signal(p)
		if instance then
			if viewportSizeChangedConnection then
				viewportSizeChangedConnection:Disconnect()
				viewportSizeChangedConnection = nil
			end
			if signal2(p) then
				fn4(VRConstants.MainScreenResolution)
			else
				viewportSizeChangedConnection = instance:GetPropertyChangedSignal("ViewportSize"):Connect(function()
					fn4(instance.ViewportSize)
					fn3(calculateDeviceSafePadding())
					if FFlagDebugForceConsoleSafeInsets then
						forceConsoleSafeInsets(signal4(p))
					end
				end)
			end
		end
	end)

	local viewportDisplaySize
	if enableDisplaySize then
		viewportDisplaySize = GuiService.ViewportDisplaySize
	end
	local signal5, fn5 = Signals.createSignal(viewportDisplaySize)
	local viewportDisplaySizeChangedConnection
	if enableDisplaySize then
		viewportDisplaySizeChangedConnection = GuiService:GetPropertyChangedSignal("ViewportDisplaySize")
			:Connect(function()
				fn5(GuiService.ViewportDisplaySize)
			end)
	end

	local globalGuiInset = getGlobalGuiInset()
	local signal6, setGuiInset = Signals.createSignal(globalGuiInset)
	local signal7, setTopBarHeight = Signals.createSignal(globalGuiInset.top)

	local computed = Signals.createComputed(function(p)
		local displaySize = signal5(p)
		local result = signal4(p)

		if displaySize == nil or result.X == 0 then
			return 1
		end

		local isSmall = displaySize == Enum.DisplaySize.Small or defineFastFlag2
		local flag = result.X > FIntLuaAppSmallScreenDesignWidth

		if v and isSmall and flag then
			return result.X / FIntLuaAppSmallScreenDesignWidth
		end
		return 1
	end)

	local computed2 = Signals.createComputed(function(p)
		if tenFootInterface then
			return v2
		end
		return computed(p)
	end)

	local computed3 = Signals.createComputed(function(p)
		local result = signal4(p)
		local result2 = computed2(p)
		if not result2 or result2 == 0 then
			result2 = 1
		end
		return result.X / result2
	end)

	return {
		getViewportSize = signal4,
		getDisplaySize = signal5,
		getGuiInset = signal6,
		getTopBarHeight = signal7,
		getUIScale = computed,
		getPlatformScale = computed2,
		getDesignSpaceViewportWidth = computed3,
		getIsSpatial = signal2,
		setGuiInset = setGuiInset,
		setTopBarHeight = setTopBarHeight,
		getDeviceSafePadding = signal3,
		cleanUp = function()
			if viewportDisplaySizeChangedConnection then
				viewportDisplaySizeChangedConnection:Disconnect()
				viewportDisplaySizeChangedConnection = nil
			end
			if viewportSizeChangedConnection then
				viewportSizeChangedConnection:Disconnect()
				viewportSizeChangedConnection = nil
			end
			if currentCameraChangedConnection then
				currentCameraChangedConnection:Disconnect()
				currentCameraChangedConnection = nil
			end
			if connection then
				connection:Disconnect()
				connection = nil
			end
			if effect then
				effect()
			end
		end,
		forceConsoleSafeInsets = if FFlagDebugForceConsoleSafeInsets
			then function()
				forceConsoleSafeInsets(signal4())
			end
			else nil,
	}
end