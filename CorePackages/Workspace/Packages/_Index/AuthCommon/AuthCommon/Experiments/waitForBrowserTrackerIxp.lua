local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)

local function isSettled(browserTrackerLayerLoadingStatus): boolean -- 2 equivalent calls inferred from this helper
	return browserTrackerLayerLoadingStatus ~= Enum.IXPLoadingStatus.None
		and browserTrackerLayerLoadingStatus ~= Enum.IXPLoadingStatus.Pending
end

return function(object, duration: number)
	local startTime = os.clock()
	local browserTrackerLayerLoadingStatus = object:GetBrowserTrackerLayerLoadingStatus()

	local function makeResult(outcome: string) -- 2 equivalent calls inferred from this helper
		return {
			ready = outcome == "alreadyInitialized" or outcome == "initialized",
			outcome = outcome,
			initialStatus = browserTrackerLayerLoadingStatus.Name,
			elapsedMs = math.floor((os.clock() - startTime) * 1000),
		}
	end

	if isSettled(browserTrackerLayerLoadingStatus) then -- inferred equivalent call
		return Promise.resolve(
			makeResult( -- inferred equivalent call
				browserTrackerLayerLoadingStatus == Enum.IXPLoadingStatus.Initialized and "alreadyInitialized"
					or "error"
			)
		)
	end

	return Promise.new(function(resolve)
		local onBrowserTrackerLayerLoadingStatusChangedConnection
		local done = false
		local function finish(outcome: string) -- 2 equivalent calls inferred from this helper
			if done then
				return
			end
			done = true
			if onBrowserTrackerLayerLoadingStatusChangedConnection then
				onBrowserTrackerLayerLoadingStatusChangedConnection:Disconnect()
			end
			resolve(makeResult(outcome)) -- inferred equivalent call
		end

		onBrowserTrackerLayerLoadingStatusChangedConnection = object.OnBrowserTrackerLayerLoadingStatusChanged:Connect(function()
			local browserTrackerLayerLoadingStatus = object:GetBrowserTrackerLayerLoadingStatus()
			if isSettled(browserTrackerLayerLoadingStatus) then -- inferred equivalent call
				finish( -- inferred equivalent call
					browserTrackerLayerLoadingStatus == Enum.IXPLoadingStatus.Initialized and "initialized" or "error"
				)
			end
		end)

		task.delay(duration, function()
			finish("timeout") -- inferred equivalent call
		end)
	end)
end