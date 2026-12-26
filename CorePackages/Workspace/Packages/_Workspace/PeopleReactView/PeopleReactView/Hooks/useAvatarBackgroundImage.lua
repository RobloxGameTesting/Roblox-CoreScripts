local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local AvatarBackground = require(parent.DataHydration.AvatarBackground)

local signal = Signals.createSignal(nil)

local function useAvatarBackgroundImage(p: number)
	local avatarBackgroundStore = AvatarBackground.getAvatarBackgroundStore(false)
	local v = if p > 0 then avatarBackgroundStore.getAndFetchAvatarBackground(p).data else signal
	local signalState = SignalsReact.useSignalState(v)
	local assetId = signalState and signalState.assetId
	return if assetId then AvatarBackground.getAvatarBackgroundImageUrl(assetId) else nil
end

return useAvatarBackgroundImage