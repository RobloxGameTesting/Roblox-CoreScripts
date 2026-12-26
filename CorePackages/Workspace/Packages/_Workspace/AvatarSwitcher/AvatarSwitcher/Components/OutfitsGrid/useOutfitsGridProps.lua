local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local SignalsReact = require(parent.SignalsReact)

local getAvatarSwitcherStore = require(AvatarSwitcher.Stores.getAvatarSwitcherStore)
local types = require(AvatarSwitcher.types)

local ExperienceAvatarSupportType = require(AvatarSwitcher.Enums.ExperienceAvatarSupportType)

local count = game:DefineFastInt("AvatarSwitcherShimmerTiles", 12)

local function useOutfitsGridProps()
	local signalState = SignalsReact.useSignalState(getAvatarSwitcherStore)
	local outfits = SignalsReact.useSignalState(signalState.getOutfits)
	local lastPageReached = SignalsReact.useSignalState(signalState.getLastPageReached)
	local signalState2 = SignalsReact.useSignalState(signalState.getExperienceAvatarSupportType)
	local isNoSupport = signalState2 == ExperienceAvatarSupportType.NoSupport

	if #outfits == 0 and not lastPageReached then
		outfits = {}
		for _ = 1, count do
			table.insert(outfits, {})
		end
	end

	return {
		outfits = outfits,
		lastPageReached = lastPageReached,
		fetchNextOutfitsPage = signalState.fetchNextOutfitsPage,
		disabled = isNoSupport,
	}
end

return useOutfitsGridProps