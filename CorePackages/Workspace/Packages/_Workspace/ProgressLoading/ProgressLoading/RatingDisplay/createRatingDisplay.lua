local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Signals = require(parent.Signals)

local Constants = require(ProgressLoading.Constants)
local FIntGameJoinRatingPresentTimeoutMs = require(ProgressLoading.Flags.FIntGameJoinRatingPresentTimeoutMs)
local LoadingScreenTelemetry = require(ProgressLoading.LoadingScreenTelemetry)
local RatingBadgeView = require(script.Parent.RatingBadgeView)
local RatingDisplayOverlay = require(script.Parent.RatingDisplayOverlay)
local RatingDisplayTypes = require(script.Parent.RatingDisplayTypes)

local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local functions = {
	observeAbsoluteSize = function(instance, callback)
		callback(instance.AbsoluteSize)
		local absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			callback(instance.AbsoluteSize)
		end)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end,
	onNextFrame = function(onHeartbeat)
		RunService.Heartbeat:Once(onHeartbeat)
	end,
	animate = function(loadingScreenFadeOutSeconds, callback)
		local elapsed = 0
		local heartbeatConnection
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			local progress = math.min(elapsed / loadingScreenFadeOutSeconds, 1)
			if progress >= 1 then
				heartbeatConnection:Disconnect()
			end
			callback(progress)
		end)
	end,
}

local function measure(guiObject) -- 1 equivalent call inferred from this helper
	return { position = guiObject.AbsolutePosition, size = guiObject.AbsoluteSize }
end

local function isOverlayPhase(phase): boolean -- 2 equivalent calls inferred from this helper
	return phase == "WaitingForPresentation" or phase == "Displaying"
end

local function createRatingDisplay(data, p)
	local controller = data.controller
	local v = p or functions
	local ratingDisplay = Instance.new("ScreenGui")
	ratingDisplay.Name = "RatingDisplay"
	ratingDisplay.DisplayOrder = data.displayOrder
	ratingDisplay.IgnoreGuiInset = true

	ratingDisplay.OnTopOfCoreBlur = true
	ratingDisplay.ScreenInsets = Enum.ScreenInsets.None
	ratingDisplay.Parent = data.parent or CoreGui

	local signal, fn = Signals.createSignal(false)
	local fn2 = v.observeAbsoluteSize(ratingDisplay, function(vector)
		fn(vector.X <= 600 or vector.Y <= 600)
	end)

	local signal2, fn3 = Signals.createSignal("Card")

	local set = {}
	local keys = {}
	local effect
	local flag = false
	local flag2 = false
	local v2
	local connections = {}

	local signal3, fn4 = Signals.createSignal(false)
	local currentHolder
	local fn5
	local thread
	local signal4, fn6 = Signals.createSignal(0)
	local debounce = false

	local count = 0
	local flag3 = false

	local function placeHolder()
		local currentHolder2 = currentHolder
		if flag or not currentHolder2 then
			return
		end
		if v2 then
			local measured = measure(v2.instance) -- inferred equivalent call

			local vector = measured.position - ratingDisplay.AbsolutePosition + measured.size / 2
			currentHolder2.Position = UDim2.fromOffset(vector.X, vector.Y)
		end

		currentHolder2.Visible = v2 ~= nil or signal3(false)
	end

	local function disconnectSlot() -- 2 equivalent calls inferred from this helper
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	local function setHolder(holder)
		currentHolder = holder
		placeHolder()
	end

	local function mountOverlay()
		flag2 = false
		if flag or fn5 or not isOverlayPhase(controller.getPhase(false)) then -- inferred equivalent call
			return
		end
		fn6(0)
		local root = ReactRoblox.createRoot(ratingDisplay)
		root:render(React.createElement(RatingDisplayOverlay, {
			controller = controller,
			getVariant = signal2,
			getCompact = signal,
			getCarried = signal3,
			getFade = signal4,
			holderRef = setHolder,
		}))
		fn5 = function()
			root:unmount()
		end

		thread = task.delay(FIntGameJoinRatingPresentTimeoutMs / 1000, function()
			thread = nil
			if controller.getPhase(false) == "WaitingForPresentation" then
				LoadingScreenTelemetry.countRatingBadgePresentTimedOut()
				controller.reportPresented()
			end
		end)
	end

	local function unmount() -- 3 equivalent calls inferred from this helper
		if thread then
			task.cancel(thread)
			thread = nil
		end
		count += 1
		debounce = false
		if fn5 then
			fn5()
			fn5 = nil
		end
	end

	local function finishDestroy() -- 2 equivalent calls inferred from this helper
		unmount() -- inferred equivalent call
		fn2()
		ratingDisplay:Destroy()
	end

	local function shouldFadeOut() -- 3 equivalent calls inferred from this helper
		return fn5 ~= nil and (flag3 or signal3(false)) and controller.getPhase(false) == "Complete"
	end

	local function fadeOut() -- 3 equivalent calls inferred from this helper
		if debounce then
			return
		end
		debounce = true
		local thisCount = count
		v.animate(Constants.LOADING_SCREEN_FADE_OUT_SECONDS, function(p)
			if thisCount ~= count then
				return
			end
			fn6(p)
			if p < 1 then
				return
			end
			debounce = false
			if flag then
				finishDestroy() -- inferred equivalent call
			else
				unmount() -- inferred equivalent call
			end
		end)
	end

	local effect2 = Signals.createEffect(function(p)
		local phase = controller.getPhase(p)
		if isOverlayPhase(phase) then -- inferred equivalent call
			if not fn5 and not flag2 then
				flag2 = true

				v.onNextFrame(mountOverlay)
			end
		elseif shouldFadeOut() then -- inferred equivalent call
			fadeOut() -- inferred equivalent call
		elseif phase ~= "Complete" or not v2 then
			unmount() -- inferred equivalent call
		end
	end)

	local function flushPending()
		if effect then
			effect()
			effect = nil
		end
		local previousKeys = keys
		keys = {}
		for _, previousKey in previousKeys do
			previousKey()
		end
		if #previousKeys > 0 and not flag then
			flag3 = true
			if shouldFadeOut() then -- inferred equivalent call
				fadeOut() -- inferred equivalent call
			end
		end
	end

	return {
		controller = controller,
		requestDismiss = function(key)
			if set[key] then
				return
			end
			set[key] = true
			controller.setLoadingReady()
			table.insert(keys, key)
			if flag or controller.getCanDismiss(false) then
				flushPending()
			elseif not effect then
				effect = Signals.createEffect(function(p)
					if controller.getCanDismiss(p) then
						task.spawn(flushPending)
					end
				end)
			end
		end,
		registerSlot = function(p)
			disconnectSlot() -- inferred equivalent call
			if v2 and not p and controller.getRemainingMs() > 0 then
				fn4(true)
			end
			v2 = p
			if p then
				fn4(false)
				fn3(p.variant)
				for _, propertyName in { "AbsolutePosition", "AbsoluteSize" } do
					table.insert(
						connections,
						p.instance:GetPropertyChangedSignal(propertyName):Connect(placeHolder)
					)
				end
			end

			placeHolder()
		end,
		getCompact = signal,
		destroy = function()
			if flag then
				return
			end
			flag = true
			disconnectSlot() -- inferred equivalent call
			flushPending()
			effect2()
			if debounce or shouldFadeOut() then -- inferred equivalent call
				fadeOut() -- inferred equivalent call
			else
				finishDestroy() -- inferred equivalent call
			end
		end,
	}
end

return createRatingDisplay