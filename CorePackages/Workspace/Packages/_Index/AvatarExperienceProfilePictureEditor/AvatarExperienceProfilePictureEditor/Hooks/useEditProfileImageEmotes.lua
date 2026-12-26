local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local useRealtimeEvent = require(parent.RealtimeDelivery).useRealtimeEvent
local Localization = require(parent.Localization)

local useOwnedEmotes = require(AvatarExperienceProfilePictureEditor.Hooks.useOwnedEmotes)
local useRecommendedEmotes = require(AvatarExperienceProfilePictureEditor.Hooks.useRecommendedEmotes)
local TextKeys = require(AvatarExperienceProfilePictureEditor.Common.TextKeys)

local useEditProfileImageActions = require(AvatarExperienceProfilePictureEditor.Context.EditProfileImageActionsContext).useEditProfileImageActions

local function useEditProfileImageEmotes(p)
	local editProfileImageActions = useEditProfileImageActions()
	local ownedEmotes = useOwnedEmotes()
	local recommendedEmotes = useRecommendedEmotes()
	local emoteItems = ownedEmotes.emoteItems
	local recommendedEmotes2 = recommendedEmotes.recommendedEmotes

	local callback = React.useCallback(
		function(id: string)
			local label
			for _, recommendedEmote in recommendedEmotes2 do
				if recommendedEmote.id == id then
					label = recommendedEmote.label
					break
				end
			end

			ownedEmotes.markEmoteOwned(id, label)
		end,
		{
			recommendedEmotes2,
			ownedEmotes.markEmoteOwned,
		}
	)

	useRealtimeEvent("AvatarAssetOwnershipNotifications", "Grant", function(p)
		if tostring(p.AssetTypeId) == tostring(Enum.AvatarAssetType.EmoteAnimation.Value) then
			callback(tostring(p.AssetId))
		end
	end, { callback })

	local idSet = React.useMemo(function()
		local idSet = {}
		for _, emoteItem in emoteItems do
			idSet[emoteItem.id] = true
		end
		return idSet
	end, { emoteItems })
	local idSet2 = React.useMemo(function()
		local idSet = {}
		for _, recommendedEmote in recommendedEmotes2 do
			idSet[recommendedEmote.id] = true
		end
		return idSet
	end, { recommendedEmotes2 })
	local selectedEmoteId = p.selectedEmoteId

	local isRecommendedEmoteSelected =
		if selectedEmoteId then idSet[selectedEmoteId] ~= true and idSet2[selectedEmoteId] == true else false

	React.useEffect(function()
		if selectedEmoteId and isRecommendedEmoteSelected then
			editProfileImageActions.onPrepareRecommendedEmotePurchase(selectedEmoteId)
		end
	end, { selectedEmoteId, isRecommendedEmoteSelected, editProfileImageActions.onPrepareRecommendedEmotePurchase })

	local localization = Localization.Hooks.useLocalization({ free = TextKeys.Free })

	return {
		ownedEmotes = emoteItems,
		recommendedEmotes = recommendedEmotes2,
		isLoading = ownedEmotes.isLoading,
		hasError = ownedEmotes.hasError,
		hasMoreEmotes = ownedEmotes.hasMoreEmotes,
		isLoadingMoreEmotes = ownedEmotes.isLoadingMoreEmotes,
		hasLoadMoreError = ownedEmotes.hasLoadMoreError,
		onRetry = ownedEmotes.refetch,
		onMoreEmotes = ownedEmotes.onMoreEmotes,
		isRecommendedEmoteSelected = isRecommendedEmoteSelected,
		freeLabel = localization.free,
	}
end

return useEditProfileImageEmotes