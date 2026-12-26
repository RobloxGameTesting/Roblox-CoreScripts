local AppAttention = script:FindFirstAncestor("AppAttention")
local parent = AppAttention.Parent
local Signals = require(parent.Signals)

local function defaultLifecycleObserver()
	local success, result = pcall(function()
		return game:GetService("AppLifecycleObserverService")
	end)
	if not success then
		return nil
	end
	return { OnHide = result.OnHide, OnUnhide = result.OnUnhide }
end

local function defaultWindowFocus() -- 1 equivalent call inferred from this helper
	local UserInputService = game:GetService("UserInputService")
	return {
		WindowFocusReleased = UserInputService.WindowFocusReleased,
		WindowFocused = UserInputService.WindowFocused,
	}
end

local function createAppAttentionStore(options)
	local options2 = options or {}
	local lifecycleObserver = options2.lifecycleObserver or defaultLifecycleObserver()
	local windowFocus = options2.windowFocus or defaultWindowFocus() -- inferred equivalent call

	local signal, fn = Signals.createSignal(false)
	local signal2, fn2 = Signals.createSignal(false)

	local connections = {}
	if lifecycleObserver ~= nil then
		table.insert(
			connections,
			lifecycleObserver.OnHide:Connect(function()
				fn(true)
			end)
		)

		table.insert(
			connections,
			lifecycleObserver.OnUnhide:Connect(function()
				fn(false)
			end)
		)
	end

	table.insert(
		connections,
		windowFocus.WindowFocusReleased:Connect(function()
			fn2(true)
		end)
	)

	table.insert(
		connections,
		windowFocus.WindowFocused:Connect(function()
			fn2(false)
		end)
	)

	local function getIsAway(p)
		return signal(p) or signal2(p)
	end

	return {
		getIsHidden = signal,
		getIsUnfocused = signal2,
		getIsAway = getIsAway,
		dispose = function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end,
	}
end

return createAppAttentionStore