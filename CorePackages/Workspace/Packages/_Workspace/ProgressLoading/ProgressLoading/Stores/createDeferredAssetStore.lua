local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local EngineFeatureEnableDeferredAssetManagerService = require(ProgressLoading.Flags.EngineFeatureEnableDeferredAssetManagerService)

local DeferredAssetManagerService =
	if EngineFeatureEnableDeferredAssetManagerService then game:GetService("DeferredAssetManagerService") else nil

local Signals = require(parent.Signals)

local function createDeferredAssetStore(p)
	local instance = p or DeferredAssetManagerService

	if not EngineFeatureEnableDeferredAssetManagerService and p == nil then
		return {
			getDownloadStatus = function() end,
			getPregameLoadingScreenOnly = function(): boolean
				return false
			end,
			cleanUp = function() end,
		}
	end
	local prefetchDownloadStatus = instance:GetPrefetchDownloadStatus()
	local signal, fn = Signals.createSignal(prefetchDownloadStatus)
	local prefetchDownloadStatusChangedConnection = instance.PrefetchDownloadStatusChanged:Connect(function(p)
		fn(p)
	end)

	local signal2, fn2 = Signals.createSignal(instance.PregameLoadingScreenOnly)

	local pregameLoadingScreenOnlyChangedConnection = instance:GetPropertyChangedSignal("PregameLoadingScreenOnly")
		:Connect(function()
			fn2(instance.PregameLoadingScreenOnly)
		end)

	return {
		getDownloadStatus = signal,
		getPregameLoadingScreenOnly = signal2,
		cleanUp = function()
			prefetchDownloadStatusChangedConnection:Disconnect()
			pregameLoadingScreenOnlyChangedConnection:Disconnect()
		end,
	}
end

return createDeferredAssetStore