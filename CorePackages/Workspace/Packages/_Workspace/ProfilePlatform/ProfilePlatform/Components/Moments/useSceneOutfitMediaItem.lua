local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsGetPostAssetStore = require(parent.DataHydration.MomentsGetPostAssetStore)
local UserLib = require(parent.UserLib)

local readSceneOutfitIdFromPost = require(script.Parent.readSceneOutfitIdFromPost)

local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local RbxthumbTypes = UserLib.Utils.Constants.RbxthumbTypes

local signal = Signals.createSignal(nil)

local function useSceneOutfitMediaItem(p, mediaItem)
	local isMomentScene = p.metadata.isMomentScene == true
	local postAssetId = if isMomentScene and p.postAsset ~= nil then p.postAsset.postAssetId else 0
	local signalState = SignalsReact.useSignalState(
		if postAssetId > 0 then MomentsGetPostAssetStore(false).getAndFetchPostAsset(postAssetId).data else signal
	)
	local content = React.useMemo(function()
		local sceneOutfitIdFromPost = if signalState ~= nil then readSceneOutfitIdFromPost(signalState) else nil
		if sceneOutfitIdFromPost == nil then
			return nil
		end
		return Content.fromUri(
			getRbxthumbWithTypeSizeAndOptions(tostring(sceneOutfitIdFromPost), RbxthumbTypes.Outfit, 420)
		)
	end, { signalState })

	if not isMomentScene then
		return { mediaItem = mediaItem, scenePoster = nil }
	end

	local clone = table.clone(mediaItem)
	clone.captureType = Enum.CaptureType.Screenshot
	clone.posterContent = nil
	return { mediaItem = clone, scenePoster = content }
end

return useSceneOutfitMediaItem