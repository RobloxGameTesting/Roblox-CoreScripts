local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Signals = require(parent.Signals)
local GetDeferredAssetStore = require(script.Parent.GetDeferredAssetStore)

local function getIsPregameLoading(p)
	local deferredAssetStore = GetDeferredAssetStore(p)
	if deferredAssetStore then
		return deferredAssetStore.getDownloadStatus(p) == Enum.PrefetchDownloadStatus.InProgress
			or deferredAssetStore.getPregameLoadingScreenOnly(p)
	end

	return false
end

return getIsPregameLoading